import 'dart:convert';
import 'dart:math';

import 'package:shelf/shelf.dart';

import 'accounts.dart';
import 'http.dart';
import 'limiter.dart';

/// Letters and digits that are hard to mistake for each other.
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// The page that creates the admin account on a new server (spec 010).
///
/// The code lives only in memory, so each start of a server without an admin
/// logs a new one.
class Setup {
  Setup(this._accounts, DateTime Function() clock, Random random)
    : _limiter = Limiter(clock),
      code = List.generate(
        10,
        (_) => _alphabet[random.nextInt(_alphabet.length)],
      ).join();

  final AccountService _accounts;
  final Limiter _limiter;
  final String code;

  Future<Response> handle(Request request) async {
    if (await _accounts.hasAdmin()) {
      throw const Refused(404, 'not-found', 'This server is set up.');
    }
    if (request.method == 'GET') return _page(200, _form());
    if (request.method != 'POST') return Response(405);

    // One limit for everyone, since only the owner has a reason to be here.
    if (_limiter.isBlocked('code')) {
      return _page(429, _form('Too many wrong codes. Try again later.'));
    }
    final Map<String, String> fields;
    try {
      fields = Uri.splitQueryString(await readText(request));
    } on FormatException {
      return _page(400, _form('The form was not valid.'));
    }
    if (fields['code']?.trim().toUpperCase() != code) {
      _limiter.fail('code');
      return _page(403, _form('That is not the code in the server log.'));
    }
    try {
      await _accounts.createAdmin(
        fields['username'] ?? '',
        fields['password'] ?? '',
      );
    } on Refused catch (refused) {
      return _page(refused.status, _form(refused.message));
    }
    return _page(200, '<p>The admin account is ready.</p>');
  }

  String _form([String? problem]) =>
      '''
${problem == null ? '' : '<p role="alert">${const HtmlEscape().convert(problem)}</p>'}
<form method="post" action="setup">
<label>Setup code from the server log
<input name="code" required autocomplete="off"></label>
<label>Admin username
<input name="username" required autocomplete="username"></label>
<label>Password, at least 8 characters
<input name="password" type="password" required minlength="8" autocomplete="new-password"></label>
<button>Create the admin account</button>
</form>''';

  Response _page(int status, String body) => Response(
    status,
    body:
        '''
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Set up Apporium</title>
<style>
body { font: 16px/1.5 system-ui, sans-serif; max-width: 24rem; margin: 3rem auto; padding: 0 1rem; }
label, input, button { display: block; width: 100%; box-sizing: border-box; font: inherit; }
label { margin-bottom: 1rem; }
input, button { padding: 0.5rem; }
</style>
<h1>Set up Apporium</h1>
$body
</html>''',
    headers: {
      'content-type': 'text/html; charset=utf-8',
      'cache-control': 'no-store',
      'content-security-policy':
          "default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; "
          "frame-ancestors 'none'",
    },
  );
}
