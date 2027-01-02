import 'dart:async';
import 'dart:convert';

import 'package:apporium_shared/client.dart';
import 'package:flutter/foundation.dart';

import '../catalog.dart';
import '../servers.dart';
import '../store.dart';
import 'installer.dart';

/// Downloads a file and returns its path, refusing one that does not match.
typedef Fetch = Future<String> Function(
  Uri url, {
  required String sha256,
  required int size,
  required Map<String, String> headers,
});

/// An app Apporium installed, and the server its updates come from (spec 002).
class Record {
  Record({
    required this.appId,
    required this.server,
    required this.listing,
    required this.name,
    this.skipped,
  });

  factory Record.fromJson(Map<String, Object?> json) => Record(
    appId: json['appId']! as String,
    server: json['server']! as String,
    listing: json['listing']! as String,
    name: json['name']! as String,
    skipped: json['skipped'] as int?,
  );

  final String appId;
  String server;
  String listing;
  final String name;

  /// A version the person turned down.
  int? skipped;

  Map<String, Object?> toJson() => {
    'appId': appId,
    'server': server,
    'listing': listing,
    'name': name,
    'skipped': ?skipped,
  };
}

/// What there is to get for an app on this phone.
class Choice {
  const Choice(this.release, this.file, {this.problem});

  final AppRelease? release;
  final AppFileInfo? file;

  /// Why nothing can be installed.
  final String? problem;
}

/// The Android version of each API level the client can meet.
String androidName(int sdk) => switch (sdk) {
  26 => '8',
  27 => '8.1',
  28 => '9',
  29 => '10',
  30 => '11',
  31 => '12',
  32 => '12L',
  _ => '${sdk - 20}',
};

/// The file of the newest stable release that suits the phone.
Choice choose(CatalogApp app, DeviceInfo device) {
  final release =
      app.releases.where((r) => !r.prerelease).firstOrNull ??
      app.releases.firstOrNull;
  if (release == null) return const Choice(null, null);
  final fitting = [
    for (final file in release.files)
      if (file.abis.isEmpty || file.abis.any(device.abis.contains)) file,
  ];
  if (fitting.isEmpty) {
    return Choice(release, null, problem: 'Not made for this phone');
  }
  final runnable = fitting.where((f) => f.minSdk <= device.sdk).toList();
  if (runnable.isEmpty) {
    final needed = fitting.map((f) => f.minSdk).reduce((a, b) => a < b ? a : b);
    return Choice(
      release,
      null,
      problem: 'Needs Android ${androidName(needed)} or newer',
    );
  }
  // A file for this processor before one that fits them all.
  int rank(AppFileInfo file) {
    final at = device.abis.indexWhere(file.abis.contains);
    return at < 0 ? device.abis.length : at;
  }

  runnable.sort((a, b) => rank(a).compareTo(rank(b)));
  return Choice(release, runnable.first);
}

/// Whether Android would accept [file] over [installed].
bool sameKey(InstalledPackage installed, AppFileInfo file) =>
    file.certificates.any(installed.certificates.contains);

/// The apps on this phone that Apporium looks after.
class Library extends ChangeNotifier {
  Library(
    this.installer,
    this._store,
    this._servers,
    this._catalog,
    this._fetch,
  ) {
    final saved = _store.read(_key);
    if (saved != null) {
      for (final entry in jsonDecode(saved) as List<Object?>) {
        final record = Record.fromJson(entry! as Map<String, Object?>);
        records[record.appId] = record;
      }
    }
    _catalog.addListener(_catalogChanged);
    unawaited(refresh());
  }

  static const _key = 'library';
  final Installer installer;
  final Store _store;
  final Servers _servers;
  final Catalog _catalog;
  final Fetch _fetch;

  final records = <String, Record>{};
  final _installed = <String, InstalledPackage>{};

  /// Apps being downloaded or installed.
  final busy = <String>{};
  DeviceInfo? device;
  bool _disposed = false;

  InstalledPackage? installed(String appId) => _installed[appId];

  void _catalogChanged() => unawaited(refresh());

  Iterable<String> get _wanted => {
    ...records.keys,
    for (final entry in _catalog.apps) ?entry.app.appId,
  };

  /// Asks Android again what is installed.
  Future<void> refresh() async {
    device ??= await installer.device();
    var changed = false;
    for (final appId in _wanted.toList()) {
      final found = await installer.installed(appId);
      if (found == null) {
        _installed.remove(appId);
        // Removed outside Apporium.
        final record = records[appId];
        if (record != null && !busy.contains(appId)) {
          records.remove(appId);
          changed = true;
          await _sync(record.server, remove: appId);
        }
      } else {
        _installed[appId] = found;
      }
    }
    if (changed) await _save();
    _notify();
  }

  /// The listing on the server the app gets its updates from. Null if that
  /// server no longer lists it or was removed.
  CatalogApp? listing(Record record) => _catalog.apps
      .expand((e) => e.offers)
      .where(
        (o) => o.server.url == record.server && o.app.appId == record.appId,
      )
      .firstOrNull
      ?.app;

  /// Whether it is certain that updates have stopped. A server that does not
  /// answer is not certain.
  bool orphaned(Record record) =>
      _servers.byUrl(record.server) == null ||
      (!_catalog.loading &&
          !_catalog.errors.containsKey(record.server) &&
          listing(record) == null);

  /// Other servers that list the app.
  List<Offer> others(Record record) => [
    for (final entry in _catalog.apps)
      for (final offer in entry.offers)
        if (offer.app.appId == record.appId &&
            offer.server.url != record.server)
          offer,
  ];

  /// The file that would update the app, if there is one the person has not
  /// skipped.
  Choice? update(Record record) {
    final app = listing(record);
    final on = _installed[record.appId];
    final phone = device;
    if (app == null || on == null || phone == null || app.unsafe != null) {
      return null;
    }
    final choice = choose(app, phone);
    final file = choice.file;
    if (file == null ||
        file.versionCode <= on.versionCode ||
        file.versionCode == record.skipped ||
        !sameKey(on, file)) {
      return null;
    }
    return choice;
  }

  /// Installed apps their server now calls unsafe (spec 006).
  List<(Record, CatalogApp)> get unsafe => [
    for (final record in records.values)
      if (_installed.containsKey(record.appId))
        if (listing(record) case final app? when app.unsafe != null)
          (record, app),
  ];

  /// What [file] asks for that the installed app does not have.
  List<String> newPermissions(String appId, AppFileInfo file) {
    final on = _installed[appId];
    if (on == null) return const [];
    return file.permissions.where((p) => !on.permissions.contains(p)).toList();
  }

  Future<void> skip(Record record, int versionCode) async {
    record.skipped = versionCode;
    await _save();
    _notify();
  }

  Future<void> switchServer(Record record, Offer offer) async {
    await _sync(record.server, remove: record.appId);
    record
      ..server = offer.server.url
      ..listing = offer.app.id
      ..skipped = null;
    await _save();
    await _sync(record.server, add: record.appId);
    _notify();
  }

  /// Downloads, checks and installs. Throws an [ApiException] that says what
  /// went wrong.
  Future<void> install(
    ServerConnection server,
    CatalogApp app,
    AppRelease release,
    AppFileInfo file,
  ) async {
    final appId = app.appId!;
    if (!busy.add(appId)) return;
    _notify();
    try {
      // A private file comes through the server, and only the server gets the
      // session token.
      final url = app.private
          ? server.api.downloadUrl(app.id, release.tag, file.name)
          : Uri.parse(file.url!);
      final path = await _fetch(
        url,
        sha256: file.sha256,
        size: file.size,
        headers: app.private ? server.api.headers : const {},
      );
      final result = await installer.install(path, appId);
      if (!result.ok) {
        if (result.problem!.isEmpty) return;
        throw ApiException(
          0,
          ApiError(code: 'install-failed', message: result.problem!),
        );
      }
      records[appId] = Record(
        appId: appId,
        server: server.url,
        listing: app.id,
        name: app.name,
      );
      await _save();
      await _sync(server.url, add: appId);
    } finally {
      busy.remove(appId);
      await refresh();
    }
  }

  Future<void> uninstall(String appId) async {
    await installer.uninstall(appId);
    await refresh();
  }

  /// Keeps the account's list of installed apps up to date (spec 004). Each
  /// server hears only about the apps installed from it.
  Future<void> _sync(String url, {String? add, String? remove}) async {
    final server = _servers.byUrl(url);
    if (server == null || !server.signedIn) return;
    try {
      final saved = await server.api.installedApps();
      await server.api.saveInstalledApps(
        {...saved.where((a) => a != remove), ?add}.toList(),
      );
    } on ApiException {
      // The person turned the list off, or the server is not reachable.
    }
  }

  Future<void> _save() => _store.write(
    _key,
    jsonEncode([for (final r in records.values) r.toJson()]),
  );

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _catalog.removeListener(_catalogChanged);
    super.dispose();
  }
}
