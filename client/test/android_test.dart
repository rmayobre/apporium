import 'dart:convert';

import 'package:apporium_client/src/device.dart';
import 'package:apporium_client/src/install/installer.dart';
import 'package:apporium_client/src/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app.dart';
import 'support/fake_installer.dart';
import 'support/fake_server.dart';

const id = 'org.example.clock';

void main() {
  late FakeServers fake;
  late FakeInstaller android;
  late List<String> downloads;

  setUp(() {
    fake = FakeServers()
      ..server(home, apps: [androidApp('clock', 'Clock')])
      ..server(work, apps: [androidApp('clock', 'Clock')]);
    android = FakeInstaller()..becomes = ((_) => package(version: 12));
    downloads = [];
  });

  /// A store as after installing Clock from [server].
  Store installedFrom(String server, {List<String> servers = const [home]}) =>
      MemoryStore({
        'servers': jsonEncode([
          for (final url in servers) {'url': url},
        ]),
        'library': jsonEncode([
          {'appId': id, 'server': server, 'listing': 'clock', 'name': 'Clock'},
        ]),
      });

  Future<void> start(WidgetTester tester, {Store? store}) => startApp(
    tester,
    fake,
    device: Device.android,
    installer: android,
    downloads: downloads,
    store: store,
  );

  Future<void> openClock(WidgetTester tester) =>
      tap(tester, find.text('Clock'));

  testWidgets('installs an app and then offers to open it', (tester) async {
    await start(tester);
    await openClock(tester);
    await tap(tester, find.text('Install'));
    expect(downloads, ['https://codeberg.org/clock.apk']);
    expect(android.calls, ['install $id']);
    await tap(tester, find.text('Open'));
    expect(android.calls.last, 'launch $id');
    await tap(tester, find.text('Uninstall'));
    expect(find.text('Install'), findsOneWidget);
  });

  testWidgets('asks for the permission to install first', (tester) async {
    android.allowed = false;
    await start(tester);
    await openClock(tester);
    await tap(tester, find.text('Install'));
    await tap(tester, find.text('Open settings'));
    expect(android.calls, ['settings']);
    expect(downloads, isEmpty);
  });

  testWidgets('says why Android refused', (tester) async {
    android.result = const InstallResult.failed('Not enough space.');
    await start(tester);
    await openClock(tester);
    await tap(tester, find.text('Install'));
    expect(find.text('Not enough space.'), findsOneWidget);
    expect(find.text('Install'), findsOneWidget);
  });

  testWidgets('will not offer an app that needs a newer Android', (
    tester,
  ) async {
    fake.server(home, apps: [androidApp('clock', 'Clock', minSdk: 35)]);
    await start(tester);
    await openClock(tester);
    expect(find.text('Needs Android 15 or newer'), findsOneWidget);
    expect(find.text('Install'), findsNothing);
  });

  testWidgets('shows new access before an update, which can be skipped', (
    tester,
  ) async {
    android.packages[id] = package(version: 11);
    await start(tester, store: installedFrom(home));
    await tap(tester, find.text('My apps'));
    await tap(tester, find.text('Update'));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('android.permission.CAMERA'), findsOneWidget);
    await tap(tester, find.text('Skip this version'));
    expect(android.calls, isEmpty);
    expect(find.text('Updates'), findsNothing);
  });

  testWidgets('updates at once when nothing new is asked for', (tester) async {
    android.packages[id] = package(
      version: 11,
      permissions: ['android.permission.CAMERA'],
    );
    await start(tester, store: installedFrom(home));
    await tap(tester, find.text('My apps'));
    await tap(tester, find.text('Update'));
    expect(android.calls, ['install $id']);
    expect(find.text('Updates'), findsNothing);
  });

  testWidgets('explains a different signing key', (tester) async {
    android.packages[id] = package(version: 11, certificate: 'ee' * 32);
    await start(tester, store: installedFrom(home));
    await openClock(tester);
    expect(find.textContaining('Uninstall it first'), findsOneWidget);
    expect(find.text('Update'), findsNothing);
  });

  testWidgets('leaves an app from somewhere else alone', (tester) async {
    android.packages[id] = package(version: 11);
    await start(tester);
    await openClock(tester);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Update'), findsNothing);
    expect(find.textContaining('another way'), findsOneWidget);
  });

  testWidgets('updates only from the server it came from, until switched', (
    tester,
  ) async {
    android.packages[id] = package(
      version: 11,
      permissions: ['android.permission.CAMERA'],
    );
    await start(tester, store: installedFrom(work, servers: [home, work]));
    await openClock(tester);
    // The page opens on the first server.
    expect(find.text('Update'), findsNothing);
    await tap(tester, find.text('Get updates from home.example'));
    await tap(tester, find.text('Update'));
    expect(android.calls, ['install $id']);
  });

  testWidgets('warns about an installed unsafe app', (tester) async {
    fake.server(
      home,
      apps: [
        androidApp(
          'clock',
          'Clock',
          unsafe: {
            'reason': 'It steals contacts.',
            'since': '2027-01-01T00:00:00Z',
          },
        ),
      ],
    );
    android.packages[id] = package(version: 11);
    await start(tester, store: installedFrom(home));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('It steals contacts.'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, 'Uninstall'));
    expect(android.calls, ['uninstall $id']);
  });

  testWidgets('labels an app its server no longer lists', (tester) async {
    fake.server(home);
    android.packages[id] = package(version: 11);
    await start(tester, store: installedFrom(home, servers: [home, work]));
    await tap(tester, find.text('My apps'));
    expect(find.text('No longer updated'), findsOneWidget);
    await tap(tester, find.text('Get updates from work.example'));
    expect(find.text('No longer updated'), findsNothing);
    expect(find.text('Updates'), findsOneWidget);
  });

  testWidgets('saves the installed list on the server it came from', (
    tester,
  ) async {
    fake
      ..on('GET $home/account/apps', {
        'apps': ['org.example.other'],
      })
      ..on('PUT $home/account/apps', null, status: 204);
    await start(
      tester,
      store: MemoryStore({
        'servers': '[{"url":"$home","token":"t","role":"member"}]',
      }),
    );
    await openClock(tester);
    await tap(tester, find.text('Install'));
    expect(
      fake.sent,
      contains(
        'PUT /api/v1/account/apps '
        '{"apps":["org.example.other","org.example.clock"]}',
      ),
    );
  });

  testWidgets('opens a link, but adds no server without asking', (
    tester,
  ) async {
    fake.server('https://new.example', apps: [androidApp('clock', 'Clock')]);
    await start(tester);
    await openLink(
      tester,
      'apporium://app?server=https%3A%2F%2Fnew.example&id=clock',
    );
    expect(find.text('About Clock.'), findsOneWidget);
    expect(find.text('Install'), findsNothing);
    await tap(tester, find.text('Add new.example to install'));
    expect(find.text('Install'), findsOneWidget);
  });

  testWidgets('adds a server from a QR code, and has no admin area', (
    tester,
  ) async {
    fake.server('https://friend.example', role: 'admin');
    await startApp(
      tester,
      fake,
      device: Device.android,
      installer: android,
      scan: 'https://friend.example',
      store: MemoryStore({
        'servers': '[{"url":"$home","token":"t","role":"admin"}]',
      }),
    );
    expect(find.text('Admin'), findsNothing);
    await tap(tester, find.text('Settings'));
    await tap(tester, find.text('Scan a QR code'));
    expect(find.text('friend.example'), findsOneWidget);
  });
}
