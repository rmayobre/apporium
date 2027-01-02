import 'dart:io';

import 'package:apporium_server/apporium_server.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/fake_provider.dart';
import '../support/harness.dart';

const key = 'a-secret-key-of-at-least-32-characters';

Matcher refused(String code) =>
    throwsA(isA<Refused>().having((e) => e.code, 'code', code));

void main() {
  late Harness harness;
  late FakeProvider provider;
  late Catalog catalog;

  setUp(() async {
    harness = await Harness.start(secretKey: key);
    provider = harness.provider;
    catalog = harness.server.catalog;
  });

  Future<void> hourLater() async {
    harness.clock.advance(const Duration(hours: 1));
    await catalog.checkDue();
  }

  group('GitHub', () {
    const api = 'https://api.github.com/repos/ada/sample';
    const public = 'https://github.com/ada/sample/releases/download/v1/app.apk';
    const private = '$api/releases/assets/7';

    void publish({required bool isPrivate}) {
      provider
        ..json(api, {
          'name': 'sample',
          'description': null,
          'private': isPrivate,
          'owner': {'avatar_url': 'https://avatars.example/ada.png'},
        })
        ..json('$api/releases?per_page=30', [
          {'tag_name': 'v2', 'draft': true, 'assets': <Object>[]},
          {
            'tag_name': 'v1',
            'name': null,
            'body': 'Notes',
            'draft': false,
            'prerelease': false,
            'published_at': '2027-01-01T00:00:00Z',
            'assets': [
              {
                'id': 7,
                'name': 'app.apk',
                'size': 41296,
                'updated_at': '2027-01-01T00:00:00Z',
                'url': private,
                'browser_download_url': public,
              },
            ],
          },
        ]);
    }

    test('lists a public repository without a token', () async {
      publish(isPrivate: false);
      // GitHub sends the download on to another host.
      provider.answers[public] = (_) => http.Response(
        '',
        302,
        headers: {'location': 'https://objects.example/app.apk'},
      );
      provider.file('https://objects.example/app.apk', 'sample-1.apk');
      final listing = (await catalog.add('https://github.com/ada/sample'))
          .single;
      expect(listing.appId, 'org.example.sample');
      expect((await catalog.releasesOf(listing.id)).single.notes, 'Notes');
    });

    test('sends the token to GitHub alone', () async {
      publish(isPrivate: true);
      provider.answers[private] = (_) => http.Response(
        '',
        302,
        headers: {'location': 'https://objects.example/signed'},
      );
      provider.file('https://objects.example/signed', 'sample-1.apk');
      await catalog.setToken('github', 'ghp_secret');
      await catalog.add('https://github.com/ada/sample');

      for (final request in provider.requests) {
        expect(
          request.headers['authorization'],
          request.url.host == 'api.github.com' ? 'Bearer ghp_secret' : null,
          reason: '${request.url}',
        );
      }
      expect(provider.count('https://objects.example/signed'), 1);
    });

    test('says when its limit is reached', () async {
      provider.answers[api] = (_) =>
          http.Response('', 403, headers: {'x-ratelimit-remaining': '0'});
      await expectLater(
        catalog.add('https://github.com/ada/sample'),
        throwsA(
          isA<Refused>().having((e) => e.message, 'message', contains('limit')),
        ),
      );
    });
  });

  group('GitLab', () {
    const api = 'https://gitlab.com/api/v4/projects/group%2Fsub%2Fsample';
    const link = 'https://files.example/dl/app.apk';

    void publish(List<(String, String)> releases) {
      provider
        ..json(api, {
          'name': 'sample',
          'description': 'A sample.',
          'visibility': 'public',
          'avatar_url': null,
        })
        ..json('$api/releases?per_page=30', [
          for (final (tag, date) in releases)
            {
              'tag_name': tag,
              'name': tag,
              'description': '',
              'released_at': date,
              'assets': {
                'links': [
                  {'id': 1, 'name': 'Android app', 'url': link},
                ],
              },
            },
        ]);
    }

    void file(String fixture, String etag) {
      final bytes = File('test/fixtures/apk/$fixture').readAsBytesSync();
      provider.answers[link] = (request) => http.Response.bytes(
        request.method == 'HEAD' ? [] : bytes,
        200,
        headers: {'etag': etag},
      );
    }

    test('reads nested groups and tells pre-releases by the tag', () async {
      publish([
        ('v1.0.0', '2027-01-01T00:00:00Z'),
        ('v1.1.0-beta.1', '2027-01-02T00:00:00Z'),
      ]);
      file('sample-1.apk', '"one"');
      final listing = (await catalog.add(
        'https://gitlab.com/group/sub/sample/-/releases',
      )).single;
      expect(
        {
          for (final r in await catalog.releasesOf(listing.id))
            r.tag: r.prerelease,
        },
        {'v1.1.0-beta.1': true, 'v1.0.0': false},
      );
    });

    test('notices a file changed behind the same link', () async {
      publish([('v1', '2027-01-01T00:00:00Z')]);
      file('sample-1.apk', '"one"');
      final listing = (await catalog.add('https://gitlab.com/group/sub/sample'))
          .single;
      file('sample-2.apk', '"two"');
      await hourLater();
      expect((await catalog.releasesOf(listing.id)).single.heldFor, isNotEmpty);
    });

    test('does not follow a link into the server\'s own network', () async {
      publish([('v1', '2027-01-01T00:00:00Z')]);
      for (final target in [
        'https://router.internal/app.apk',
        'http://files.example/app.apk',
      ]) {
        provider.answers[link] = (_) =>
            http.Response('', 302, headers: {'location': target});
        await expectLater(
          catalog.add('https://gitlab.com/group/sub/sample'),
          refused('provider-failed'),
        );
        expect(provider.count(target), 0);
      }
    });
  });

  group('providers', () {
    test('the admin adds a private server by its address', () async {
      await catalog.addProvider(
        ProviderKind.gitea,
        'https://git.home.example/gitea/',
      );
      const api = 'https://git.home.example/gitea/api/v1/repos/ada/sample';
      provider.json(api, {'name': 'sample', 'private': false});
      provider.json('$api/releases?limit=30', <Object>[]);
      await expectLater(
        catalog.add('https://git.home.example/gitea/ada/sample'),
        refused('nothing-to-list'),
      );
    });

    test('are not added twice', () async {
      await expectLater(
        catalog.addProvider(ProviderKind.forgejo, 'https://codeberg.org'),
        refused('provider-exists'),
      );
    });

    test('tokens are stored encrypted', () async {
      await catalog.setToken('codeberg', 'codeberg-secret-token');
      final database = sqlite3.open(
        p.join(harness.dataDir.path, 'apporium.db'),
      );
      addTearDown(database.close);
      final stored =
          database
                  .select("SELECT token FROM providers WHERE id = 'codeberg'")
                  .single['token']
              as String;
      expect(stored, isNot(contains('secret')));
    });

    test('tokens need a secret key on the server', () async {
      final plain = await Harness.start();
      await expectLater(
        plain.server.catalog.setToken('github', 'x'),
        refused('no-secret-key'),
      );
    });
  });
}
