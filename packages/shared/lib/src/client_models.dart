/// What the API says about accounts and about running a server, as
/// `server/openapi.yaml` describes it.
library;

import 'models.dart';

final class ServerInfo {
  ServerInfo.fromJson(JsonObject json)
    : version = json['version']! as String,
      apiVersions = (json['apiVersions']! as List<Object?>).cast(),
      signUpsOpen = json['signUps'] == 'open';

  final String version;
  final List<String> apiVersions;
  final bool signUpsOpen;
}

final class AccountInfo {
  AccountInfo.fromJson(JsonObject json)
    : id = json['id']! as String,
      username = json['username']! as String,
      role = json['role']! as String;

  final String id;
  final String username;

  /// `admin`, `curator` or `member`.
  final String role;

  bool get isAdmin => role == 'admin';
  bool get isCurator => isAdmin || role == 'curator';
}

final class SignedInSession {
  SignedInSession.fromJson(JsonObject json)
    : token = json['token']! as String,
      account = AccountInfo.fromJson(json['account']! as JsonObject);

  final String token;
  final AccountInfo account;
}

final class SessionInfo {
  SessionInfo.fromJson(JsonObject json)
    : id = json['id']! as String,
      client = json['client']! as String,
      lastUsedAt = DateTime.parse(json['lastUsedAt']! as String),
      current = json['current']! as bool;

  final String id;
  final String client;
  final DateTime lastUsedAt;
  final bool current;
}

final class SuggestionInfo {
  SuggestionInfo.fromJson(JsonObject json)
    : id = json['id']! as String,
      url = json['url']! as String,
      status = json['status']! as String;

  final String id;
  final String url;
  final String status;
}

final class ManagedApp {
  ManagedApp.fromJson(JsonObject json)
    : id = json['id']! as String,
      appId = json['appId'] as String?,
      name = json['name']! as String,
      private = json['private']! as bool,
      filePattern = json['filePattern'] as String?,
      unsafeReason = json['unsafeReason'] as String?,
      lastError = json['lastError'] as String?,
      held = json['held']! as int;

  final String id;
  final String? appId;
  final String name;
  final bool private;
  final String? filePattern;
  final String? unsafeReason;

  /// Why the last check of the repository failed.
  final String? lastError;
  final int held;
}

final class HeldReleaseInfo {
  HeldReleaseInfo.fromJson(JsonObject json)
    : listingId = json['listingId']! as String,
      appName = json['appName']! as String,
      tag = json['tag']! as String,
      reasons = (json['reasons']! as List<Object?>).cast();

  final String listingId;
  final String appName;
  final String tag;
  final List<String> reasons;
}

final class ReportInfo {
  ReportInfo.fromJson(JsonObject json)
    : id = json['id']! as String,
      listingId = json['listingId']! as String,
      appName = json['appName']! as String,
      username = json['username']! as String,
      reason = json['reason']! as String;

  final String id;
  final String listingId;
  final String appName;
  final String username;
  final String reason;
}

final class ProviderInfo {
  ProviderInfo.fromJson(JsonObject json)
    : id = json['id']! as String,
      kind = json['kind']! as String,
      url = json['url']! as String,
      hasToken = json['hasToken']! as bool,
      builtIn = json['builtIn']! as bool;

  final String id;
  final String kind;
  final String url;
  final bool hasToken;
  final bool builtIn;
}

final class ServerSettings {
  ServerSettings.fromJson(JsonObject json)
    : signUpsOpen = json['signUps'] == 'open',
      sources = json['sources']! as String,
      checkMinutes = json['checkMinutes']! as int;

  final bool signUpsOpen;

  /// `public`, `private` or `both`.
  final String sources;
  final int checkMinutes;
}

final class InviteInfo {
  InviteInfo.fromJson(JsonObject json)
    : code = json['code']! as String,
      expiresAt = DateTime.parse(json['expiresAt']! as String);

  final String code;
  final DateTime expiresAt;
}
