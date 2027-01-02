import 'dart:io';

import 'package:apporium_server/apporium_server.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  List<String> backups(Harness harness) {
    final folder = Directory(p.join(harness.dataDir.path, 'backups'));
    return [for (final file in folder.listSync()) p.basename(file.path)]
      ..sort();
  }

  test('a backup is made on start, then once a day', () async {
    final harness = await Harness.start();
    expect(backups(harness), ['apporium-20270101T120000Z.db']);

    harness.clock.advance(const Duration(hours: 23));
    await harness.server.backups.runIfDue();
    expect(backups(harness), hasLength(1));

    harness.clock.advance(const Duration(hours: 1));
    await harness.server.backups.runIfDue();
    expect(backups(harness), hasLength(2));
  });

  test('backups older than 7 days are removed', () async {
    final harness = await Harness.start();
    for (var day = 0; day < 10; day++) {
      harness.clock.advance(const Duration(days: 1));
      await harness.server.backups.runIfDue();
    }
    expect(backups(harness), hasLength(7));
    expect(backups(harness).first, 'apporium-20270105T120000Z.db');
  });

  test('putting a backup in place restores it', () async {
    final harness = await Harness.start();
    final admin = await harness.createAdmin();
    harness.clock.advance(const Duration(days: 1));
    await harness.server.backups.runIfDue();
    final backup = backups(harness).last;
    await harness.createMember(admin, 'sam');

    await harness.server.close();
    File(p.join(harness.dataDir.path, 'backups', backup))
        .copySync(p.join(harness.dataDir.path, 'apporium.db'));
    await harness.boot();

    final accounts = await harness.call(
      'GET',
      '/api/v1/admin/accounts',
      token: admin,
    );
    expect(accounts.list.map((a) => a['username']), ['owner']);
  });

  group('upgrading', () {
    late Directory folder;
    late String path;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('apporium-test-');
      path = p.join(folder.path, 'apporium.db');
    });
    tearDown(() => folder.deleteSync(recursive: true));

    void writeSchema(int version) => sqlite3.open(path)
      ..execute('CREATE TABLE t (x)')
      ..execute('PRAGMA user_version = $version')
      ..close();

    List<FileSystemEntity> saved() {
      final target = Directory(p.join(folder.path, 'backups'));
      return target.existsSync() ? target.listSync() : [];
    }

    test('an older database is backed up first', () {
      writeSchema(1);
      backupBeforeUpgrade(folder.path, newVersion: 2, now: DateTime.utc(2027));
      expect(
        p.basename(saved().single.path),
        'apporium-20270101T000000Z-before-upgrade.db',
      );
    });

    test('a current or missing database is left alone', () {
      backupBeforeUpgrade(folder.path, newVersion: 2, now: DateTime.utc(2027));
      writeSchema(2);
      backupBeforeUpgrade(folder.path, newVersion: 2, now: DateTime.utc(2027));
      expect(saved(), isEmpty);
    });

    test('a database from a newer server is refused', () {
      writeSchema(3);
      expect(
        () => backupBeforeUpgrade(
          folder.path,
          newVersion: 2,
          now: DateTime.utc(2027),
        ),
        throwsStateError,
      );
    });
  });
}
