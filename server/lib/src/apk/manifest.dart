import 'dart:convert';
import 'dart:typed_data';

import 'binary.dart';

// The numbers Android knows its attributes by. It reads these, not the names.
const _name = 0x01010003;
const _minSdk = 0x0101020c;
const _versionCode = 0x0101021b;
const _versionName = 0x0101021c;
const _targetSdk = 0x01010270;
const _versionCodeMajor = 0x01010576;

typedef Manifest = ({
  String packageName,
  int versionCode,
  String versionName,
  int minSdk,
  int targetSdk,
  List<String> permissions,
});

/// Reads the compiled `AndroidManifest.xml` of an APK.
Manifest readManifest(Uint8List bytes) {
  final document = Reader(bytes);
  if (document.u16() != 0x0003) throw damaged;
  document.take(6);

  var strings = const <String>[];
  var ids = const <int>[];
  String? packageName;
  String? split;
  var versionCode = 0;
  var versionCodeMajor = 0;
  var versionName = '';
  var minSdk = 1;
  int? targetSdk;
  final permissions = <String>{};
  var depth = 0;

  String string(int index) =>
      index >= 0 && index < strings.length ? strings[index] : throw damaged;

  while (document.remaining >= 8) {
    final start = document.position;
    final type = document.u16();
    final headerSize = document.u16();
    final size = document.u32();
    if (size < 8) throw damaged;
    document.position = start;
    final chunk = document.take(size);

    if (type == 0x0001) {
      strings = _strings(chunk);
    } else if (type == 0x0180) {
      final reader = Reader(chunk, headerSize);
      ids = [for (; reader.remaining >= 4;) reader.u32()];
    } else if (type == 0x0103) {
      depth--;
    } else if (type == 0x0102) {
      depth++;
      final element = Reader(chunk, headerSize);
      element.take(4);
      final tag = string(element.u32());
      final attributesAt = element.u16();
      final attributeSize = element.u16();
      final count = element.u16();

      for (var i = 0; i < count; i++) {
        final at = Reader(chunk, headerSize + attributesAt + i * attributeSize);
        final namespace = at.u32();
        final nameIndex = at.u32();
        at.take(4 + 3);
        final dataType = at.u8();
        final data = at.u32();

        final id = nameIndex < ids.length ? ids[nameIndex] : 0;
        final text = dataType == 0x03 ? string(data) : null;
        final number = dataType == 0x10 || dataType == 0x11 ? data : null;
        final plain = namespace == 0xffffffff;

        if (depth == 1 && tag == 'manifest') {
          if (plain && id == 0 && string(nameIndex) == 'package') {
            packageName = text;
          }
          if (plain && id == 0 && string(nameIndex) == 'split') split = text;
          if (id == _versionCode) versionCode = number ?? (throw damaged);
          if (id == _versionCodeMajor) versionCodeMajor = number ?? 0;
          if (id == _versionName) versionName = text ?? '';
        } else if (depth == 2 && tag == 'uses-sdk') {
          if (id == _minSdk) minSdk = number ?? (throw damaged);
          if (id == _targetSdk) targetSdk = number ?? (throw damaged);
        } else if (depth == 2 &&
            (tag == 'uses-permission' || tag == 'uses-permission-sdk-23')) {
          if (id == _name && text != null) permissions.add(text);
        }
      }
    }
  }

  if (split != null) {
    throw const ApkException(
      'This is one part of a split app, which cannot be installed alone.',
    );
  }
  final package = packageName;
  if (package == null ||
      !RegExp(r'^[A-Za-z]\w*(\.[A-Za-z]\w*)+$').hasMatch(package)) {
    throw damaged;
  }
  return (
    packageName: package,
    versionCode: (versionCodeMajor << 32) | versionCode,
    versionName: versionName,
    minSdk: minSdk,
    targetSdk: targetSdk ?? minSdk,
    permissions: permissions.toList()..sort(),
  );
}

List<String> _strings(Uint8List chunk) {
  final header = Reader(chunk, 8);
  final count = header.u32();
  header.take(4);
  final isUtf8 = header.u32() & 0x100 != 0;
  final stringsStart = header.u32();
  header.take(4);
  if (count > header.remaining ~/ 4) throw damaged;
  final offsets = [for (var i = 0; i < count; i++) header.u32()];

  String at(int offset) {
    final reader = Reader(chunk, stringsStart + offset);
    if (isUtf8) {
      int length() {
        final first = reader.u8();
        return first & 0x80 == 0 ? first : (first & 0x7f) << 8 | reader.u8();
      }

      length(); // The number of characters, which is not needed.
      return utf8.decode(reader.take(length()), allowMalformed: true);
    }
    var length = reader.u16();
    if (length & 0x8000 != 0) length = (length & 0x7fff) << 16 | reader.u16();
    if (length > reader.remaining ~/ 2) throw damaged;
    return String.fromCharCodes([
      for (var i = 0; i < length; i++) reader.u16(),
    ]);
  }

  return [for (final offset in offsets) at(offset)];
}
