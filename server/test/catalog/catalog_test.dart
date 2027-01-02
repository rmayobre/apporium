import 'package:apporium_server/apporium_server.dart';
import 'package:test/test.dart';

import '../support/fake_provider.dart';

import '../support/gitea.dart';
import '../support/harness.dart';

Matcher refused(String code) =>
    throwsA(isA<Refused>().having((e) => e.code, 'code', code));

void main() {
  late Harness harness;
  late FakeProvider provider;
  late Catalog catalog;
  late Gitea repo;

  setUp(() async {
    harness = await Harness.start();
    provider = harness.provider;
    catalog = harness.server.catalog;
    repo = Gitea(provider, 'https://codeberg.org', 'ada/sample');
  });

  Future<void> hourLater() async {
    harness.clock.advance(const Duration(hours: 1));
    await catalog.checkDue();
  }

  Future<Listing> addSample() async {
    repo.release('v1', 'sample-1.apk', day: 1);
    return (await catalog.add(repo.address)).single;
  }

  Future<Map<String, Release>> releases(Listing listing) async => {
    for (final r in await catalog.releasesOf(listing.id)) r.tag: r,
  };

  group('listing an app', () {
    test('records its app ID, signing key and file', () async {
      final listing = await addSample();
      expect(listing.appId, 'org.example.sample');
      expect(listing.certificates, hasLength(1));
      expect(listing.name, 'sample');
      expect(listing.summary, 'A sample.');
      final release = (await releases(listing))['v1']!;
      expect(release.heldFor, isEmpty);
      final file = (await catalog.filesOf(listing.id, 'v1')).single;
      expect(file.versionCode, 1);
      expect(file.sha256, hasLength(64));
      expect(file.abis, ['arm64-v8a', 'x86_64']);
      expect(file.url, endsWith('/v1/app.apk'));
    });

    test('takes details from apporium.yaml', () async {
      repo.appFile = '''
name: Sample App
summary: Does sample things.
category: Tools
icon: art/icon.png
screenshots: [art/one.png, ../../etc/passwd]
''';
      final listing = await addSample();
      expect(listing.name, 'Sample App');
      expect(listing.summary, 'Does sample things.');
      expect(listing.category, 'Tools');
      expect(
        listing.iconUrl,
        'https://codeberg.org/ada/sample/raw/branch/HEAD/art/icon.png',
      );
      expect(listing.screenshots, [endsWith('/art/one.png')]);
    });

    test('takes only the newest release, and later pre-releases', () async {
      repo
        ..release('v0', 'sample-1.apk', day: 1)
        ..release('v1', 'sample-1.apk', day: 2)
        ..release('v2-rc1', 'sample-2.apk', day: 3, prerelease: true);
      final listing = (await catalog.add(repo.address)).single;
      expect((await releases(listing)).keys, ['v2-rc1', 'v1']);
    });

    test('refuses a release without an APK', () async {
      repo.release('v1', null, day: 1);
      await expectLater(catalog.add(repo.address), refused('nothing-to-list'));
    });

    test('refuses a file it cannot check', () async {
      repo.release('v1', 'v1-only.apk', day: 1);
      await expectLater(catalog.add(repo.address), refused('file-invalid'));
    });

    test('lists a web app by its live address', () async {
      repo
        ..appFile = 'url: https://app.example.org'
        ..release('v1', null, day: 1, notes: 'First.');
      final listing = (await catalog.add(repo.address)).single;
      expect(listing.appId, isNull);
      expect(listing.liveUrl, 'https://app.example.org');
      expect((await releases(listing))['v1']!.notes, 'First.');
    });

    test('is refused twice', () async {
      await addSample();
      await expectLater(catalog.add(repo.address), refused('already-listed'));
    });

    test('follows the choice of public or private', () async {
      await catalog.setSources(Sources.private);
      repo.release('v1', 'sample-1.apk', day: 1);
      await expectLater(
        catalog.add(repo.address),
        refused('source-not-allowed'),
      );
    });
  });

  group('suggestions', () {
    late String member;

    setUp(() async {
      final admin = await harness.createAdmin();
      final token = await harness.createMember(admin, 'sam');
      member =
          (await harness.call(
                'GET',
                '/api/v1/account',
                token: token,
              )).json['id']!
              as String;
      repo.release('v1', 'sample-1.apk', day: 1);
    });

    test('are listed only once approved', () async {
      final suggestion = await catalog.suggest(
        '${repo.address}.git',
        by: member,
      );
      expect(suggestion.url, repo.address);
      expect(await catalog.listings(), isEmpty);
      await catalog.approve(suggestion.id);
      expect(await catalog.listings(), hasLength(1));
      expect(await catalog.suggestions(), isEmpty);
    });

    test('can be rejected', () async {
      final suggestion = await catalog.suggest(repo.address, by: member);
      await catalog.reject(suggestion.id);
      expect(await catalog.suggestions(), isEmpty);
      await expectLater(catalog.approve(suggestion.id), refused('not-found'));
    });

    test('are not repeated, and must be on a known provider', () async {
      await catalog.suggest(repo.address, by: member);
      await expectLater(
        catalog.suggest(repo.address, by: member),
        refused('already-suggested'),
      );
      for (final address in [
        'https://example.org/ada/sample',
        'https://codeberg.org/ada',
        'http://codeberg.org/ada/other',
        'https://user@codeberg.org/ada/other',
        'nonsense',
      ]) {
        await expectLater(
          catalog.suggest(address, by: member),
          refused('repository-invalid'),
          reason: address,
        );
      }
    });
  });

  group('a new release', () {
    late Listing listing;

    setUp(() async => listing = await addSample());

    test('is published within the hour if it passes', () async {
      repo.release('v2', 'sample-2.apk', day: 2);
      await catalog.checkDue();
      expect(await releases(listing), hasLength(1), reason: 'not due yet');
      await hourLater();
      expect((await releases(listing))['v2']!.heldFor, isEmpty);
    });

    test('is not looked for again while nothing changes', () async {
      await hourLater();
      await hourLater();
      expect(provider.count(repo.downloadUrl('v1')), 1);
      expect(provider.requests.last.headers['if-none-match'], isNotNull);
    });

    test('follows the interval the admin chose', () async {
      await catalog.setCheckInterval(const Duration(hours: 6));
      repo.release('v2', 'sample-2.apk', day: 2);
      await hourLater();
      expect(await releases(listing), hasLength(1));
      harness.clock.advance(const Duration(hours: 5));
      await catalog.checkDue();
      expect(await releases(listing), hasLength(2));
    });

    for (final (file, reason) in [
      ('other-key.apk', 'signing key'),
      ('rotated-33.apk', 'signing key'),
      ('sample-1.apk', 'not newer'),
      ('other-package.apk', 'app ID'),
      ('v1-only.apk', 'v2'),
    ]) {
      test('with $file is held', () async {
        repo.release('v2', file, day: 2);
        await hourLater();
        expect(
          (await releases(listing))['v2']!.heldFor.join(' '),
          contains(reason),
        );
      });
    }

    test('with a new key can be let through, which trusts the key', () async {
      repo.release('v2', 'other-key.apk', day: 2);
      await hourLater();
      // The fixture has version 1, so that is held for too.
      await catalog.releaseHeld(listing.id, 'v2');
      expect((await releases(listing))['v2']!.heldFor, isEmpty);
      final now = (await catalog.listings()).single;
      expect(now.certificates, isNot(listing.certificates));
    });

    test('of another app cannot be let through', () async {
      repo.release('v2', 'other-package.apk', day: 2);
      await hourLater();
      await expectLater(
        catalog.releaseHeld(listing.id, 'v2'),
        refused('app-id-changed'),
      );
    });

    test('keeps what a curator wrote', () async {
      await catalog.edit(listing.id, (
        name: 'My name',
        summary: null,
        description: null,
        category: null,
        iconUrl: null,
        screenshots: null,
        liveUrl: null,
      ));
      repo
        ..appFile = 'name: Theirs\nsummary: New summary'
        ..release('v2', 'sample-2.apk', day: 2);
      await hourLater();
      final now = (await catalog.listings()).single;
      expect(now.name, 'My name');
      expect(now.summary, 'New summary');
    });
  });

  test('a file replaced after publishing holds the release', () async {
    final listing = await addSample();
    final before = (await catalog.filesOf(listing.id, 'v1')).single.sha256;
    repo.replace('v1', 'sample-2.apk');
    await hourLater();
    final release = (await releases(listing))['v1']!;
    expect(release.heldFor.join(), contains('changed'));
    final after = (await catalog.filesOf(listing.id, 'v1')).single.sha256;
    expect(after, isNot(before));
    await catalog.releaseHeld(listing.id, 'v1');
    expect((await releases(listing))['v1']!.heldFor, isEmpty);
  });

  test('a file uploaded after the release appeared is added', () async {
    final listing = await addSample();
    repo.release('v1', 'sample-1.apk', day: 1, extra: {'x86.apk': 'large.apk'});
    await hourLater();
    expect((await releases(listing))['v1']!.heldFor, isEmpty);
    expect(await catalog.filesOf(listing.id, 'v1'), hasLength(2));
  });

  test('a curator\'s pattern chooses among files', () async {
    repo.release(
      'v1',
      'sample-1.apk',
      day: 1,
      extra: {'debug-build.apk': 'other-key.apk'},
    );
    repo.appFile = 'files: "app*.apk"';
    final listing = (await catalog.add(repo.address)).single;
    expect(await catalog.filesOf(listing.id, 'v1'), hasLength(1));
  });

  test('a repository that disappears is noted, and stays listed', () async {
    final listing = await addSample();
    provider.answers.clear();
    await hourLater();
    expect((await catalog.repositoryOf(listing)).lastError, contains('gone'));
    expect(await catalog.listings(), hasLength(1));
  });

  test('removing the last listing forgets the repository', () async {
    final listing = await addSample();
    await catalog.remove(listing.id);
    expect(await catalog.listings(), isEmpty);
    await hourLater();
    await catalog.add(repo.address);
  });
}
