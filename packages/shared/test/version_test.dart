import 'dart:io';

import 'package:apporium_shared/apporium_shared.dart';
import 'package:test/test.dart';

/// The server and the client are released together under one version (003).
void main() {
  for (final pubspec in const [
    'pubspec.yaml',
    '../../server/pubspec.yaml',
    '../../client/pubspec.yaml',
  ]) {
    test('$pubspec is at $apporiumVersion', () {
      final line = File(pubspec)
          .readAsLinesSync()
          .firstWhere((line) => line.startsWith('version: '));
      expect(line.substring(9).split('+').first, apporiumVersion);
    });
  }
}
