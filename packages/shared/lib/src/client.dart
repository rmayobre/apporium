import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api.dart';
import 'client_models.dart';
import 'models.dart';

/// An API call that did not work.
final class ApiException implements Exception {
  const ApiException(this.status, this.error);

  /// 0 if no answer came.
  final int status;
  final ApiError error;

  @override
  String toString() => error.message;
}

const _unreachable = ApiException(
  0,
  ApiError(code: 'unreachable', message: 'The server did not answer.'),
);

/// One server's API, signed in if [token] is set.
class ApiClient {
  ApiClient(this.server, {required this.client, this.token});

  /// The address of the server, with no slash at the end.
  final String server;
  final http.Client client;
  String? token;

  static const _timeout = Duration(seconds: 30);

  /// The address as a person might type it, made usable. Null if it is not a
  /// web address.
  static String? normalize(String typed) {
    var text = typed.trim();
    if (text.isEmpty) return null;
    if (!text.contains('://')) text = 'https://$text';
    final url = Uri.tryParse(text);
    if (url == null ||
        !(url.isScheme('http') || url.isScheme('https')) ||
        url.host.isEmpty) {
      return null;
    }
    final path = url.path.replaceFirst(RegExp(r'/+$'), '');
    return '${url.origin}$path';
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$server$apiPrefix$path').replace(queryParameters: query);

  /// Who is asking, if signed in.
  Map<String, String> get headers => {
    if (token case final token?) 'authorization': 'Bearer $token',
  };

  Future<Object?> _send(String method, String path, [Object? body]) async {
    final request = http.Request(method, _uri(path))..headers.addAll(headers);
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await client.send(request).timeout(_timeout),
      ).timeout(_timeout);
    } on Exception {
      throw _unreachable;
    }
    final status = response.statusCode;
    try {
      final answer = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
      if (status >= 400) {
        throw ApiException(status, ApiError.fromJson(answer! as JsonObject));
      }
      return answer;
    } on ApiException {
      rethrow;
    } catch (_) {
      // Something else answers at this address.
      throw ApiException(
        status,
        const ApiError(
          code: 'not-apporium',
          message: 'This address does not answer like an Apporium server.',
        ),
      );
    }
  }

  Future<T> _one<T>(
    T Function(JsonObject) read,
    String method,
    String path, [
    Object? body,
  ]) async => read((await _send(method, path, body))! as JsonObject);

  Future<List<T>> _many<T>(
    T Function(JsonObject) read,
    String path, [
    String method = 'GET',
    Object? body,
  ]) async => [
    for (final item in (await _send(method, path, body))! as List<Object?>)
      read(item! as JsonObject),
  ];

  static String _e(String part) => Uri.encodeComponent(part);

  Future<ServerInfo> info() => _one(ServerInfo.fromJson, 'GET', '/server');

  // Accounts.

  Future<SignedInSession> signUp(
    String username,
    String password, {
    String? invite,
  }) => _one(SignedInSession.fromJson, 'POST', '/accounts', {
    'username': username,
    'password': password,
    'invite': ?invite,
  });

  Future<SignedInSession> signIn(String username, String password) => _one(
    SignedInSession.fromJson,
    'POST',
    '/sessions',
    {'username': username, 'password': password},
  );

  Future<AccountInfo> account() =>
      _one(AccountInfo.fromJson, 'GET', '/account');

  Future<List<SessionInfo>> sessions() =>
      _many(SessionInfo.fromJson, '/sessions');

  Future<void> endSession(String id) => _send('DELETE', '/sessions/${_e(id)}');

  Future<void> changePassword(String current, String next) =>
      _send('PUT', '/account/password', {'current': current, 'new': next});

  Future<void> deleteAccount(String password) =>
      _send('DELETE', '/account', {'password': password});

  Future<({JsonObject preferences, bool saveApps})> preferences() => _one(
    (json) => (
      preferences: json['preferences']! as JsonObject,
      saveApps: json['saveApps']! as bool,
    ),
    'GET',
    '/account/preferences',
  );

  Future<void> savePreferences(
    JsonObject preferences, {
    required bool saveApps,
  }) => _send('PUT', '/account/preferences', {
    'preferences': preferences,
    'saveApps': saveApps,
  });

  // The catalog.

  Future<List<CatalogApp>> apps() => _many(CatalogApp.fromJson, '/apps');

  Future<CatalogApp> app(String id) =>
      _one(CatalogApp.fromJson, 'GET', '/apps/${_e(id)}');

  /// Where a file of a private app is downloaded from, with [headers].
  Uri downloadUrl(String id, String tag, String file) =>
      _uri('/apps/${_e(id)}/download', {'tag': tag, 'file': file});

  Future<List<String>> installedApps() => _one(
    (json) => (json['apps']! as List<Object?>).cast<String>(),
    'GET',
    '/account/apps',
  );

  Future<void> saveInstalledApps(List<String> apps) =>
      _send('PUT', '/account/apps', {'apps': apps});

  Future<void> report(String id, String reason) =>
      _send('POST', '/apps/${_e(id)}/reports', {'reason': reason});

  Future<List<SuggestionInfo>> mySuggestions() =>
      _many(SuggestionInfo.fromJson, '/suggestions');

  Future<void> suggest(String url) =>
      _send('POST', '/suggestions', {'url': url});

  /// The IDs of apps as they change. It ends when the connection does.
  Stream<String> changes() async* {
    final request = http.Request('GET', _uri('/events'))
      ..headers.addAll(headers);
    final response = await client.send(request);
    if (response.statusCode != 200) throw _unreachable;
    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      if (!line.startsWith('data:')) continue;
      if (jsonDecode(line.substring(5)) case {'id': final String id}) yield id;
    }
  }

  // Curating.

  Future<List<SuggestionInfo>> waitingSuggestions() =>
      _many(SuggestionInfo.fromJson, '/manage/suggestions');

  Future<void> approveSuggestion(String id) =>
      _send('POST', '/manage/suggestions/${_e(id)}/approve');

  Future<void> rejectSuggestion(String id) =>
      _send('POST', '/manage/suggestions/${_e(id)}/reject');

  Future<List<ManagedApp>> managedApps() =>
      _many(ManagedApp.fromJson, '/manage/apps');

  Future<List<ManagedApp>> addApp(String url, {String? webUrl}) => _many(
    ManagedApp.fromJson,
    '/manage/apps',
    'POST',
    {'url': url, 'webUrl': ?webUrl},
  );

  /// Changes only the details given.
  Future<void> editApp(String id, JsonObject details) =>
      _send('PATCH', '/manage/apps/${_e(id)}', details);

  Future<void> removeApp(String id) =>
      _send('DELETE', '/manage/apps/${_e(id)}');

  Future<void> checkApp(String id) =>
      _send('POST', '/manage/apps/${_e(id)}/check');

  Future<void> markUnsafe(String id, String reason) =>
      _send('PUT', '/manage/apps/${_e(id)}/unsafe', {'reason': reason});

  Future<void> clearUnsafe(String id) =>
      _send('DELETE', '/manage/apps/${_e(id)}/unsafe');

  Future<List<HeldReleaseInfo>> heldReleases() =>
      _many(HeldReleaseInfo.fromJson, '/manage/held');

  Future<void> publishHeld(String id, String tag) =>
      _send('POST', '/manage/apps/${_e(id)}/release-held', {'tag': tag});

  Future<List<ReportInfo>> reports() =>
      _many(ReportInfo.fromJson, '/manage/reports');

  Future<void> closeReport(String id) =>
      _send('DELETE', '/manage/reports/${_e(id)}');

  // Administering.

  Future<List<AccountInfo>> accounts() =>
      _many(AccountInfo.fromJson, '/admin/accounts');

  Future<void> setRole(String id, String role) =>
      _send('PUT', '/admin/accounts/${_e(id)}/role', {'role': role});

  Future<void> resetPassword(String id, String password) => _send(
    'PUT',
    '/admin/accounts/${_e(id)}/password',
    {'password': password},
  );

  Future<ServerSettings> settings() =>
      _one(ServerSettings.fromJson, 'GET', '/admin/settings');

  Future<ServerSettings> saveSettings(JsonObject changes) =>
      _one(ServerSettings.fromJson, 'PUT', '/admin/settings', changes);

  Future<InviteInfo> createInvite() =>
      _one(InviteInfo.fromJson, 'POST', '/admin/invites');

  Future<List<ProviderInfo>> providers() =>
      _many(ProviderInfo.fromJson, '/admin/providers');

  Future<void> addProvider(String kind, String url) =>
      _send('POST', '/admin/providers', {'kind': kind, 'url': url});

  Future<void> removeProvider(String id) =>
      _send('DELETE', '/admin/providers/${_e(id)}');

  Future<void> saveToken(String id, String token) =>
      _send('PUT', '/admin/providers/${_e(id)}/token', {'token': token});

  Future<void> removeToken(String id) =>
      _send('DELETE', '/admin/providers/${_e(id)}/token');

  Future<List<String>> access(String appId) => _one(
    (json) => (json['accounts']! as List<Object?>).cast<String>(),
    'GET',
    '/admin/apps/${_e(appId)}/access',
  );

  Future<void> grant(String appId, String accountId) =>
      _send('PUT', '/admin/apps/${_e(appId)}/access/${_e(accountId)}');

  Future<void> revoke(String appId, String accountId) =>
      _send('DELETE', '/admin/apps/${_e(appId)}/access/${_e(accountId)}');
}
