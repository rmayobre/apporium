import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import 'binary.dart';

/// One value in DER, the encoding of certificates and keys.
typedef Der = ({int tag, Uint8List content, Uint8List encoded});

/// The values that follow each other in [bytes].
List<Der> derValues(Uint8List bytes) {
  final values = <Der>[];
  var at = 0;
  int byte(int index) => index < bytes.length ? bytes[index] : throw damaged;

  while (at < bytes.length) {
    final start = at;
    final tag = byte(at++);
    var length = byte(at++);
    if (length >= 0x80) {
      final count = length & 0x7f;
      if (count == 0 || count > 4) throw damaged;
      length = 0;
      for (var i = 0; i < count; i++) {
        length = length << 8 | byte(at++);
      }
    }
    if (length > bytes.length - at) throw damaged;
    values.add((
      tag: tag,
      content: Uint8List.sublistView(bytes, at, at + length),
      encoded: Uint8List.sublistView(bytes, start, at + length),
    ));
    at += length;
  }
  return values;
}

/// The values inside the one sequence that [bytes] holds.
List<Der> _sequence(Uint8List bytes) {
  final outer = derValues(bytes);
  if (outer.length != 1 || outer.single.tag != 0x30) throw damaged;
  return derValues(outer.single.content);
}

BigInt _integer(Der value) {
  if (value.tag != 0x02) throw damaged;
  var result = BigInt.zero;
  for (final byte in value.content) {
    result = result << 8 | BigInt.from(byte);
  }
  return result;
}

String _hex(List<int> bytes) =>
    [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

/// The public key a certificate was made for, as it is encoded there.
Uint8List publicKeyOf(Uint8List certificate) {
  final body = _sequence(certificate);
  if (body.isEmpty) throw damaged;
  final fields = derValues(body.first.content);
  // The version is optional, and moves everything after it.
  final index = fields.isNotEmpty && fields.first.tag == 0xa0 ? 6 : 5;
  if (index >= fields.length) throw damaged;
  return fields[index].encoded;
}

const _rsa = '2a864886f70d010101';
const _ec = '2a8648ce3d0201';
const _curves = {
  '2a8648ce3d030107': 'prime256v1',
  '2b81040022': 'secp384r1',
  '2b81040023': 'secp521r1',
};

const _unsupported = ApkException(
  'The file is signed with a kind of key this server cannot check.',
);

/// Whether [signature] of [data] was made by the owner of [publicKey].
/// [algorithm] is a number from the APK Signature Scheme.
bool verifySignature(
  int algorithm,
  Uint8List publicKey,
  Uint8List data,
  Uint8List signature,
) {
  final parts = _sequence(publicKey);
  if (parts.length != 2 || parts[1].tag != 0x03) throw damaged;
  final identifier = derValues(parts[0].content);
  if (identifier.isEmpty) throw damaged;
  final kind = _hex(identifier.first.content);
  if (parts[1].content.isEmpty) throw damaged;
  // The first byte of a bit string counts its unused bits.
  final key = Uint8List.sublistView(parts[1].content, 1);
  final long =
      algorithm == 0x0102 || algorithm == 0x0104 || algorithm == 0x0202;
  Digest digest() => long ? SHA512Digest() : SHA256Digest();

  try {
    if (kind == _rsa && algorithm >= 0x0101 && algorithm <= 0x0104) {
      final numbers = _sequence(key);
      if (numbers.length != 2) throw damaged;
      final public = RSAPublicKey(_integer(numbers[0]), _integer(numbers[1]));
      if (algorithm <= 0x0102) {
        final signer = PSSSigner(RSAEngine(), digest(), digest())
          ..init(
            false,
            ParametersWithSaltConfiguration(
              PublicKeyParameter<RSAPublicKey>(public),
              SecureRandom('Fortuna')..seed(KeyParameter(_seed())),
              long ? 64 : 32,
            ),
          );
        return signer.verifySignature(data, PSSSignature(signature));
      }
      final signer = RSASigner(
        digest(),
        long ? '0609608648016503040203' : '0609608648016503040201',
      )..init(false, PublicKeyParameter<RSAPublicKey>(public));
      return signer.verifySignature(data, RSASignature(signature));
    }
    if (kind == _ec && (algorithm == 0x0201 || algorithm == 0x0202)) {
      if (identifier.length != 2) throw damaged;
      final name = _curves[_hex(identifier[1].content)] ?? (throw _unsupported);
      final domain = ECDomainParameters(name);
      final numbers = _sequence(signature);
      if (numbers.length != 2) return false;
      final signer = ECDSASigner(digest())
        ..init(
          false,
          PublicKeyParameter<ECPublicKey>(
            ECPublicKey(domain.curve.decodePoint(key), domain),
          ),
        );
      return signer.verifySignature(
        data,
        ECSignature(_integer(numbers[0]), _integer(numbers[1])),
      );
    }
  } on ApkException {
    rethrow;
  } catch (_) {
    // The library reports a wrong signature or key in many ways.
    return false;
  }
  throw _unsupported;
}

/// Verifying needs no randomness, but the library asks for a source of it.
Uint8List _seed() {
  final random = Random.secure();
  return Uint8List.fromList([for (var i = 0; i < 32; i++) random.nextInt(256)]);
}
