import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;

import 'binary.dart';
import 'keys.dart';
import 'zip.dart';

/// APK Signature Scheme v2, v3 and v3.1, as described at
/// https://source.android.com/docs/security/features/apksigning.
const _v2 = 0x7109871a;
const _v3 = 0xf05368c0;
const _v31 = 0x1b93ad61;

/// Set in a v2 signature to say which newer one must also be there.
const _strippingProtection = 0xbeeff00d;

const _megabyte = 1024 * 1024;

const _notSigned = ApkException('The file is not signed.');
const _onlyV1 = ApkException(
  'The file is signed only the old way. It needs APK Signature Scheme v2 or '
  'newer.',
);
const _changed = ApkException('The file was changed after it was signed.');

/// Checks the signatures of the APK and returns the SHA-256 digest of every
/// certificate any Android version would see as the signer.
List<String> verifyApk(RandomAccessFile file, Zip zip) {
  ApkException unsigned() =>
      zip.entries.keys.any((n) => RegExp(r'^META-INF/.*\.SF$').hasMatch(n))
      ? _onlyV1
      : _notSigned;

  // The signing block ends right before the list of files.
  final directory = zip.directoryOffset;
  if (directory < 32) throw unsigned();
  final footer = Reader(readAt(file, directory - 24, 24));
  final size = footer.u64();
  if (String.fromCharCodes(footer.take(16)) != 'APK Sig Block 42') {
    throw unsigned();
  }
  final start = directory - size - 8;
  if (size < 24 || start < 0) throw damaged;
  if (size > 16 * _megabyte) throw damaged;
  final block = Reader(readAt(file, start, size + 8));
  if (block.u64() != size) throw damaged;
  if (zip.entries.values.any((e) => e.offset >= start)) throw damaged;

  final pairs = Reader(block.take(size - 24));
  final schemes = <int, Uint8List>{};
  while (!pairs.isAtEnd) {
    final length = pairs.u64();
    final pair = Reader(pairs.take(length));
    final id = pair.u32();
    if (id != _v2 && id != _v3 && id != _v31) continue;
    if (schemes.containsKey(id)) throw damaged;
    schemes[id] = pair.take(pair.remaining);
  }
  if (!schemes.containsKey(_v2) && !schemes.containsKey(_v3)) throw unsigned();

  final digests = _Digests(file, start, zip);
  final certificates = <String>{};
  for (final MapEntry(key: id, value: scheme) in schemes.entries) {
    final signers = Reader(scheme).prefixedList();
    if (signers.isEmpty) throw damaged;
    for (final signer in signers) {
      final checked = _verifySigner(signer, id, digests);
      certificates.add('${crypto.sha256.convert(checked.certificate)}');
      final needed = checked.attributes[_strippingProtection];
      if (id == _v2 && needed != null) {
        if (Reader(needed).u32() == 3 && !schemes.containsKey(_v3)) {
          throw const ApkException('A newer signature was removed.');
        }
      }
    }
  }
  return certificates.toList()..sort();
}

({Uint8List certificate, Map<int, Uint8List> attributes}) _verifySigner(
  Uint8List signer,
  int scheme,
  _Digests digests,
) {
  final reader = Reader(signer);
  final signedData = reader.prefixed();
  // v3 repeats here which Android versions the signer is for.
  final range = scheme == _v2 ? null : (reader.u32(), reader.u32());
  final signatures = [for (final item in reader.prefixedList()) _pair(item)];
  final publicKey = reader.prefixed();

  // The strongest one this server knows. Android's order is the same.
  const preference = [0x0104, 0x0102, 0x0202, 0x0103, 0x0101, 0x0201];
  final algorithm = preference.firstWhere(
    (a) => signatures.any((s) => s.$1 == a),
    orElse: () => throw const ApkException(
      'The file is signed with a kind of key this server cannot check.',
    ),
  );
  final signature = signatures.firstWhere((s) => s.$1 == algorithm).$2;
  if (!verifySignature(algorithm, publicKey, signedData, signature)) {
    throw const ApkException('The signature is not valid.');
  }

  final data = Reader(signedData);
  final expected = [for (final item in data.prefixedList()) _pair(item)];
  final certificates = data.prefixedList();
  if (range != null && (data.u32(), data.u32()) != range) throw damaged;
  final attributes = <int, Uint8List>{};
  for (final item in data.prefixedList()) {
    final attribute = Reader(item);
    attributes[attribute.u32()] = attribute.take(attribute.remaining);
  }

  final algorithms = signatures.map((s) => s.$1).join(',');
  if (algorithms != expected.map((d) => d.$1).join(',')) throw damaged;
  if (certificates.isEmpty) throw damaged;
  if (!_equal(publicKeyOf(certificates.first), publicKey)) throw damaged;

  final digest = expected.firstWhere((d) => d.$1 == algorithm).$2;
  final long =
      algorithm == 0x0102 || algorithm == 0x0104 || algorithm == 0x0202;
  if (!_equal(digest, digests.of(long ? crypto.sha512 : crypto.sha256))) {
    throw _changed;
  }
  return (certificate: certificates.first, attributes: attributes);
}

/// An algorithm number and the bytes that go with it.
(int, Uint8List) _pair(Uint8List item) {
  final reader = Reader(item);
  return (reader.u32(), reader.prefixed());
}

bool _equal(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The digest of everything in the file except the signing block.
class _Digests {
  _Digests(this._file, this._blockStart, this._zip);

  final RandomAccessFile _file;
  final int _blockStart;
  final Zip _zip;
  final _known = <crypto.Hash, List<int>>{};

  List<int> of(crypto.Hash hash) => _known[hash] ??= _compute(hash);

  List<int> _compute(crypto.Hash hash) {
    final chunks = <int>[];
    var count = 0;
    void add(Uint8List chunk) {
      chunks.addAll(
        hash.convert([0xa5, ..._length(chunk.length), ...chunk]).bytes,
      );
      count++;
    }

    void section(int from, int length) {
      for (var at = 0; at < length; at += _megabyte) {
        final rest = length - at;
        add(readAt(_file, from + at, rest < _megabyte ? rest : _megabyte));
      }
    }

    section(0, _blockStart);
    section(_zip.directoryOffset, _zip.endOffset - _zip.directoryOffset);
    // The end record is signed as if the signing block were not there.
    final end = Uint8List.fromList(_zip.end);
    ByteData.sublistView(end).setUint32(16, _blockStart, Endian.little);
    add(end);
    return hash.convert([0x5a, ..._length(count), ...chunks]).bytes;
  }

  Uint8List _length(int value) =>
      Uint8List(4)..buffer.asByteData().setUint32(0, value, Endian.little);
}
