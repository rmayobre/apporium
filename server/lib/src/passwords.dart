import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:hashlib/hashlib.dart';

/// Argon2id password hashes (spec 006).
final class PasswordHashing {
  /// OWASP's recommendation of 19 MiB and 2 passes.
  const PasswordHashing() : _security = Argon2Security.owasp2;

  /// Cheap enough for tests. Never use it for real passwords.
  const PasswordHashing.forTests() : _security = Argon2Security.test;

  final Argon2Security _security;

  Future<String> hash(String password, Random random) {
    final salt = [for (var i = 0; i < 16; i++) random.nextInt(256)];
    final security = _security;
    // Hashing is slow on purpose, so it runs off the server's main isolate.
    return Isolate.run(
      () => argon2id(
        utf8.encode(password),
        salt,
        hashLength: 32,
        security: security,
      ).encoded(),
    );
  }

  Future<bool> verify(String hash, String password) =>
      Isolate.run(() => argon2Verify(hash, utf8.encode(password)));
}
