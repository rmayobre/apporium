import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

import 'binary.dart';
import 'manifest.dart';
import 'signature.dart';
import 'zip.dart';

export 'binary.dart' show ApkException;

/// What the server records about an Android file. It is read from the file
/// alone, and the file is not kept (spec 005).
typedef ApkInfo = ({
  String packageName,
  int versionCode,
  String versionName,
  int minSdk,
  int targetSdk,
  List<String> permissions,
  List<String> abis,
  List<String> certificates,
  String sha256,
  int size,
});

const _largestManifest = 4 * 1024 * 1024;

/// Reads and checks an APK. Throws [ApkException] if it is not a complete
/// Android package with a valid signature.
Future<ApkInfo> readApk(File file) {
  final path = file.path;
  // Off the main isolate, since a large file takes a while.
  return Isolate.run(() async {
    final digest = await sha256.bind(File(path).openRead()).first;
    final open = File(path).openSync();
    try {
      final zip = readZip(open);
      final certificates = verifyApk(open, zip);
      final entry = zip.entries['AndroidManifest.xml'] ?? (throw damaged);
      final manifest = readManifest(readEntry(open, entry, _largestManifest));
      final library = RegExp(r'^lib/([^/]+)/[^/]+\.so$');
      return (
        packageName: manifest.packageName,
        versionCode: manifest.versionCode,
        versionName: manifest.versionName,
        minSdk: manifest.minSdk,
        targetSdk: manifest.targetSdk,
        permissions: manifest.permissions,
        abis: {
          for (final name in zip.entries.keys)
            if (library.firstMatch(name) case final match?) match[1]!,
        }.toList()..sort(),
        certificates: certificates,
        sha256: '$digest',
        size: open.lengthSync(),
      );
    } on FormatException {
      throw damaged;
    } on RangeError {
      throw damaged;
    } finally {
      open.closeSync();
    }
  });
}
