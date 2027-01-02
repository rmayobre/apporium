import 'package:apporium_shared/client.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'support/gitea.dart';
import 'support/harness.dart';

/// The client both apps use, against the real server, so the two stay in step
/// (spec 007).
void main() {
  late Harness harness;
  late http.Client httpClient;
  late ApiClient admin;
  late ApiClient member;
  late Gitea repo;

  ApiClient client() => ApiClient('${harness.uri('')}', client: httpClient);

  setUp(() async {
    harness = await Harness.start(
      secretKey: 'a-secret-key-of-at-least-32-characters',
    );
    httpClient = http.Client();
    addTearDown(httpClient.close);
    admin = client()..token = await harness.createAdmin();
    member = client()..token = await harness.createMember(admin.token!, 'sam');
    repo = Gitea(harness.provider, 'https://codeberg.org', 'ada/sample')
      ..release('v1', 'sample-1.apk', day: 1);
  });

  test('says what is wrong in the server\'s words', () async {
    await expectLater(
      client().signIn('owner', 'wrong-password'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.error.message, 'message', isNotEmpty),
      ),
    );
    final nowhere = ApiClient('http://127.0.0.1:1', client: httpClient);
    await expectLater(
      nowhere.info(),
      throwsA(
        isA<ApiException>().having((e) => e.error.code, 'code', 'unreachable'),
      ),
    );
  });

  test('makes a typed address usable', () {
    expect(
      ApiClient.normalize(' apps.example.org/ '),
      'https://apps.example.org',
    );
    expect(ApiClient.normalize('http://10.0.0.5:8080'), 'http://10.0.0.5:8080');
    expect(ApiClient.normalize('ftp://example.org'), isNull);
    expect(ApiClient.normalize(''), isNull);
  });

  test('covers what a member does', () async {
    expect((await member.info()).apiVersions, ['v1']);
    expect((await member.account()).role, 'member');
    await member.suggest(repo.address);
    expect((await member.mySuggestions()).single.status, 'pending');
    await admin.approveSuggestion((await admin.waitingSuggestions()).single.id);
    final app = (await client().apps()).single;
    expect((await member.app(app.id)).releases.single.tag, 'v1');
    await member.report(app.id, 'Bad.');
    final report = (await admin.reports()).single;
    expect(report.listingId, app.id);
    await admin.closeReport(report.id);
    await member.saveInstalledApps(['org.example.sample']);
    expect(await member.installedApps(), ['org.example.sample']);
    await member.savePreferences({'a': 1}, saveApps: false);
    expect((await member.preferences()).saveApps, isFalse);
    expect(await member.sessions(), hasLength(1));
    await member.changePassword('sam-password', 'another-password');
    await member.deleteAccount('another-password');
  });

  test('covers what a curator and the admin do', () async {
    final id = (await admin.addApp(repo.address)).single.id;
    await admin.editApp(id, {'name': 'Renamed'});
    await admin.checkApp(id);
    await admin.markUnsafe(id, 'Harmful.');
    expect((await admin.managedApps()).single.unsafeReason, 'Harmful.');
    await admin.clearUnsafe(id);
    repo.release('v2', 'other-key.apk', day: 2);
    await admin.checkApp(id);
    expect((await admin.heldReleases()).single.tag, 'v2');
    await admin.publishHeld(id, 'v2');

    final sam = (await member.account()).id;
    await admin.grant(id, sam);
    expect(await admin.access(id), [sam]);
    await admin.revoke(id, sam);
    await admin.setRole(sam, 'curator');
    await admin.resetPassword(sam, 'another-password');
    expect(await admin.accounts(), hasLength(2));

    await admin.addProvider('gitea', 'https://git.home.example');
    final added = (await admin.providers()).singleWhere((p) => !p.builtIn);
    await admin.saveToken(added.id, 'secret');
    await admin.removeToken(added.id);
    await admin.removeProvider(added.id);
    expect((await admin.saveSettings({'sources': 'public'})).sources, 'public');
    expect((await admin.settings()).checkMinutes, 60);
    expect((await admin.createInvite()).code, isNotEmpty);
    await admin.removeApp(id);
    expect(await admin.managedApps(), isEmpty);
  });

  test('hears which app changed', () async {
    final heard = member.changes().first;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final id = (await admin.addApp(repo.address)).single.id;
    expect(await heard, id);
  });
}
