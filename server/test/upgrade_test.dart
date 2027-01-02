import 'dart:io';
import 'dart:math';

import 'package:apporium_server/apporium_server.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  test('a database from step 4 keeps its listings', () async {
    final harness = await Harness.start();
    await harness.server.close();
    final path = p.join(harness.dataDir.path, 'apporium.db');
    File(path).deleteSync();
    final database = sqlite3.open(path);
    File('test/fixtures/db/schema_v2.sql')
        .readAsStringSync()
        .split(';\n')
        .where((s) => s.trim().isNotEmpty)
        .forEach(database.execute);
    database
      ..execute(
        "INSERT INTO providers VALUES ('codeberg', 'forgejo', "
        "'https://codeberg.org', NULL)",
      )
      ..execute(
        "INSERT INTO repositories VALUES ('r', 'codeberg', 'a/b', 0, NULL, "
        'NULL, NULL)',
      )
      ..execute(
        "INSERT INTO listings VALUES ('l', 'r', 'org.example.b', '[]', NULL, "
        "NULL, 'Kept', '', '', '', NULL, '[]', '[]', 0)",
      )
      ..close();

    await harness.boot();
    final listing = (await harness.server.catalog.listings()).single;
    expect((listing.name, listing.unsafeReason), ('Kept', null));
  });

  test('a database from step 3 keeps its accounts', () async {
    final harness = await Harness.start();
    await harness.server.close();

    // Puts a database as version 1 wrote it in place of the new one.
    final path = p.join(harness.dataDir.path, 'apporium.db');
    File(path).deleteSync();
    Directory(p.join(harness.dataDir.path, 'backups'))
        .deleteSync(recursive: true);
    final hash = await const PasswordHashing.forTests().hash(
      'owner-password',
      Random(1),
    );
    final database = sqlite3.open(path);
    File('test/fixtures/db/schema_v1.sql')
        .readAsStringSync()
        .split(';\n')
        .where((s) => s.trim().isNotEmpty)
        .forEach(database.execute);
    database
      ..execute("INSERT INTO accounts VALUES ('a1', 'owner', 'admin', 0)")
      ..execute("INSERT INTO sign_in_methods VALUES ('a1', 'password', ?)", [
        hash,
      ])
      ..close();

    await harness.boot();
    await harness.signIn('owner', 'owner-password');
    expect(await harness.server.catalog.providers(), hasLength(3));
    expect(await harness.server.catalog.listings(), isEmpty);
    expect(
      Directory(p.join(harness.dataDir.path, 'backups'))
          .listSync()
          .map((f) => p.basename(f.path)),
      contains(endsWith('-before-upgrade.db')),
    );
    final upgraded = sqlite3.open(path);
    addTearDown(upgraded.close);
    expect(upgraded.userVersion, 3);
  });
}
