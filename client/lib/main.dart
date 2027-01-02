import 'package:apporium_shared/client.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app.dart';
import 'src/device.dart';
import 'src/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ApporiumApp(
      store: await DeviceStore.open(),
      client: http.Client(),
      // The web client comes from a server, and starts with that one. Other
      // builds have no starting server yet.
      defaultServer: kIsWeb
          ? ApiClient.normalize(Uri.base.resolve('.').toString())
          : null,
      device: Device.current,
      openLink: (url) => launchUrl(url),
    ),
  );
}
