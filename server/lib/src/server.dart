import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'accounts.dart';
import 'api.dart';
import 'backups.dart';
import 'config.dart';
import 'database.dart';
import 'http.dart';
import 'passwords.dart';
import 'setup.dart';

/// A running Apporium server.
class ApporiumServer {
  ApporiumServer._(this._db, this._http, this.backups, this._timer);

  final Database _db;
  final HttpServer _http;
  final Backups backups;
  final Timer _timer;

  int get port => _http.port;

  static Future<ApporiumServer> start(
    Config config, {
    DateTime Function()? clock,
    Random? random,
    PasswordHashing hashing = const PasswordHashing(),
    void Function(String)? log,
  }) async {
    final now = clock ?? () => DateTime.now().toUtc();
    final chance = random ?? Random.secure();
    final void Function(String) write = log ?? stdout.writeln;

    Directory(config.dataDir).createSync(recursive: true);
    backupBeforeUpgrade(
      config.dataDir,
      newVersion: schemaVersionNow,
      now: now(),
    );
    final db = Database(
      NativeDatabase(File(p.join(config.dataDir, databaseName))),
    );
    final accounts = AccountService(
      db,
      clock: now,
      random: chance,
      hashing: hashing,
    );
    // Opens the database, which creates or upgrades it.
    final needsSetup = !await accounts.hasAdmin();

    final backups = Backups(config.dataDir, now);
    Future<void> backUp() async {
      try {
        await backups.runIfDue();
      } on Exception catch (error) {
        write('Backup failed: $error');
      }
    }

    await backUp();

    final setup = Setup(accounts, now, chance);
    final api = apiHandler(accounts, trustProxy: config.trustProxy);
    final handler = const Pipeline()
        .addMiddleware(_answerErrors(write))
        .addHandler(
          (request) => request.url.path == 'setup'
              ? setup.handle(request)
              : api(request),
        );
    final http = await io.serve(handler, InternetAddress.anyIPv4, config.port);

    if (needsSetup) {
      final base = '${config.url}'.replaceFirst(RegExp(r'/$'), '');
      write('Open $base/setup to create the admin account.');
      write('Setup code: ${setup.code}');
    }
    final timer = Timer.periodic(
      const Duration(hours: 1),
      (_) => unawaited(backUp()),
    );
    return ApporiumServer._(db, http, backups, timer);
  }

  Future<void> close() async {
    _timer.cancel();
    await _http.close(force: true);
    await _db.close();
  }
}

/// Turns what a handler throws into an API error, so that no details of a
/// failure reach the client.
Middleware _answerErrors(void Function(String) log) =>
    (inner) => (request) async {
      try {
        return await inner(request);
      } on Refused catch (refused) {
        return json(refused.error.toJson(), status: refused.status);
      } catch (error, stack) {
        log('$error\n$stack');
        return json({
          'code': 'server-error',
          'message': 'Something went wrong on the server.',
        }, status: 500);
      }
    };
