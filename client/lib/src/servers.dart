import 'dart:convert';

import 'package:apporium_shared/client.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'store.dart';

/// One server the person uses, and who they are signed in as there.
class ServerConnection {
  ServerConnection(this.url, this.api, {this.username, this.role});

  final String url;
  final ApiClient api;
  String? username;
  String? role;

  /// What people read on screen.
  String get name => url.replaceFirst(RegExp('^https?://'), '');

  bool get signedIn => api.token != null;
  bool get isAdmin => role == 'admin';
  bool get isCurator => isAdmin || role == 'curator';
}

/// The servers the person uses (spec 009). Kept on the device.
class Servers extends ChangeNotifier {
  Servers(this._store, this._client, {required String? defaultServer}) {
    final saved = _store.read(_key);
    final list = saved == null
        ? [
            if (defaultServer != null) {'url': defaultServer},
          ]
        : (jsonDecode(saved) as List<Object?>).cast<Map<String, Object?>>();
    for (final entry in list) {
      final url = entry['url']! as String;
      all.add(
        ServerConnection(
          url,
          ApiClient(url, client: _client, token: entry['token'] as String?),
          username: entry['username'] as String?,
          role: entry['role'] as String?,
        ),
      );
    }
  }

  static const _key = 'servers';
  final Store _store;
  final http.Client _client;
  final all = <ServerConnection>[];

  ServerConnection? byUrl(String url) =>
      all.where((s) => s.url == url).firstOrNull;

  /// A connection to a server that is not in the list, for a link to an app
  /// there. It is not signed in and not kept.
  ServerConnection visit(String url) =>
      byUrl(url) ?? ServerConnection(url, ApiClient(url, client: _client));

  Future<void> add(String typed) async {
    final url = ApiClient.normalize(typed);
    if (url == null) {
      throw const ApiException(
        0,
        ApiError(code: 'url-invalid', message: 'That is not a web address.'),
      );
    }
    if (byUrl(url) != null) return;
    final api = ApiClient(url, client: _client);
    final info = await api.info();
    if (!info.apiVersions.contains('v1')) {
      throw ApiException(
        0,
        ApiError(
          code: 'version-mismatch',
          message:
              'That server uses a newer version of Apporium. Update this app.',
        ),
      );
    }
    all.add(ServerConnection(url, api));
    await _save();
  }

  Future<void> remove(ServerConnection server) async {
    all.remove(server);
    await _save();
  }

  Future<void> signedIn(
    ServerConnection server,
    SignedInSession session,
  ) async {
    server.api.token = session.token;
    server.username = session.account.username;
    server.role = session.account.role;
    await _save();
  }

  /// Ends the session on the server if it can, and forgets it here.
  Future<void> signOut(ServerConnection server) async {
    try {
      final current = (await server.api.sessions()).where((s) => s.current);
      for (final session in current) {
        await server.api.endSession(session.id);
      }
    } on ApiException {
      // Signing out here must work even when the server does not answer.
    }
    await forget(server);
  }

  /// For a session the server no longer has.
  Future<void> forget(ServerConnection server) async {
    server.api.token = null;
    server.username = null;
    server.role = null;
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    await _store.write(
      _key,
      jsonEncode([
        for (final s in all)
          {
            'url': s.url,
            'token': ?s.api.token,
            'username': ?s.username,
            'role': ?s.role,
          },
      ]),
    );
  }
}
