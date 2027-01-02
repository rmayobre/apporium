import 'package:apporium_shared/client.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app.dart';
import 'src/device.dart';
import 'src/install/download.dart';
import 'src/install/installer.dart';
import 'src/scan/scan.dart';
import 'src/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final client = http.Client();
  // The server a new install starts with is a build setting (spec 008).
  const startingServer = String.fromEnvironment('APPORIUM_SERVER');
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final installer = android ? AndroidInstaller() : null;
  final cache = android ? (await installer!.device()).cache : '';
  runApp(
    ApporiumApp(
      store: await DeviceStore.open(),
      client: client,
      installer: installer,
      fetch: (url, {required sha256, required size, required headers}) =>
          downloadFile(
            client,
            url,
            folder: cache,
            sha256: sha256,
            size: size,
            headers: headers,
          ),
      scan: android ? scanQrCode : null,
      // The web client comes from a server, and starts with that one.
      defaultServer: ApiClient.normalize(
        kIsWeb ? Uri.base.resolve('.').toString() : startingServer,
      ),
      device: Device.current,
      openLink: (url) => launchUrl(url),
    ),
  );
}
