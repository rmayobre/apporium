import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_static/shelf_static.dart';

/// Serves the built web client, so a self-hoster runs one thing (spec 002).
/// Null if there is none in [folder].
Handler? webHandler(String? folder) {
  if (folder == null || !File('$folder/index.html').existsSync()) return null;
  final files = createStaticHandler(folder, defaultDocument: 'index.html');
  return (request) async {
    final response = await files(request);
    // A browser asks again each time, so an upgraded server is seen at once.
    return response.change(headers: {'cache-control': 'no-cache'});
  };
}
