import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

import 'accounts.dart';
import 'api.dart';
import 'backups.dart';
import 'catalog/catalog.dart';
import 'catalog/community.dart';
import 'config.dart';
import 'database.dart';
import 'http.dart';
import 'passwords.dart';
import 'providers/provider.dart';
import 'secrets.dart';
import 'setup.dart';
import 'web.dart';

/// A running Apporium server.
class ApporiumServer {
  ApporiumServer._(
    this._db,
    this._http,
    this._client,
    this.backups,
    this.catalog,
    this._timers,
  );

  final Database _db;
  final HttpServer _http;
  final http.Client _client;
  final Backups backups;
  final Catalog catalog;
  final List<Timer> _timers;

  int get port => _http.port;

  static Future<ApporiumServer> start(
    Config config, {
    DateTime Function()? clock,
    Random? random,
    PasswordHashing hashing = const PasswordHashing(),
    void Function(String)? log,
    Transport? transport,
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

    final client = http.Client();
    final key = config.secretKey;
    final catalog = Catalog(
      db,
      transport: transport ?? Transport(client),
      clock: now,
      random: chance,
      log: write,
      secrets: key == null ? null : SecretBox(key, chance),
    );
    await catalog.addBuiltInProviders();

    final setup = Setup(accounts, now, chance);
    final api = apiHandler(
      accounts,
      catalog,
      Community(db, catalog, now, chance),
      publicUrl: config.url,
      trustProxy: config.trustProxy,
    );
    final web = webHandler(config.webDir);
    final handler = const Pipeline()
        .addMiddleware(allowOtherOrigins())
        .addMiddleware(_answerErrors(write))
        .addHandler(
          (request) => switch (request.url) {
            Uri(path: 'setup') => setup.handle(request),
            Uri(pathSegments: ['api', ...]) => api(request),
            _ => web?.call(request) ?? api(request),
          },
        );
    final listening = await io.serve(
      handler,
      InternetAddress.anyIPv4,
      config.port,
    );

    if (needsSetup) {
      final base = '${config.url}'.replaceFirst(RegExp(r'/$'), '');
      write('Open $base/setup to create the admin account.');
      write('Setup code: ${setup.code}');
    }
    Future<void> check() async {
      try {
        await catalog.checkDue();
      } catch (error, stack) {
        write('Checking for releases failed: $error\n$stack');
      }
    }

    // Looks every minute for repositories whose interval has passed.
    final timers = [
      Timer.periodic(const Duration(hours: 1), (_) => unawaited(backUp())),
      Timer.periodic(const Duration(minutes: 1), (_) => unawaited(check())),
    ];
    return ApporiumServer._(db, listening, client, backups, catalog, timers);
  }

  Future<void> close() async {
    for (final timer in _timers) {
      timer.cancel();
    }
    await _http.close(force: true);
    _client.close();
    await catalog.close();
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
