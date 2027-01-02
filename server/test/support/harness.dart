import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:apporium_server/apporium_server.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'fake_provider.dart';
import 'openapi.dart';

/// A clock that only moves when a test moves it (spec 011).
class TestClock {
  DateTime now = DateTime.utc(2027, 1, 1, 12);

  DateTime call() => now;

  void advance(Duration by) => now = now.add(by);
}

/// The real server on a temporary data folder, with cheap password hashing.
class Harness {
  Harness._(this.dataDir, this.clock);

  final Directory dataDir;
  final TestClock clock;
  final log = <String>[];
  late ApporiumServer server;

  /// Stands in for the providers. Tests never call real ones (spec 011).
  FakeProvider provider = FakeProvider();
  String? secretKey;
  String? webDir;

  static Future<Harness> start({
    bool trustProxy = false,
    String? secretKey,
    String? webDir,
  }) async {
    final harness =
        Harness._(
            Directory.systemTemp.createTempSync('apporium-test-'),
            TestClock(),
          )
          ..secretKey = secretKey
          ..webDir = webDir;
    await harness.boot(trustProxy: trustProxy);
    addTearDown(() async {
      await harness.server.close();
      harness.dataDir.deleteSync(recursive: true);
    });
    return harness;
  }

  Future<void> boot({bool trustProxy = false}) async {
    server = await ApporiumServer.start(
      Config(
        url: Uri.parse('https://apps.example.org'),
        dataDir: dataDir.path,
        port: 0,
        trustProxy: trustProxy,
        secretKey: secretKey,
        webDir: webDir,
      ),
      clock: clock.call,
      random: Random(1),
      hashing: const PasswordHashing.forTests(),
      log: log.add,
      transport: provider.transport,
    );
  }

  Uri uri(String path) => Uri.parse('http://127.0.0.1:${server.port}$path');

  Future<Reply> call(
    String method,
    String path, {
    Object? body,
    String? token,
    Map<String, String> headers = const {},
  }) async {
    final request = http.Request(method, uri(path))
      ..followRedirects = false
      ..headers.addAll(headers);
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    if (body is Map<String, String> && !path.startsWith('/api/')) {
      request.bodyFields = body;
    } else if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await http.Response.fromStream(await request.send());
    final asked = request.url.path;
    if (asked.startsWith('/api/')) {
      OpenApi.instance.check(
        method,
        asked,
        response.statusCode,
        response.headers['content-type'] ?? '',
        // A file is not text, and has no schema to check.
        response.headers['content-type']?.startsWith('application/json') ??
                false
            ? response.body
            : response.bodyBytes.isEmpty
            ? ''
            : 'bytes',
      );
    }
    return Reply(response);
  }

  /// The one-time setup code the server wrote to its log.
  String get setupCode =>
      RegExp(r'Setup code: (\S+)').firstMatch(log.join('\n'))![1]!;

  /// Creates the admin through the setup page and signs in.
  Future<String> createAdmin() async {
    final reply = await call(
      'POST',
      '/setup',
      body: {
        'code': setupCode,
        'username': 'owner',
        'password': 'owner-password',
      },
    );
    expect(reply.status, 200, reason: reply.text);
    return signIn('owner', 'owner-password');
  }

  Future<String> signIn(String username, String password) async {
    final reply = await call(
      'POST',
      '/api/v1/sessions',
      body: {'username': username, 'password': password},
    );
    expect(reply.status, 201, reason: reply.text);
    return reply.json['token']! as String;
  }

  /// Signs a new member up with a fresh invite.
  Future<String> createMember(String admin, String username) async {
    final invite = await call('POST', '/api/v1/admin/invites', token: admin);
    final reply = await call(
      'POST',
      '/api/v1/accounts',
      body: {
        'username': username,
        'password': '$username-password',
        'invite': invite.json['code'],
      },
    );
    expect(reply.status, 201, reason: reply.text);
    return reply.json['token']! as String;
  }
}

class Reply {
  Reply(this.response);

  final http.Response response;

  int get status => response.statusCode;
  String get text => response.body;
  Map<String, Object?> get json =>
      jsonDecode(response.body) as Map<String, Object?>;
  List<Map<String, Object?>> get list =>
      (jsonDecode(response.body) as List<Object?>).cast<Map<String, Object?>>();

  /// The fixed code of an API error.
  Object? get error => json['code'];
}
