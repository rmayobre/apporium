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

/// Raise this, and add a step to [Database.migration], when tables change.
const schemaVersionNow = 1;

@DriftDatabase(tables: [Accounts, SignInMethods, Sessions, Invites, Settings])
class Database extends _$Database {
  Database(super.executor);

  @override
  int get schemaVersion => schemaVersionNow;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
