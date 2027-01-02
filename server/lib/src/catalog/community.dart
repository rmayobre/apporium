import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../accounts.dart';
import '../database.dart';
import 'catalog.dart';

const _longestReason = 2000;
const _largestPreferences = 8 * 1024;
const _mostApps = 2000;

Refused _refused(String code, String message, [int status = 400]) =>
    Refused(status, code, message);

String _reason(String value) {
  final reason = value.trim();
  if (reason.isEmpty || reason.length > _longestReason) {
    throw _refused(
      'reason-invalid',
      'Give a reason of at most $_longestReason characters.',
    );
  }
  return reason;
}

typedef Profile = ({
  Map<String, Object?> preferences,
  bool saveApps,
  List<String> apps,
});

/// What people and curators add around the catalog: unsafe marks, reports,
/// access to private apps and what an account saves.
class Community {
  Community(this._db, this._catalog, this._clock, this._random);

  final Database _db;
  final Catalog _catalog;
  final DateTime Function() _clock;
  final Random _random;

  int get _now => _clock().millisecondsSinceEpoch;

  // Unsafe apps and reports (spec 006).

  Future<void> markUnsafe(String listingId, String reason) async {
    await _catalog.listing(listingId);
    await (_db.update(
      _db.listings,
    )..where((l) => l.id.equals(listingId))).write(
      ListingsCompanion(
        unsafeReason: Value(_reason(reason)),
        unsafeSince: Value(_now),
      ),
    );
    await _catalog.changed(listingId);
  }

  Future<void> clearUnsafe(String listingId) async {
    await _catalog.listing(listingId);
    await (_db.update(
      _db.listings,
    )..where((l) => l.id.equals(listingId))).write(
      const ListingsCompanion(
        unsafeReason: Value(null),
        unsafeSince: Value(null),
      ),
    );
    await _catalog.changed(listingId);
  }

  /// One report for each person and app. A second one replaces the first.
  Future<void> report(String listingId, String accountId, String reason) async {
    final text = _reason(reason);
    await _db
        .into(_db.reports)
        .insert(
          ReportsCompanion.insert(
            id: base64Url
                .encode([for (var i = 0; i < 12; i++) _random.nextInt(256)])
                .replaceAll('=', ''),
            listingId: listingId,
            accountId: accountId,
            reason: text,
            createdAt: _now,
          ),
          onConflict: DoUpdate(
            (_) =>
                ReportsCompanion(reason: Value(text), createdAt: Value(_now)),
            target: [_db.reports.listingId, _db.reports.accountId],
          ),
        );
  }

  Future<List<Report>> reports() => (_db.select(
    _db.reports,
  )..orderBy([(r) => OrderingTerm.asc(r.createdAt)])).get();

  /// Removes a report that a curator has dealt with.
  Future<void> closeReport(String id) async {
    final removed = await (_db.delete(
      _db.reports,
    )..where((r) => r.id.equals(id))).go();
    if (removed == 0) throw _refused('not-found', 'No such report.', 404);
  }

  // Private apps (spec 004).

  /// The private listings an account was given.
  Future<Set<String>> grantsOf(String accountId) async => {
    for (final g in await (_db.select(
      _db.grants,
    )..where((g) => g.accountId.equals(accountId))).get())
      g.listingId,
  };

  Future<List<String>> grantedAccounts(String listingId) async => [
    for (final g in await (_db.select(
      _db.grants,
    )..where((g) => g.listingId.equals(listingId))).get())
      g.accountId,
  ];

  Future<void> grant(String listingId, String accountId) async {
    await _catalog.listing(listingId);
    final account = await (_db.select(
      _db.accounts,
    )..where((a) => a.id.equals(accountId))).getSingleOrNull();
    if (account == null) {
      throw _refused('not-found', 'No such account.', 404);
    }
    await _db
        .into(_db.grants)
        .insert(
          GrantsCompanion.insert(listingId: listingId, accountId: accountId),
          mode: InsertMode.insertOrIgnore,
        );
    await _catalog.changed(listingId);
  }

  Future<void> revoke(String listingId, String accountId) async {
    await (_db.delete(_db.grants)..where(
          (g) => g.listingId.equals(listingId) & g.accountId.equals(accountId),
        ))
        .go();
  }

  // What an account saves (spec 004).

  Future<Profile> profile(String accountId) async {
    final row = await (_db.select(
      _db.profiles,
    )..where((p) => p.accountId.equals(accountId))).getSingleOrNull();
    return (
      preferences: row == null
          ? <String, Object?>{}
          : jsonDecode(row.preferences) as Map<String, Object?>,
      saveApps: row?.saveApps ?? true,
      apps: row?.apps ?? const [],
    );
  }

  /// Turning the app list off also forgets it.
  Future<void> savePreferences(
    String accountId,
    Map<String, Object?> preferences, {
    required bool saveApps,
  }) async {
    final text = jsonEncode(preferences);
    if (utf8.encode(text).length > _largestPreferences) {
      throw _refused('too-large', 'The preferences are too large.', 413);
    }
    await _db
        .into(_db.profiles)
        .insertOnConflictUpdate(
          ProfilesCompanion(
            accountId: Value(accountId),
            preferences: Value(text),
            saveApps: Value(saveApps),
            apps: saveApps ? const Value.absent() : const Value([]),
          ),
        );
  }

  /// [apps] are the Android package names the person installed.
  Future<void> saveApps(String accountId, List<String> apps) async {
    if (!(await profile(accountId)).saveApps) {
      throw _refused(
        'app-list-off',
        'This account does not keep a list of apps.',
        409,
      );
    }
    if (apps.length > _mostApps || apps.any((a) => a.length > 255)) {
      throw _refused('too-large', 'The list of apps is too large.', 413);
    }
    await _db
        .into(_db.profiles)
        .insert(
          ProfilesCompanion.insert(
            accountId: accountId,
            apps: Value(apps.toSet().toList()),
          ),
          onConflict: DoUpdate(
            (_) => ProfilesCompanion(apps: Value(apps.toSet().toList())),
          ),
        );
  }
}
