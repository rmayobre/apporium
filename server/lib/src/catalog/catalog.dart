import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../accounts.dart';
import '../apk/apk.dart';
import '../database.dart';
import '../providers/adapters.dart';
import '../providers/provider.dart';
import '../secrets.dart';
import 'app_file.dart';
import 'checks.dart';

const appFileName = 'apporium.yaml';

/// The largest APK the server will download to look at.
const largestApk = 1024 * 1024 * 1024;

const _largestFiles = 12;
const _pendingPerPerson = 20;

/// Providers every server knows.
const builtInProviders = [
  (id: 'github', kind: ProviderKind.github, url: 'https://github.com'),
  (id: 'gitlab', kind: ProviderKind.gitlab, url: 'https://gitlab.com'),
  (id: 'codeberg', kind: ProviderKind.forgejo, url: 'https://codeberg.org'),
];

typedef Change = ({String listingId, bool private});

/// Which repositories the server lists (spec 004).
enum Sources { public, private, both }

/// The details of a listing a curator can change.
typedef Details = ({
  String? name,
  String? summary,
  String? description,
  String? category,
  String? iconUrl,
  List<String>? screenshots,
  String? liveUrl,
});

typedef _Source = ({Repository repository, GitProvider provider});

/// A release file and what the server found in it.
typedef _Looked = ({ProviderAsset asset, String stamp, ApkInfo apk});

Refused _refused(String code, String message, [int status = 400]) =>
    Refused(status, code, message);

/// Suggestions, listings and the checking of their releases.
class Catalog {
  Catalog(
    this._db, {
    required this._transport,
    required this._clock,
    required this._random,
    required this._log,
    this._secrets,
  });

  final Database _db;
  final Transport _transport;
  final DateTime Function() _clock;
  final Random _random;
  final void Function(String) _log;

  /// Null if the server was started without a key for tokens.
  final SecretBox? _secrets;

  final _changes = StreamController<Change>.broadcast();

  /// An event for each listing that changed, for clients that are open.
  Stream<Change> get changes => _changes.stream;

  Future<void> close() => _changes.close();

  /// Tells open clients. [private] is looked up unless the listing is gone.
  Future<void> changed(String listingId, {bool? private}) async {
    if (_changes.isClosed) return;
    final hidden =
        private ?? (await repositoryOf(await listing(listingId))).private;
    if (!_changes.isClosed) {
      _changes.add((listingId: listingId, private: hidden));
    }
  }

  int get _now => _clock().millisecondsSinceEpoch;

  String _id() => base64Url
      .encode([for (var i = 0; i < 12; i++) _random.nextInt(256)])
      .replaceAll('=', '');

  Future<void> addBuiltInProviders() async {
    for (final built in builtInProviders) {
      await _db
          .into(_db.providers)
          .insert(
            ProvidersCompanion.insert(
              id: built.id,
              kind: built.kind.name,
              url: built.url,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  // Providers.

  Future<List<Provider>> providers() => _db.select(_db.providers).get();

  /// Adds a privately run GitLab, Gitea or Forgejo server.
  Future<Provider> addProvider(ProviderKind kind, String address) async {
    final url = Uri.tryParse(address.trim().replaceFirst(RegExp(r'/+$'), ''));
    if (url == null ||
        !(url.isScheme('https') || url.isScheme('http')) ||
        url.host.isEmpty ||
        url.hasQuery ||
        url.userInfo.isNotEmpty ||
        kind == ProviderKind.github) {
      throw _refused(
        'provider-invalid',
        'Give the address of a GitLab, Gitea or Forgejo server.',
      );
    }
    if ((await providers()).any((p) => p.url == '$url')) {
      throw _refused('provider-exists', 'That provider is already there.', 409);
    }
    return _db
        .into(_db.providers)
        .insertReturning(
          ProvidersCompanion.insert(id: _id(), kind: kind.name, url: '$url'),
        );
  }

  Future<void> removeProvider(String id) async {
    if (builtInProviders.any((p) => p.id == id)) {
      throw _refused('provider-built-in', 'That provider is built in.', 409);
    }
    final used = await (_db.select(
      _db.repositories,
    )..where((r) => r.providerId.equals(id))).get();
    if (used.isNotEmpty) {
      throw _refused(
        'provider-in-use',
        'Apps are listed from that provider.',
        409,
      );
    }
    final removed = await (_db.delete(
      _db.providers,
    )..where((p) => p.id.equals(id))).go();
    if (removed == 0) throw _refused('not-found', 'No such provider.', 404);
  }

  /// Saves or, with null, removes a provider's token.
  Future<void> setToken(String providerId, String? token) async {
    final secrets = _secrets;
    if (token != null && secrets == null) {
      throw _refused(
        'no-secret-key',
        'Set APPORIUM_SECRET_KEY on the server to save tokens.',
        409,
      );
    }
    final changed =
        await (_db.update(
          _db.providers,
        )..where((p) => p.id.equals(providerId))).write(
          ProvidersCompanion(
            token: Value(token == null ? null : secrets!.seal(token)),
          ),
        );
    if (changed == 0) throw _refused('not-found', 'No such provider.', 404);
    // Answers may differ with another token.
    await (_db.update(_db.repositories)
          ..where((r) => r.providerId.equals(providerId)))
        .write(const RepositoriesCompanion(etag: Value(null)));
  }

  GitProvider _adapter(Provider row) {
    final sealed = row.token;
    final token = sealed == null ? null : _secrets?.open(sealed);
    if (sealed != null && token == null) {
      _log(
        'The token for ${row.url} cannot be read. APPORIUM_SECRET_KEY is '
        'missing or changed.',
      );
    }
    return providerFor(
      ProviderKind.values.byName(row.kind),
      Uri.parse(row.url),
      _transport,
      token: token,
    );
  }

  /// Which provider and repository an address points to.
  Future<({Provider provider, String path})> _locate(String address) async {
    final url = Uri.tryParse(address.trim());
    final unknown = _refused(
      'repository-invalid',
      'Give the address of a repository on a provider this server knows.',
    );
    if (url == null || url.userInfo.isNotEmpty) throw unknown;
    for (final provider in await providers()) {
      final base = Uri.parse(provider.url);
      if (url.scheme != base.scheme ||
          url.host.toLowerCase() != base.host ||
          url.port != base.port) {
        continue;
      }
      final under = base.pathSegments.where((s) => s.isNotEmpty).toList();
      var parts = url.pathSegments.where((s) => s.isNotEmpty).toList();
      if (parts.length < under.length ||
          parts.take(under.length).join('/') != under.join('/')) {
        continue;
      }
      parts = parts.skip(under.length).toList();
      // GitLab nests groups, and puts pages of a project after a dash.
      final isGitLab = provider.kind == ProviderKind.gitlab.name;
      final dash = parts.indexOf('-');
      if (isGitLab && dash >= 0) parts = parts.sublist(0, dash);
      if (!isGitLab && parts.length > 2) parts = parts.sublist(0, 2);
      if (parts.length < 2) throw unknown;
      parts.last = parts.last.replaceFirst(RegExp(r'\.git$'), '');
      if (parts.any((s) => !RegExp(r'^[\w.-]+$').hasMatch(s) || s == '..')) {
        throw unknown;
      }
      return (provider: provider, path: parts.join('/'));
    }
    throw unknown;
  }

  // Suggestions.

  Future<Suggestion> suggest(String address, {required String by}) async {
    final found = await _locate(address);
    final url = '${found.provider.url}/${found.path}';
    final pending = await suggestions();
    if (pending.any((s) => s.url.toLowerCase() == url.toLowerCase())) {
      throw _refused(
        'already-suggested',
        'That repository is already waiting for approval.',
        409,
      );
    }
    if (pending.where((s) => s.accountId == by).length >= _pendingPerPerson) {
      throw _refused(
        'too-many-suggestions',
        'Wait until your other suggestions are answered.',
        429,
      );
    }
    return _db
        .into(_db.suggestions)
        .insertReturning(
          SuggestionsCompanion.insert(
            id: _id(),
            url: url,
            accountId: Value(by),
            status: 'pending',
            createdAt: _now,
          ),
        );
  }

  Future<List<Suggestion>> suggestions() =>
      (_db.select(_db.suggestions)
            ..where((s) => s.status.equals('pending'))
            ..orderBy([(s) => OrderingTerm.asc(s.createdAt)]))
          .get();

  Future<List<Suggestion>> suggestionsBy(String accountId) =>
      (_db.select(_db.suggestions)
            ..where((s) => s.accountId.equals(accountId))
            ..orderBy([(s) => OrderingTerm.asc(s.createdAt)]))
          .get();

  Future<List<Listing>> approve(
    String suggestionId, {
    bool allowPrivate = true,
  }) async {
    final suggestion = await _suggestion(suggestionId);
    final added = await add(suggestion.url, allowPrivate: allowPrivate);
    await _answer(suggestionId, 'approved');
    return added;
  }

  Future<void> reject(String suggestionId) async {
    await _suggestion(suggestionId);
    await _answer(suggestionId, 'rejected');
  }

  Future<Suggestion> _suggestion(String id) async =>
      await (_db.select(_db.suggestions)
            ..where((s) => s.id.equals(id) & s.status.equals('pending')))
          .getSingleOrNull() ??
      (throw _refused('not-found', 'No such suggestion.', 404));

  Future<void> _answer(String id, String status) =>
      (_db.update(_db.suggestions)..where((s) => s.id.equals(id))).write(
        SuggestionsCompanion(status: Value(status)),
      );

  // Listings.

  Future<List<Listing>> listings() => (_db.select(
    _db.listings,
  )..orderBy([(l) => OrderingTerm.asc(l.name)])).get();

  Future<List<Release>> releasesOf(String listingId) =>
      (_db.select(_db.releases)
            ..where((r) => r.listingId.equals(listingId))
            ..orderBy([(r) => OrderingTerm.desc(r.publishedAt)]))
          .get();

  Future<List<ReleaseFile>> filesOf(String listingId, String tag) =>
      (_db.select(_db.releaseFiles)
            ..where((f) => f.listingId.equals(listingId) & f.tag.equals(tag))
            ..orderBy([(f) => OrderingTerm.asc(f.name)]))
          .get();

  Future<Repository> repositoryOf(Listing listing) => (_db.select(
    _db.repositories,
  )..where((r) => r.id.equals(listing.repositoryId))).getSingle();

  Future<Sources> sources() async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.name.equals('sources'))).getSingleOrNull();
    return Sources.values.asNameMap()[row?.value] ?? Sources.both;
  }

  Future<void> setSources(Sources value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(name: 'sources', value: value.name),
      );

  Future<Duration> checkInterval() async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.name.equals('checkMinutes'))).getSingleOrNull();
    return Duration(minutes: int.tryParse(row?.value ?? '') ?? 60);
  }

  Future<void> setCheckInterval(Duration value) async {
    if (value.inMinutes < 5 || value.inDays > 7) {
      throw _refused(
        'interval-invalid',
        'Checks run between 5 minutes and 7 days apart.',
      );
    }
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            name: 'checkMinutes',
            value: '${value.inMinutes}',
          ),
        );
  }

  /// Lists what the repository at [address] releases: one listing for each app
  /// ID among its APKs, or a web app if it has a live address.
  /// [allowPrivate] is off for curators, who must not reach into what the
  /// admin's token can read (spec 004).
  Future<List<Listing>> add(
    String address, {
    String? liveUrl,
    bool allowPrivate = true,
  }) async {
    final found = await _locate(address);
    final provider = _adapter(found.provider);
    try {
      if (!allowPrivate && (await provider.repository(found.path)).private) {
        throw _refused(
          'provider-failed',
          'Not found on ${Uri.parse(found.provider.url).host}.',
          502,
        );
      }
      final added = await _add(found.provider, provider, found.path, liveUrl);
      for (final listing in added) {
        await changed(listing.id);
      }
      return added;
    } on ProviderException catch (error) {
      throw _refused('provider-failed', error.message, 502);
    } on ApkException catch (error) {
      throw _refused('file-invalid', error.message);
    }
  }

  Future<List<Listing>> _add(
    Provider row,
    GitProvider provider,
    String path,
    String? liveUrl,
  ) async {
    final info = await provider.repository(path);
    final allowed = await sources();
    if (allowed == (info.private ? Sources.public : Sources.private)) {
      throw _refused(
        'source-not-allowed',
        'This server does not list '
            '${info.private ? 'private' : 'public'} repositories.',
        403,
      );
    }
    final appFile = AppFile.parse(await provider.readFile(path, appFileName));
    final releases = [...?(await provider.releases(path)).releases]
      ..sort((a, b) => a.publishedAt.compareTo(b.publishedAt));
    final live = _liveUrl(liveUrl) ?? appFile.liveUrl;

    // The newest stable release, and any pre-release after it.
    final stable = releases.lastIndexWhere((r) => !r.prerelease);
    final wanted = releases.sublist(stable < 0 ? 0 : stable);

    final looked = <ProviderRelease, List<_Looked>>{};
    if (live == null) {
      for (final release in wanted) {
        looked[release] = await _look(provider, release, appFile.filePattern);
      }
    }
    final appIds = <String, List<String>>{};
    // The newest file of each app ID says which key is approved.
    for (final files in looked.values) {
      for (final file in files) {
        appIds[file.apk.packageName] = file.apk.certificates;
      }
    }
    if (live == null && appIds.isEmpty) {
      throw _refused(
        'nothing-to-list',
        'The latest release has no APK, and there is no address of a web app.',
      );
    }

    final repository = await _repository(row, path, info.private);
    final existing = await (_db.select(
      _db.listings,
    )..where((l) => l.repositoryId.equals(repository.id))).get();
    final icon = appFile.icon == null
        ? info.iconUrl
        : provider.fileUrl(path, appFile.icon!);

    Future<Listing> create(String? appId, List<String> certificates) => _db
        .into(_db.listings)
        .insertReturning(
          ListingsCompanion.insert(
            id: _id(),
            repositoryId: repository.id,
            appId: Value(appId),
            certificates: certificates,
            filePattern: Value(appFile.filePattern),
            liveUrl: Value(live),
            name: appFile.name ?? info.name,
            summary: appFile.summary ?? info.description,
            description: appFile.description ?? info.description,
            category: appFile.category ?? '',
            iconUrl: Value(icon),
            screenshots: [
              for (final s in appFile.screenshots) provider.fileUrl(path, s),
            ],
            edited: const [],
            createdAt: _now,
          ),
        );

    final added = <Listing>[];
    if (live != null) {
      if (existing.any((l) => l.appId == null)) {
        throw _refused('already-listed', 'That web app is listed.', 409);
      }
      final listing = await create(null, const []);
      for (final release in wanted) {
        await _save(listing, release, const [], const []);
      }
      added.add(listing);
    } else {
      final known = {for (final l in existing) l.appId};
      for (final MapEntry(key: appId, value: certificates) in appIds.entries) {
        if (known.contains(appId)) continue;
        final listing = await create(appId, certificates);
        for (final release in wanted) {
          final files = [
            for (final f in looked[release]!)
              if (f.apk.packageName == appId) f,
          ];
          if (files.isNotEmpty) await _judge(listing, release, files);
        }
        added.add(listing);
      }
      if (added.isEmpty) {
        throw _refused('already-listed', 'Those apps are listed.', 409);
      }
    }
    return added;
  }

  String? _liveUrl(String? value) {
    if (value == null) return null;
    final url = Uri.tryParse(value);
    if (url == null || !url.isScheme('https') || url.host.isEmpty) {
      throw _refused('url-invalid', 'A web app needs an https address.');
    }
    return '$url';
  }

  Future<Repository> _repository(
    Provider provider,
    String path,
    bool private,
  ) async {
    final existing =
        await (_db.select(_db.repositories)..where(
              (r) => r.providerId.equals(provider.id) & r.path.equals(path),
            ))
            .getSingleOrNull();
    return existing ??
        await _db
            .into(_db.repositories)
            .insertReturning(
              RepositoriesCompanion.insert(
                id: _id(),
                providerId: provider.id,
                path: path,
                private: private,
                lastCheckedAt: Value(_now),
              ),
            );
  }

  Future<void> edit(String listingId, Details details) async {
    final listing = await this.listing(listingId);
    final liveUrl = _liveUrl(details.liveUrl);
    final edited = {
      ...listing.edited,
      if (details.name != null) 'name',
      if (details.summary != null) 'summary',
      if (details.description != null) 'description',
      if (details.category != null) 'category',
      if (details.iconUrl != null) 'iconUrl',
      if (details.screenshots != null) 'screenshots',
      if (liveUrl != null) 'liveUrl',
    };
    await (_db.update(
      _db.listings,
    )..where((l) => l.id.equals(listingId))).write(
      ListingsCompanion(
        name: Value.absentIfNull(details.name),
        summary: Value.absentIfNull(details.summary),
        description: Value.absentIfNull(details.description),
        category: Value.absentIfNull(details.category),
        iconUrl: Value.absentIfNull(details.iconUrl),
        screenshots: Value.absentIfNull(details.screenshots),
        liveUrl: Value.absentIfNull(liveUrl),
        edited: Value(edited.toList()),
      ),
    );
    await changed(listingId);
  }

  /// A curator's rule for which files to take, or null for all APKs.
  Future<void> setFilePattern(String listingId, String? pattern) async {
    final listing = await this.listing(listingId);
    await (_db.update(
      _db.listings,
    )..where((l) => l.id.equals(listingId))).write(
      ListingsCompanion(
        filePattern: Value(pattern),
        edited: Value({...listing.edited, 'filePattern'}.toList()),
      ),
    );
    await (_db.update(_db.repositories)
          ..where((r) => r.id.equals(listing.repositoryId)))
        .write(const RepositoriesCompanion(etag: Value(null)));
  }

  Future<void> remove(String listingId) async {
    final listing = await this.listing(listingId);
    final private = (await repositoryOf(listing)).private;
    await (_db.delete(_db.listings)..where((l) => l.id.equals(listingId))).go();
    final others = await (_db.select(
      _db.listings,
    )..where((l) => l.repositoryId.equals(listing.repositoryId))).get();
    if (others.isEmpty) {
      await (_db.delete(
        _db.repositories,
      )..where((r) => r.id.equals(listing.repositoryId))).go();
    }
    await changed(listingId, private: private);
  }

  /// A curator lets a held release through. Its signing key is trusted from
  /// then on.
  Future<void> releaseHeld(String listingId, String tag) async {
    final listing = await this.listing(listingId);
    final files = await filesOf(listingId, tag);
    final release =
        await (_db.select(_db.releases)
              ..where((r) => r.listingId.equals(listingId) & r.tag.equals(tag)))
            .getSingleOrNull();
    // A release without files could not be read, so there is nothing to offer.
    if (release == null || release.heldFor.isEmpty || files.isEmpty) {
      throw _refused('not-held', 'No such release is waiting.', 404);
    }
    // Android cannot update one app into another, whatever a curator says.
    if (release.heldFor.contains(appIdChanged)) {
      throw _refused(
        'app-id-changed',
        'This release is a different app. Add it as its own listing.',
        409,
      );
    }
    await _db.transaction(() async {
      await (_db.update(
        _db.listings,
      )..where((l) => l.id.equals(listing.id))).write(
        ListingsCompanion(certificates: Value(files.first.certificates)),
      );
      await (_db.update(_db.releases)
            ..where((r) => r.listingId.equals(listingId) & r.tag.equals(tag)))
          .write(const ReleasesCompanion(heldFor: Value([])));
    });
    await changed(listingId);
  }

  Future<Listing> listing(String id) async =>
      await (_db.select(
        _db.listings,
      )..where((l) => l.id.equals(id))).getSingleOrNull() ??
      (throw _refused('not-found', 'No such listing.', 404));

  /// Every release that waits for a curator.
  Future<List<({Listing listing, Release release})>> held() async {
    final names = {for (final l in await listings()) l.id: l};
    final releases = await (_db.select(
      _db.releases,
    )..orderBy([(r) => OrderingTerm.desc(r.publishedAt)])).get();
    return [
      for (final r in releases)
        if (r.heldFor.isNotEmpty) (listing: names[r.listingId]!, release: r),
    ];
  }

  /// The content of a release file, fetched with the provider token.
  Future<({int? length, Stream<List<int>> content})> fetch(
    Listing listing,
    ReleaseFile file,
  ) async {
    final repository = await repositoryOf(listing);
    final row = await (_db.select(
      _db.providers,
    )..where((p) => p.id.equals(repository.providerId))).getSingle();
    try {
      final response = await _adapter(row).open(file.url);
      return (length: response.contentLength, content: response.stream);
    } on ProviderException catch (error) {
      throw _refused('provider-failed', error.message, 502);
    }
  }

  // Checking for releases.

  Future<void>? _checking;

  /// Checks every repository that was last checked an interval ago or longer.
  /// A call made while one is running waits for that one.
  Future<void> checkDue() =>
      _checking ??= _checkDue().whenComplete(() => _checking = null);

  Future<void> _checkDue() async {
    final interval = await checkInterval();
    final due =
        await (_db.select(_db.repositories)..where(
              (r) =>
                  r.lastCheckedAt.isNull() |
                  r.lastCheckedAt.isSmallerOrEqualValue(
                    _now - interval.inMilliseconds,
                  ),
            ))
            .get();
    for (final repository in due) {
      await check(repository.id);
    }
  }

  /// Looks for new and changed releases of one repository.
  Future<void> check(String repositoryId) async {
    final repository = await (_db.select(
      _db.repositories,
    )..where((r) => r.id.equals(repositoryId))).getSingle();
    final row = await (_db.select(
      _db.providers,
    )..where((p) => p.id.equals(repository.providerId))).getSingle();

    String? error;
    var etag = repository.etag;
    try {
      etag = await _check((repository: repository, provider: _adapter(row)));
    } on ProviderException catch (e) {
      error = e.notFound ? 'The repository or a file is gone.' : e.message;
      etag = null;
    } catch (e) {
      // Caught whatever it is, so that one repository cannot stop the others.
      error = 'The check failed.';
      etag = null;
      _log('Checking ${row.url}/${repository.path}: $e');
    }
    await (_db.update(
      _db.repositories,
    )..where((r) => r.id.equals(repositoryId))).write(
      RepositoriesCompanion(
        etag: Value(etag),
        lastError: Value(error),
        lastCheckedAt: Value(_now),
      ),
    );
  }

  /// Returns the etag to remember.
  Future<String?> _check(_Source source) async {
    final (:repository, :provider) = source;
    final page = await provider.releases(
      repository.path,
      etag: repository.etag,
    );
    final releases = page.releases;
    if (releases == null) return page.etag;
    releases.sort((a, b) => a.publishedAt.compareTo(b.publishedAt));

    final listed = await (_db.select(
      _db.listings,
    )..where((l) => l.repositoryId.equals(repository.id))).get();
    final appIds = {for (final l in listed) ?l.appId};
    var newRelease = false;
    final seen = <String, List<_Looked>>{};

    for (final listing in listed) {
      final known = {for (final r in await releasesOf(listing.id)) r.tag: r};
      // Releases older than the ones first listed are history.
      final since = known.values.isEmpty
          ? listing.createdAt
          : known.values.map((r) => r.publishedAt).reduce(min);

      for (final release in releases) {
        final before = known[release.tag];
        if (before == null &&
            release.publishedAt.millisecondsSinceEpoch <= since) {
          continue;
        }
        if (listing.appId == null) {
          newRelease |= before == null;
          await _save(listing, release, const [], const []);
          continue;
        }
        if (before == null) {
          final key = '${release.tag} ${listing.filePattern}';
          final files =
              seen[key] ?? await _lookSafely(listing, release, provider);
          if (files == null) continue;
          seen[key] = files;
          final mine = [
            for (final f in files)
              if (f.apk.packageName == listing.appId) f,
          ];
          // An app ID no listing of this repository has is a changed one.
          final strange = [
            for (final f in files)
              if (!appIds.contains(f.apk.packageName)) f,
          ];
          if (mine.isEmpty && strange.isEmpty) continue;
          newRelease = true;
          await _judge(listing, release, mine.isEmpty ? strange : mine);
        } else {
          await _recheck(
            listing,
            before,
            release,
            provider,
            // Files are often still uploading when a release appears.
            mayGrow: release == releases.last,
          );
        }
      }
    }
    if (newRelease) await _refresh(source, listed);
    return page.etag;
  }

  /// The files of a new release, or null after holding one that is invalid.
  Future<List<_Looked>?> _lookSafely(
    Listing listing,
    ProviderRelease release,
    GitProvider provider,
  ) async {
    try {
      return await _look(provider, release, listing.filePattern);
    } on ApkException catch (error) {
      await _save(listing, release, const [], [error.message]);
      return null;
    }
  }

  /// Holds a published release whose files changed (spec 006).
  Future<void> _recheck(
    Listing listing,
    Release before,
    ProviderRelease release,
    GitProvider provider, {
    required bool mayGrow,
  }) async {
    final stored = await filesOf(listing.id, before.tag);
    final assets = {
      for (final a in _choose(release, listing.filePattern)) a.name: a,
    };
    // A release that was held because a file could not be read is tried again
    // once its files change, which gives it a new set of stamps.
    if (stored.isEmpty) {
      if (before.heldFor.isEmpty) return;
      final files = await _lookSafely(listing, release, provider);
      final mine = [
        ...?files?.where((f) => f.apk.packageName == listing.appId),
      ];
      if (mine.isNotEmpty) await _judge(listing, release, mine);
      return;
    }
    var changed = false;
    for (final file in stored) {
      final asset = assets[file.name];
      if (asset == null) continue;
      final stamp = await provider.stamp(asset);
      if (stamp == file.stamp) continue;
      final looked = await _lookAt(provider, asset, stamp);
      if (looked.apk.sha256 == file.sha256) {
        await (_db.update(_db.releaseFiles)..where(
              (f) =>
                  f.listingId.equals(listing.id) &
                  f.tag.equals(before.tag) &
                  f.name.equals(file.name),
            ))
            .write(
              ReleaseFilesCompanion(
                stamp: Value(stamp),
                url: Value(asset.url),
                publicUrl: Value(asset.publicUrl),
              ),
            );
      } else {
        changed = true;
      }
    }
    if (!changed) {
      final known = {for (final f in stored) f.name};
      if (!mayGrow ||
          before.heldFor.isNotEmpty ||
          known.containsAll(assets.keys)) {
        return;
      }
      final files = await _lookSafely(listing, release, provider);
      final mine = [
        ...?files?.where((f) => f.apk.packageName == listing.appId),
      ];
      if (mine.length > stored.length) await _judge(listing, release, mine);
      return;
    }
    final files = [
      for (final asset in assets.values)
        await _lookAt(provider, asset, await provider.stamp(asset)),
    ];
    await _save(
      listing,
      release,
      [
        for (final f in files)
          if (f.apk.packageName == listing.appId) f,
      ],
      ['A file changed after the release was published.'],
    );
  }

  /// Reads the details again, leaving what a person changed.
  Future<void> _refresh(_Source source, List<Listing> listed) async {
    final (:repository, :provider) = source;
    final path = repository.path;
    final info = await provider.repository(path);
    final appFile = AppFile.parse(await provider.readFile(path, appFileName));
    for (final listing in listed) {
      Value<T> keep<T>(String field, T value) =>
          listing.edited.contains(field) ? const Value.absent() : Value(value);
      await (_db.update(
        _db.listings,
      )..where((l) => l.id.equals(listing.id))).write(
        ListingsCompanion(
          name: keep('name', appFile.name ?? info.name),
          summary: keep('summary', appFile.summary ?? info.description),
          description: keep(
            'description',
            appFile.description ?? info.description,
          ),
          category: keep('category', appFile.category ?? ''),
          iconUrl: keep(
            'iconUrl',
            appFile.icon == null
                ? info.iconUrl
                : provider.fileUrl(path, appFile.icon!),
          ),
          screenshots: keep('screenshots', [
            for (final s in appFile.screenshots) provider.fileUrl(path, s),
          ]),
          filePattern: keep('filePattern', appFile.filePattern),
        ),
      );
    }
    await (_db.update(_db.repositories)
          ..where((r) => r.id.equals(repository.id)))
        .write(RepositoriesCompanion(private: Value(info.private)));
  }

  List<ProviderAsset> _choose(ProviderRelease release, String? pattern) => [
    for (final asset in release.assets)
      if (asset.name.toLowerCase().endsWith('.apk') &&
          (pattern == null || matchesPattern(pattern, asset.name)))
        asset,
  ].take(_largestFiles).toList();

  Future<List<_Looked>> _look(
    GitProvider provider,
    ProviderRelease release,
    String? pattern,
  ) async => [
    for (final asset in _choose(release, pattern))
      await _lookAt(provider, asset, await provider.stamp(asset)),
  ];

  /// Downloads a file, reads it and deletes it (spec 005).
  Future<_Looked> _lookAt(
    GitProvider provider,
    ProviderAsset asset,
    String stamp,
  ) async {
    final folder = Directory.systemTemp.createTempSync('apporium-apk-');
    try {
      final file = File(p.join(folder.path, 'download.apk'));
      await provider.download(asset, file, limit: largestApk);
      return (asset: asset, stamp: stamp, apk: await readApk(file));
    } finally {
      folder.deleteSync(recursive: true);
    }
  }

  /// Applies the checks of spec 006 and saves the release.
  Future<void> _judge(
    Listing listing,
    ProviderRelease release,
    List<_Looked> files,
  ) async {
    final current = await this.listing(listing.id);
    // A stable release follows the last stable one. A pre-release follows
    // whatever was published last.
    final published = (await releasesOf(listing.id)).where(
      (r) =>
          r.heldFor.isEmpty &&
          r.tag != release.tag &&
          (release.prerelease || !r.prerelease),
    );
    final last = published.isEmpty
        ? const <ReleaseFile>[]
        : await filesOf(listing.id, published.first.tag);
    await _save(
      listing,
      release,
      files,
      releaseProblems(
        [for (final f in files) checked(f.apk)],
        appId: current.appId!,
        certificates: current.certificates,
        published: [
          for (final f in last)
            (
              appId: current.appId!,
              versionCode: f.versionCode,
              certificates: f.certificates,
              abis: f.abis,
            ),
        ],
      ),
    );
  }

  /// Saves a release, with the files it has now. A held release is not
  /// offered, so its new checksums reach nobody until a curator lets it through.
  Future<void> _save(
    Listing listing,
    ProviderRelease release,
    List<_Looked> files,
    List<String> heldFor,
  ) async {
    await _db.transaction(() async {
      await _write(listing, release, files, heldFor);
    });
    await changed(listing.id);
  }

  Future<void> _write(
    Listing listing,
    ProviderRelease release,
    List<_Looked> files,
    List<String> heldFor,
  ) async {
    await _db
        .into(_db.releases)
        .insertOnConflictUpdate(
          ReleasesCompanion.insert(
            listingId: listing.id,
            tag: release.tag,
            name: release.name,
            notes: release.notes,
            prerelease: release.prerelease,
            publishedAt: release.publishedAt.millisecondsSinceEpoch,
            heldFor: heldFor,
          ),
        );
    await (_db.delete(_db.releaseFiles)..where(
          (f) => f.listingId.equals(listing.id) & f.tag.equals(release.tag),
        ))
        .go();
    for (final f in files) {
      await _db
          .into(_db.releaseFiles)
          .insert(
            ReleaseFilesCompanion.insert(
              listingId: listing.id,
              tag: release.tag,
              name: f.asset.name,
              url: f.asset.url,
              publicUrl: Value(f.asset.publicUrl),
              stamp: f.stamp,
              sha256: f.apk.sha256,
              size: f.apk.size,
              versionCode: f.apk.versionCode,
              versionName: f.apk.versionName,
              minSdk: f.apk.minSdk,
              targetSdk: f.apk.targetSdk,
              abis: f.apk.abis,
              permissions: f.apk.permissions,
              certificates: f.apk.certificates,
            ),
          );
    }
    if (heldFor.isNotEmpty) {
      _log('Held ${listing.name} ${release.tag}: ${heldFor.join(' ')}');
    }
  }
}
