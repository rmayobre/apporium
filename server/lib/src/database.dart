import 'dart:convert';

import 'package:drift/drift.dart';

part 'database.g.dart';

/// Times are stored as milliseconds since 1970, in UTC.
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get username => text().unique()();
  TextColumn get role => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// How a person signs in, kept apart from the account so that one account can
/// gain an email address or OIDC later (spec 004).
class SignInMethods extends Table {
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get secret => text()();

  @override
  Set<Column<Object>> get primaryKey => {accountId, kind};
}

class Sessions extends Table {
  TextColumn get id => text()();
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get tokenHash => text().unique()();
  TextColumn get client => text()();
  IntColumn get createdAt => integer()();
  IntColumn get lastUsedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Invites extends Table {
  TextColumn get codeHash => text()();
  IntColumn get expiresAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {codeHash};
}

/// Settings the admin changes while the server runs.
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

/// A git provider the server knows, built in or added by the admin.
class Providers extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get url => text().unique()();

  /// The admin's token, encrypted.
  TextColumn get token => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A repository someone asked to have listed.
class Suggestions extends Table {
  TextColumn get id => text()();
  TextColumn get url => text()();
  TextColumn get accountId => text().nullable().references(
    Accounts,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A repository with at least one listing, and how its last check went.
class Repositories extends Table {
  TextColumn get id => text()();
  TextColumn get providerId => text().references(Providers, #id)();
  TextColumn get path => text()();
  BoolColumn get private => boolean()();
  TextColumn get etag => text().nullable()();
  IntColumn get lastCheckedAt => integer().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {providerId, path},
  ];
}

/// An app in the catalog: one app ID of a repository, or a web app.
class Listings extends Table {
  TextColumn get id => text()();
  TextColumn get repositoryId =>
      text().references(Repositories, #id, onDelete: KeyAction.cascade)();

  /// Null for a web app.
  TextColumn get appId => text().nullable()();

  /// The SHA-256 digests of the approved signing certificates.
  TextColumn get certificates => text().map(const StringList())();
  TextColumn get filePattern => text().nullable()();
  TextColumn get liveUrl => text().nullable()();
  TextColumn get name => text()();
  TextColumn get summary => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  TextColumn get iconUrl => text().nullable()();
  TextColumn get screenshots => text().map(const StringList())();

  /// Details a person changed, which stay as they are (spec 004).
  TextColumn get edited => text().map(const StringList())();
  IntColumn get createdAt => integer()();

  /// Why a curator marked it unsafe, and when. Null while it is not.
  TextColumn get unsafeReason => text().nullable()();
  IntColumn get unsafeSince => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Releases extends Table {
  TextColumn get listingId =>
      text().references(Listings, #id, onDelete: KeyAction.cascade)();
  TextColumn get tag => text()();
  TextColumn get name => text()();
  TextColumn get notes => text()();
  BoolColumn get prerelease => boolean()();
  IntColumn get publishedAt => integer()();

  /// Why it waits for a curator. Empty once it is published.
  TextColumn get heldFor => text().map(const StringList())();

  @override
  Set<Column<Object>> get primaryKey => {listingId, tag};
}

/// What the server learned about one Android file. It keeps no copy.
class ReleaseFiles extends Table {
  TextColumn get listingId => text()();
  TextColumn get tag => text()();
  TextColumn get name => text()();

  /// Where the server fetches it, which may need the provider token.
  TextColumn get url => text()();

  /// Where clients fetch it from a public repository.
  TextColumn get publicUrl => text().withDefault(const Constant(''))();
  TextColumn get stamp => text()();
  TextColumn get sha256 => text()();
  IntColumn get size => integer()();
  IntColumn get versionCode => integer()();
  TextColumn get versionName => text()();
  IntColumn get minSdk => integer()();
  IntColumn get targetSdk => integer()();
  TextColumn get abis => text().map(const StringList())();
  TextColumn get permissions => text().map(const StringList())();
  TextColumn get certificates => text().map(const StringList())();

  @override
  Set<Column<Object>> get primaryKey => {listingId, tag, name};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (listing_id, tag) REFERENCES releases (listing_id, tag) '
        'ON DELETE CASCADE',
  ];
}

/// A person's report that an app is unsafe.
class Reports extends Table {
  TextColumn get id => text()();
  TextColumn get listingId =>
      text().references(Listings, #id, onDelete: KeyAction.cascade)();
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get reason => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {listingId, accountId},
  ];
}

/// Which accounts may see a private app.
class Grants extends Table {
  TextColumn get listingId =>
      text().references(Listings, #id, onDelete: KeyAction.cascade)();
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {listingId, accountId};
}

/// What a person saves on the server.
class Profiles extends Table {
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get preferences => text().withDefault(const Constant('{}'))();
  BoolColumn get saveApps => boolean().withDefault(const Constant(true))();
  TextColumn get apps =>
      text().map(const StringList()).withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {accountId};
}

class StringList extends TypeConverter<List<String>, String> {
  const StringList();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<Object?>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Raise this, and add a step to [Database.migration], when tables change.
const schemaVersionNow = 3;

@DriftDatabase(
  tables: [
    Accounts,
    SignInMethods,
    Sessions,
    Invites,
    Settings,
    Providers,
    Suggestions,
    Repositories,
    Listings,
    Releases,
    ReleaseFiles,
    Reports,
    Grants,
    Profiles,
  ],
)
class Database extends _$Database {
  Database(super.executor);

  @override
  int get schemaVersion => schemaVersionNow;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) => transaction(() async {
      if (from < 2) {
        for (final table in <TableInfo<Table, Object?>>[
          providers,
          suggestions,
          repositories,
          listings,
          releases,
          releaseFiles,
        ]) {
          await migrator.createTable(table);
        }
      }
      if (from == 2) {
        await migrator.addColumn(listings, listings.unsafeReason);
        await migrator.addColumn(listings, listings.unsafeSince);
        await migrator.addColumn(releaseFiles, releaseFiles.publicUrl);
      }
      if (from < 3) {
        await migrator.createTable(reports);
        await migrator.createTable(grants);
        await migrator.createTable(profiles);
      }
    }),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
