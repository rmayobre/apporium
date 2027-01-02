/// What the server says about its catalog. Every time is in UTC, in ISO 8601
/// format (spec 003).
library;

typedef JsonObject = Map<String, Object?>;

List<String> _strings(Object? value) => (value! as List<Object?>).cast();

List<T> _list<T>(Object? value, T Function(JsonObject) read) => [
  for (final item in value! as List<Object?>) read(item! as JsonObject),
];

T? _optional<T>(Object? value, T Function(JsonObject) read) =>
    value == null ? null : read(value as JsonObject);

DateTime _time(Object? value) => DateTime.parse(value! as String);

/// One Android file of a release.
final class AppFileInfo {
  const AppFileInfo({
    required this.name,
    required this.url,
    required this.sha256,
    required this.size,
    required this.versionCode,
    required this.versionName,
    required this.minSdk,
    required this.targetSdk,
    required this.abis,
    required this.permissions,
    required this.certificates,
  });

  factory AppFileInfo.fromJson(JsonObject json) => AppFileInfo(
    name: json['name']! as String,
    url: json['url'] as String?,
    sha256: json['sha256']! as String,
    size: json['size']! as int,
    versionCode: json['versionCode']! as int,
    versionName: json['versionName']! as String,
    minSdk: json['minSdk']! as int,
    targetSdk: json['targetSdk']! as int,
    abis: _strings(json['abis']),
    permissions: _strings(json['permissions']),
    certificates: _strings(json['certificates']),
  );

  final String name;

  /// Where to download it. Null while the app is marked unsafe. For a private
  /// app it is on the server, and needs the session token.
  final String? url;
  final String sha256;
  final int size;
  final int versionCode;
  final String versionName;
  final int minSdk;
  final int targetSdk;

  /// Empty if the file fits every processor.
  final List<String> abis;
  final List<String> permissions;

  /// The SHA-256 digests of the signing certificates.
  final List<String> certificates;

  JsonObject toJson() => {
    'name': name,
    'url': url,
    'sha256': sha256,
    'size': size,
    'versionCode': versionCode,
    'versionName': versionName,
    'minSdk': minSdk,
    'targetSdk': targetSdk,
    'abis': abis,
    'permissions': permissions,
    'certificates': certificates,
  };
}

final class AppRelease {
  const AppRelease({
    required this.tag,
    required this.name,
    required this.notes,
    required this.prerelease,
    required this.publishedAt,
    required this.files,
  });

  factory AppRelease.fromJson(JsonObject json) => AppRelease(
    tag: json['tag']! as String,
    name: json['name']! as String,
    notes: json['notes']! as String,
    prerelease: json['prerelease']! as bool,
    publishedAt: _time(json['publishedAt']),
    files: _list(json['files'], AppFileInfo.fromJson),
  );

  final String tag;
  final String name;
  final String notes;
  final bool prerelease;
  final DateTime publishedAt;

  /// Empty for a web app.
  final List<AppFileInfo> files;

  JsonObject toJson() => {
    'tag': tag,
    'name': name,
    'notes': notes,
    'prerelease': prerelease,
    'publishedAt': publishedAt.toIso8601String(),
    'files': [for (final f in files) f.toJson()],
  };
}

/// Why an app must not be installed, as a curator wrote it.
final class UnsafeMark {
  const UnsafeMark({required this.reason, required this.since});

  factory UnsafeMark.fromJson(JsonObject json) => UnsafeMark(
    reason: json['reason']! as String,
    since: _time(json['since']),
  );

  final String reason;
  final DateTime since;

  JsonObject toJson() => {'reason': reason, 'since': since.toIso8601String()};
}

/// An app in a server's catalog.
final class CatalogApp {
  const CatalogApp({
    required this.id,
    required this.appId,
    required this.name,
    required this.summary,
    required this.description,
    required this.category,
    required this.iconUrl,
    required this.screenshots,
    required this.webUrl,
    required this.repositoryUrl,
    required this.private,
    required this.unsafe,
    required this.releases,
  });

  factory CatalogApp.fromJson(JsonObject json) => CatalogApp(
    id: json['id']! as String,
    appId: json['appId'] as String?,
    name: json['name']! as String,
    summary: json['summary']! as String,
    description: json['description']! as String,
    category: json['category']! as String,
    iconUrl: json['iconUrl'] as String?,
    screenshots: _strings(json['screenshots']),
    webUrl: json['webUrl'] as String?,
    repositoryUrl: json['repositoryUrl']! as String,
    private: json['private']! as bool,
    unsafe: _optional(json['unsafe'], UnsafeMark.fromJson),
    releases: _list(json['releases'], AppRelease.fromJson),
  );

  /// The listing on this server.
  final String id;

  /// The Android package name, or null for a web app.
  final String? appId;
  final String name;
  final String summary;
  final String description;
  final String category;
  final String? iconUrl;
  final List<String> screenshots;

  /// Where a web app lives.
  final String? webUrl;
  final String repositoryUrl;
  final bool private;
  final UnsafeMark? unsafe;

  /// Newest first. A list of apps holds only the newest stable release and any
  /// pre-release after it.
  final List<AppRelease> releases;

  JsonObject toJson() => {
    'id': id,
    'appId': appId,
    'name': name,
    'summary': summary,
    'description': description,
    'category': category,
    'iconUrl': iconUrl,
    'screenshots': screenshots,
    'webUrl': webUrl,
    'repositoryUrl': repositoryUrl,
    'private': private,
    'unsafe': unsafe?.toJson(),
    'releases': [for (final r in releases) r.toJson()],
  };
}
