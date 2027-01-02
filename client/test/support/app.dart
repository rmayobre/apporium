import 'package:apporium_client/app.dart';
import 'package:apporium_client/src/device.dart';
import 'package:apporium_client/src/install/installer.dart';
import 'package:apporium_client/src/store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';

const home = 'https://home.example';
const work = 'https://work.example';

/// Starts the client as a browser served by [home] would.
Future<List<Uri>> startApp(
  WidgetTester tester,
  FakeServers fake, {
  Device device = Device.other,
  Store? store,
  Installer? installer,
  List<String>? downloads,
  String? scan,
}) async {
  final opened = <Uri>[];
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApporiumApp(
      store: store ?? MemoryStore(),
      client: fake.client,
      defaultServer: home,
      device: device,
      live: false,
      openLink: (url) async => opened.add(url),
      installer: installer,
      fetch: (url, {required sha256, required size, required headers}) async {
        downloads?.add('$url');
        return '/tmp/a.apk';
      },
      scan: scan == null ? null : (_) async => scan,
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// Types into the field with this label.
Future<void> type(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextField, label), text);
  await tester.pump();
}

/// As Android does when someone follows a link into the app.
Future<void> openLink(WidgetTester tester, String link) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': link}),
    ),
    (_) {},
  );
  await tester.pumpAndSettle();
}
