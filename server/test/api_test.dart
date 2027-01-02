import 'dart:async';
import 'dart:convert';

import 'package:apporium_shared/apporium_shared.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'support/gitea.dart';
import 'support/harness.dart';

const key = 'a-secret-key-of-at-least-32-characters';

void main() {
  late Harness harness;
  late String admin;
  late String curator;
  late String member;
  late Gitea repo;

  Future<String> idOf(String token) async =>
      (await harness.call('GET', '/api/v1/account', token: token)).json['id']!
          as String;

  setUp(() async {
    harness = await Harness.start(secretKey: key);
    admin = await harness.createAdmin();
    curator = await harness.createMember(admin, 'cleo');
    await harness.call(
      'PUT',
      '/api/v1/admin/accounts/${await idOf(curator)}/role',
      token: admin,
      body: {'role': 'curator'},
    );
    member = await harness.createMember(admin, 'sam');
    repo = Gitea(harness.provider, 'https://codeberg.org', 'ada/sample');
    repo.release('v1', 'sample-1.apk', day: 1, notes: 'First.');
  });

  Future<String> addApp([String? token]) async {
    final reply = await harness.call(
      'POST',
      '/api/v1/manage/apps',
      token: token ?? curator,
      body: {'url': repo.address},
    );
    expect(reply.status, 201, reason: reply.text);
    return reply.list.single['id']! as String;
  }

  Future<CatalogApp> app(String id, {String? token}) async =>
      CatalogApp.fromJson(
        (await harness.call('GET', '/api/v1/apps/$id', token: token)).json,
      );

  Future<List<CatalogApp>> apps({String? token}) async => [
    for (final json in (await harness.call(
      'GET',
      '/api/v1/apps',
      token: token,
    )).list)
      CatalogApp.fromJson(json),
  ];

  Future<void> publish(String tag, String file, int day) async {
    repo.release(tag, file, day: day);
    harness.clock.advance(const Duration(hours: 1));
    await harness.server.catalog.checkDue();
  }

  group('browsing', () {
    test('needs no account', () async {
      final id = await addApp();
      final listed = (await apps()).single;
      expect(listed.id, id);
      expect(listed.appId, 'org.example.sample');
      expect(listed.repositoryUrl, repo.address);
      final file = listed.releases.single.files.single;
      expect(file.url, repo.downloadUrl('v1'));
      expect(file.sha256, hasLength(64));
      expect(file.permissions, contains('android.permission.CAMERA'));
    });

    test('lists the newest release, and an app lists them all', () async {
      final id = await addApp();
      await publish('v2', 'sample-2.apk', 2);
      expect((await apps()).single.releases.map((r) => r.tag), ['v2']);
      expect((await app(id)).releases.map((r) => r.tag), ['v2', 'v1']);
    });

    test('does not show a held release', () async {
      final id = await addApp();
      await publish('v2', 'other-key.apk', 2);
      expect((await app(id)).releases.map((r) => r.tag), ['v1']);
    });

    test('says so about a server that is gone or a token that ended', () async {
      expect((await harness.call('GET', '/api/v1/apps/nothing')).status, 404);
      final reply = await harness.call('GET', '/api/v1/apps', token: 'stale');
      expect(reply.error, 'not-signed-in');
    });

    test('is allowed from a web client on another server', () async {
      final preflight = await http.Client().send(
        http.Request('OPTIONS', harness.uri('/api/v1/apps')),
      );
      expect(preflight.statusCode, 204);
      expect(preflight.headers['access-control-allow-origin'], '*');
      expect(
        preflight.headers['access-control-allow-headers'],
        contains('authorization'),
      );
      final refused = await harness.call('GET', '/api/v1/account');
      expect(refused.response.headers['access-control-allow-origin'], '*');
      final setup = await harness.call('GET', '/setup');
      expect(setup.response.headers['access-control-allow-origin'], isNull);
    });
  });

  group('suggestions', () {
    test('go from a member to a curator to the catalog', () async {
      final made = await harness.call(
        'POST',
        '/api/v1/suggestions',
        token: member,
        body: {'url': repo.address},
      );
      expect(made.status, 201);
      final waiting = await harness.call(
        'GET',
        '/api/v1/manage/suggestions',
        token: curator,
      );
      final approved = await harness.call(
        'POST',
        '/api/v1/manage/suggestions/${waiting.list.single['id']}/approve',
        token: curator,
      );
      expect(approved.status, 201);
      final mine = await harness.call(
        'GET',
        '/api/v1/suggestions',
        token: member,
      );
      expect(mine.list.single['status'], 'approved');
      expect(await apps(), hasLength(1));
    });

    test('can be rejected', () async {
      final made = await harness.call(
        'POST',
        '/api/v1/suggestions',
        token: member,
        body: {'url': repo.address},
      );
      final reply = await harness.call(
        'POST',
        '/api/v1/manage/suggestions/${made.json['id']}/reject',
        token: curator,
      );
      expect(reply.status, 204);
    });
  });

  test('members cannot manage, and curators cannot administer', () async {
    for (final (method, path) in [
      ('GET', '/api/v1/manage/apps'),
      ('GET', '/api/v1/manage/held'),
      ('GET', '/api/v1/manage/reports'),
      ('POST', '/api/v1/manage/apps'),
    ]) {
      final reply = await harness.call(method, path, token: member);
      expect(reply.status, 403, reason: path);
    }
    for (final path in ['/api/v1/admin/providers', '/api/v1/admin/settings']) {
      expect(
        (await harness.call('GET', path, token: curator)).status,
        403,
        reason: path,
      );
    }
  });

  group('managing', () {
    late String id;

    setUp(() async => id = await addApp());

    test('edits details', () async {
      final reply = await harness.call(
        'PATCH',
        '/api/v1/manage/apps/$id',
        token: curator,
        body: {'name': 'Nicer name', 'filePattern': 'app*.apk'},
      );
      expect(reply.status, 204);
      expect((await app(id)).name, 'Nicer name');
      final listed = await harness.call(
        'GET',
        '/api/v1/manage/apps',
        token: curator,
      );
      expect(listed.list.single['filePattern'], 'app*.apk');
    });

    test('checks at once, and lets a held release through', () async {
      repo.release('v2', 'other-key.apk', day: 2);
      final checked = await harness.call(
        'POST',
        '/api/v1/manage/apps/$id/check',
        token: curator,
      );
      expect(checked.json['held'], 1);
      final held = await harness.call(
        'GET',
        '/api/v1/manage/held',
        token: curator,
      );
      expect(held.list.single['tag'], 'v2');
      final released = await harness.call(
        'POST',
        '/api/v1/manage/apps/$id/release-held',
        token: curator,
        body: {'tag': 'v2'},
      );
      expect(released.status, 204);
      expect((await app(id)).releases.first.tag, 'v2');
    });

    test('removes a listing', () async {
      final reply = await harness.call(
        'DELETE',
        '/api/v1/manage/apps/$id',
        token: curator,
      );
      expect(reply.status, 204);
      expect(await apps(), isEmpty);
    });

    test('marks an app unsafe, which stops its downloads', () async {
      await harness.call(
        'PUT',
        '/api/v1/manage/apps/$id/unsafe',
        token: curator,
        body: {'reason': 'It steals contacts.'},
      );
      final marked = (await apps()).single;
      expect(marked.unsafe!.reason, 'It steals contacts.');
      expect(marked.releases.single.files.single.url, isNull);
      await harness.call(
        'DELETE',
        '/api/v1/manage/apps/$id/unsafe',
        token: curator,
      );
      expect((await app(id)).unsafe, isNull);
    });

    test('takes reports from signed-in people', () async {
      expect(
        (await harness.call('POST', '/api/v1/apps/$id/reports')).status,
        401,
      );
      for (final reason in ['Bad.', 'Worse.']) {
        await harness.call(
          'POST',
          '/api/v1/apps/$id/reports',
          token: member,
          body: {'reason': reason},
        );
      }
      final reports = await harness.call(
        'GET',
        '/api/v1/manage/reports',
        token: curator,
      );
      expect(reports.list.single['reason'], 'Worse.');
      expect(reports.list.single['username'], 'sam');
      final closed = await harness.call(
        'DELETE',
        '/api/v1/manage/reports/${reports.list.single['id']}',
        token: curator,
      );
      expect(closed.status, 204);
    });
  });

  group('a private app', () {
    late String id;

    setUp(() async {
      harness.provider.json('https://codeberg.org/api/v1/repos/ada/sample', {
        'name': 'sample',
        'private': true,
      });
      await harness.call(
        'PUT',
        '/api/v1/admin/providers/codeberg/token',
        token: admin,
        body: {'token': 'codeberg-token'},
      );
      id = await addApp(admin);
    });

    Future<void> grant(String token) async {
      final reply = await harness.call(
        'PUT',
        '/api/v1/admin/apps/$id/access/${await idOf(token)}',
        token: admin,
      );
      expect(reply.status, 204);
    }

    test('is hidden from everyone who was not given it', () async {
      for (final token in [null, member, curator]) {
        expect(await apps(token: token), isEmpty);
        expect(
          (await harness.call('GET', '/api/v1/apps/$id', token: token)).status,
          404,
        );
      }
      expect(await apps(token: admin), hasLength(1));
      await grant(member);
      expect(await apps(token: member), hasLength(1));
      expect(await apps(token: curator), isEmpty);
    });

    test('cannot be listed or changed by a curator without access', () async {
      final again = await harness.call(
        'POST',
        '/api/v1/manage/apps',
        token: curator,
        body: {'url': repo.address},
      );
      expect(again.error, 'provider-failed');
      final reply = await harness.call(
        'DELETE',
        '/api/v1/manage/apps/$id',
        token: curator,
      );
      expect(reply.status, 404);
    });

    test('is downloaded through the server', () async {
      await grant(member);
      final url = (await app(
        id,
        token: member,
      )).releases.single.files.single.url!;
      expect(url, startsWith('https://apps.example.org/api/v1/apps/$id/'));
      final path = url.substring('https://apps.example.org'.length);

      final file = await harness.call('GET', path, token: member);
      expect(file.status, 200);
      expect(file.response.bodyBytes, hasLength(file.response.contentLength!));
      // The token stays on the server.
      expect(file.response.headers.toString(), isNot(contains('codeberg-tok')));

      expect((await harness.call('GET', path)).status, 404);
      expect((await harness.call('GET', path, token: curator)).status, 404);
    });

    test('is no longer visible once access is taken away', () async {
      await grant(member);
      await harness.call(
        'DELETE',
        '/api/v1/admin/apps/$id/access/${await idOf(member)}',
        token: admin,
      );
      expect(await apps(token: member), isEmpty);
    });
  });

  group('live messages', () {
    /// The app IDs announced to a listener while [act] runs.
    Future<List<String>> heard(
      String? token,
      Future<void> Function() act,
    ) async {
      final client = http.Client();
      final request = http.Request('GET', harness.uri('/api/v1/events'));
      if (token != null) request.headers['authorization'] = 'Bearer $token';
      final response = await client.send(request);
      expect(response.headers['content-type'], 'text/event-stream');
      final ids = <String>[];
      final opened = Completer<void>();
      final listening = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
            if (!opened.isCompleted) opened.complete();
            if (line.startsWith('data: ')) {
              ids.add((jsonDecode(line.substring(6)) as Map)['id'] as String);
            }
          });
      await opened.future;
      await act();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await listening.cancel();
      client.close();
      return ids;
    }

    test('say which app changed', () async {
      late String id;
      final ids = await heard(null, () async => id = await addApp());
      expect(ids.toSet(), {id});
    });

    test('say nothing about private apps to others', () async {
      harness.provider.json('https://codeberg.org/api/v1/repos/ada/sample', {
        'name': 'sample',
        'private': true,
      });
      expect(await heard(null, () => addApp(admin)), isEmpty);
    });
  });

  test('installed apps are saved until the person turns that off', () async {
    Future<Reply> save(List<String> apps) => harness.call(
      'PUT',
      '/api/v1/account/apps',
      token: member,
      body: {'apps': apps},
    );
    Future<Object?> saved() async => (await harness.call(
      'GET',
      '/api/v1/account/apps',
      token: member,
    )).json['apps'];

    expect((await save(['org.example.sample'])).status, 204);
    expect(await saved(), ['org.example.sample']);

    final off = await harness.call(
      'PUT',
      '/api/v1/account/preferences',
      token: member,
      body: {
        'preferences': {'theme': 'dark'},
        'saveApps': false,
      },
    );
    expect(off.status, 204);
    expect(await saved(), isEmpty);
    expect((await save(['org.example.sample'])).error, 'app-list-off');
    final preferences = await harness.call(
      'GET',
      '/api/v1/account/preferences',
      token: member,
    );
    expect(preferences.json['preferences'], {'theme': 'dark'});
  });

  test('the admin manages providers and settings', () async {
    final added = await harness.call(
      'POST',
      '/api/v1/admin/providers',
      token: admin,
      body: {'kind': 'gitea', 'url': 'https://git.home.example'},
    );
    expect(added.status, 201);
    await harness.call(
      'PUT',
      '/api/v1/admin/providers/${added.json['id']}/token',
      token: admin,
      body: {'token': 'very-secret'},
    );
    final providers = await harness.call(
      'GET',
      '/api/v1/admin/providers',
      token: admin,
    );
    expect(providers.text, isNot(contains('very-secret')));
    for (final path in ['token', '']) {
      final reply = await harness.call(
        'DELETE',
        '/api/v1/admin/providers/${added.json['id']}'
            '${path.isEmpty ? '' : '/$path'}',
        token: admin,
      );
      expect(reply.status, 204);
    }
    final settings = await harness.call(
      'PUT',
      '/api/v1/admin/settings',
      token: admin,
      body: {'sources': 'public', 'checkMinutes': 120},
    );
    expect(settings.json, {
      'signUps': 'inviteOnly',
      'sources': 'public',
      'checkMinutes': 120,
    });
  });
}
