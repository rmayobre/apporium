import 'dart:async';
import 'dart:io';

import 'package:apporium_server/apporium_server.dart';

Future<void> main() async {
  stdout.writeln(startupMessage());
  final Config config;
  try {
    config = Config.fromEnvironment(Platform.environment);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exit(64);
  }
  final server = await ApporiumServer.start(config);
  stdout.writeln('Listening on port ${server.port}.');

  var stopping = false;
  Future<void> stop(ProcessSignal _) async {
    if (stopping) return;
    stopping = true;
    await server.close();
    exit(0);
  }

  // Closes the database before the container stops.
  ProcessSignal.sigterm.watch().listen((s) => unawaited(stop(s)));
  ProcessSignal.sigint.watch().listen((s) => unawaited(stop(s)));
}
