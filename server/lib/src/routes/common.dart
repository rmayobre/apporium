import 'package:shelf/shelf.dart';

import '../accounts.dart';
import '../database.dart';
import '../http.dart';

typedef Signed = ({Account account, Session session});

const notSignedIn = Refused(401, 'not-signed-in', 'Sign in first.');
const _notAllowed = Refused(403, 'not-allowed', 'You may not do that.');

String time(int milliseconds) => DateTime.fromMillisecondsSinceEpoch(
  milliseconds,
  isUtc: true,
).toIso8601String();

Response noContent() => Response(204);

/// Who is asking, and whether they may.
class Auth {
  const Auth(this.accounts);

  final AccountService accounts;

  Future<Signed?> optional(Request request) async {
    final header = request.headers['authorization'];
    if (header == null) return null;
    final signed = header.startsWith('Bearer ')
        ? await accounts.authenticate(header.substring(7))
        : null;
    // A session that ended is said, not treated as no session.
    return signed ?? (throw notSignedIn);
  }

  Future<Signed> signedIn(Request request) async =>
      await optional(request) ?? (throw notSignedIn);

  Future<Signed> curator(Request request) async {
    final signed = await signedIn(request);
    if (signed.account.role == Role.member.name) throw _notAllowed;
    return signed;
  }

  Future<Signed> admin(Request request) async {
    final signed = await signedIn(request);
    if (signed.account.role != Role.admin.name) throw _notAllowed;
    return signed;
  }
}

/// The text list in [body] under [name].
List<String> strings(Map<String, Object?> body, String name) =>
    switch (body[name]) {
      final List<Object?> list when list.every((v) => v is String) =>
        list.cast<String>(),
      _ => throw badRequest,
    };

/// The text in [body] under [name], or null if it is not there.
String? optionalField(Map<String, Object?> body, String name) =>
    body[name] == null ? null : field(body, name);
