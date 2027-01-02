import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';

/// Encrypts provider tokens with AES-256-GCM. The key is a server setting kept
/// outside the data folder, so a copied backup does not reveal them (spec 006).
class SecretBox {
  SecretBox(String secret, this._random)
    : _key = Uint8List.fromList(sha256.convert(utf8.encode(secret)).bytes);

  static const minimumLength = 32;

  final Uint8List _key;
  final Random _random;

  GCMBlockCipher _cipher(bool encrypt, Uint8List nonce) =>
      GCMBlockCipher(AESEngine())..init(
        encrypt,
        AEADParameters(KeyParameter(_key), 128, nonce, Uint8List(0)),
      );

  String seal(String text) {
    final nonce = Uint8List.fromList([
      for (var i = 0; i < 12; i++) _random.nextInt(256),
    ]);
    final sealed = _cipher(true, nonce).process(utf8.encode(text));
    return base64.encode([...nonce, ...sealed]);
  }

  /// The text, or null if it was sealed with another key.
  String? open(String sealed) {
    final bytes = base64.decode(sealed);
    try {
      return utf8.decode(
        _cipher(false, bytes.sublist(0, 12)).process(bytes.sublist(12)),
      );
    } on InvalidCipherTextException {
      return null;
    }
  }
}
