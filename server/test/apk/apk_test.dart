import 'dart:io';
import 'dart:typed_data';

import 'package:apporium_server/src/apk/apk.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

String path(String name) => 'test/fixtures/apk/$name';

/// The certificate digests of the keys the fixtures were signed with.
final keys = {
  for (final line in File(path('certificates.txt')).readAsLinesSync())
    line.split(' ').first: line.split(' ').last,
};

Future<ApkInfo> read(String name) => readApk(File(path(name)));

Matcher refused(String words) => throwsA(
  isA<ApkException>().having((e) => e.message, 'message', contains(words)),
);

void main() {
  test('reads what the file says about itself', () async {
    final apk = await read('sample-1.apk');
    expect(apk.packageName, 'org.example.sample');
    expect(apk.versionCode, 1);
    expect(apk.versionName, '1.0');
    expect(apk.minSdk, 26);
    expect(apk.targetSdk, 36);
    expect(apk.permissions, [
      'android.permission.CAMERA',
      'android.permission.INTERNET',
    ]);
    expect(apk.abis, ['arm64-v8a', 'x86_64']);
    final bytes = File(path('sample-1.apk')).readAsBytesSync();
    expect(apk.sha256, '${sha256.convert(bytes)}');
    expect(apk.size, bytes.length);
    expect(apk.certificates, [keys['main']]);
  });

  for (final (file, key) in [
    ('sample-2.apk', 'main'),
    ('other-key.apk', 'other'),
    ('ec.apk', 'ec'),
    ('rsa4096.apk', 'big'),
    ('v2-only.apk', 'main'),
    ('v1-v2.apk', 'main'),
    ('large.apk', 'main'),
  ]) {
    test('accepts the signature of $file', () async {
      expect((await read(file)).certificates, [keys[key]]);
    });
  }

  // Android 8 reads the older signature, so both keys count (spec 006).
  for (final file in ['rotated-28.apk', 'rotated-33.apk']) {
    test('names both keys of $file, which was rotated', () async {
      expect(
        (await read(file)).certificates,
        unorderedEquals([keys['main'], keys['other']]),
      );
    });
  }

  test('refuses a file signed only the old way', () {
    expect(read('v1-only.apk'), refused('v2'));
  });

  test('refuses one part of a split app', () {
    expect(read('split.apk'), refused('split'));
  });

  group('a changed file', () {
    late Directory folder;

    setUp(() => folder = Directory.systemTemp.createTempSync('apporium-test-'));
    tearDown(() => folder.deleteSync(recursive: true));

    Future<ApkInfo> readBytes(List<int> bytes) =>
        readApk(File('${folder.path}/changed.apk')..writeAsBytesSync(bytes));

    /// Where [text] starts in [bytes].
    int find(Uint8List bytes, List<int> text) {
      for (var i = 0; i <= bytes.length - text.length; i++) {
        var j = 0;
        while (j < text.length && bytes[i + j] == text[j]) {
          j++;
        }
        if (j == text.length) return i;
      }
      throw StateError('not found');
    }

    Uint8List original(String name) =>
        Uint8List.fromList(File(path(name)).readAsBytesSync());

    test('is refused when a file inside changed', () {
      final bytes = original('sample-1.apk');
      bytes[find(bytes, 'library'.codeUnits)] ^= 1;
      expect(readBytes(bytes), refused('changed'));
    });

    test('is refused when the list of files changed', () {
      final bytes = original('sample-1.apk');
      // The time of the first entry in the central directory.
      bytes[find(bytes, [0x50, 0x4b, 0x01, 0x02]) + 12] ^= 1;
      expect(readBytes(bytes), refused('changed'));
    });

    test('is refused when a late part of a large file changed', () {
      final bytes = original('large.apk');
      bytes[2000000] ^= 1;
      expect(readBytes(bytes), refused('changed'));
    });

    test('is refused when the signature changed', () {
      final bytes = original('v2-only.apk');
      final magic = find(bytes, 'APK Sig Block 42'.codeUnits);
      // Inside the block's first pair, which is the v2 signature.
      final size = ByteData.sublistView(bytes)
          .getUint64(magic - 8, Endian.little);
      bytes[magic + 16 - size - 8 + 100] ^= 1;
      expect(readBytes(bytes), throwsA(isA<ApkException>()));
    });

    test('is refused when the v3 signature was taken out', () {
      final bytes = original('sample-1.apk');
      // Hides the v3 block under an ID that nothing reads.
      bytes[find(bytes, [0xc0, 0x68, 0x53, 0xf0])] ^= 1;
      expect(readBytes(bytes), refused('removed'));
    });

    test('is refused when cut short', () {
      final bytes = original('sample-1.apk');
      expect(
        readBytes(bytes.sublist(0, bytes.length - 100)),
        throwsA(isA<ApkException>()),
      );
    });

    test('is refused when it has no signature', () {
      final bytes = original('sample-1.apk');
      bytes[find(bytes, 'APK Sig Block 42'.codeUnits)] ^= 1;
      expect(readBytes(bytes), refused('not signed'));
    });

    test('is refused when it is not an APK at all', () {
      expect(readBytes([1, 2, 3]), throwsA(isA<ApkException>()));
      expect(readBytes(List.filled(5000, 0x50)), throwsA(isA<ApkException>()));
    });

    test('never fails in any other way, whatever byte is wrong', () async {
      final bytes = original('sample-1.apk');
      for (var i = 0; i < bytes.length; i += 97) {
        final changed = Uint8List.fromList(bytes)..[i] ^= 0xff;
        try {
          await readBytes(changed);
        } on ApkException {
          // Refused, as it should be.
        }
      }
    });
  });
}
