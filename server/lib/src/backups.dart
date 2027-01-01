import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

const databaseName = 'apporium.db';
const _every = Duration(days: 1);
const _keptFor = Duration(days: 7);

final _name = RegExp(r'^apporium-(\d{8}T\d{6}Z)(-before-upgrade)?\.db$');

/// Backs up a database that an older server wrote, before it is changed.
///
/// Refuses a database from a newer server, which this one could damage.
void backupBeforeUpgrade(
  String dataDir, {
  required int newVersion,
  required DateTime now,
}) {
  final path = p.join(dataDir, databaseName);
  if (!File(path).existsSync()) return;
  final database = sqlite3.open(path);
  try {
    final version = database.userVersion;
    if (version > newVersion) {
      throw StateError(
        'The database is from a newer version of Apporium. Use that version, '
        'or restore a backup made before the upgrade.',
      );
    }
    if (version == 0 || version == newVersion) return;
    _copy(database, dataDir, now, suffix: '-before-upgrade');
  } finally {
    database.close();
  }
}

/// The daily backups in the data folder.
class Backups {
  Backups(this.dataDir, this._now);

  final String dataDir;
  final DateTime Function() _now;

  Directory get _folder => Directory(p.join(dataDir, 'backups'));

  /// Makes a backup if the last daily one is a day old, and removes old ones.
  Future<void> runIfDue() async {
    final now = _now();
    final daily = _existing().where((b) => !b.beforeUpgrade);
    final due = daily.every((b) => now.difference(b.at) >= _every);
    if (due) {
      final database = sqlite3.open(p.join(dataDir, databaseName));
      try {
        _copy(database, dataDir, now);
      } finally {
        database.close();
      }
    }
    for (final backup in _existing()) {
      if (now.difference(backup.at) >= _keptFor) backup.file.deleteSync();
    }
  }

  List<({File file, DateTime at, bool beforeUpgrade})> _existing() => [
    if (_folder.existsSync())
      for (final file in _folder.listSync().whereType<File>())
        if (_name.firstMatch(p.basename(file.path)) case final match?)
          (
            file: file,
            at: DateTime.parse(match[1]!),
            beforeUpgrade: match[2] != null,
          ),
  ];
}

/// Writes a consistent copy of [database], even while it is in use.
void _copy(
  Database database,
  String dataDir,
  DateTime now, {
  String suffix = '',
}) {
  final folder = Directory(p.join(dataDir, 'backups'))
    ..createSync(recursive: true);
  final time = now.toUtc().toIso8601String().replaceAll(
    RegExp(r'[-:]|\.\d+'),
    '',
  );
  final target = p.join(folder.path, 'apporium-$time$suffix.db');
  // Writes beside the target first, so that a half backup never has its name.
  final partial = File('$target.partial');
  if (partial.existsSync()) partial.deleteSync();
  database.execute('VACUUM INTO ?', [partial.path]);
  partial.renameSync(target);
}
