import 'package:apporium_shared/apporium_shared.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'accounts.dart';
import 'database.dart';
import 'http.dart';

typedef _Signed = ({Account account, Session session});

String _time(int milliseconds) => DateTime.fromMillisecondsSinceEpoch(
  milliseconds,
  isUtc: true,
).toIso8601String();

Map<String, Object?> _account(Account account) => {
  'id': account.id,
  'username': account.username,
  'role': account.role,
  'createdAt': _time(account.createdAt),
};

Response _noContent() => Response(204);

/// The routes under `/api/v1`.
Handler apiHandler(AccountService accounts, {required bool trustProxy}) {
  Future<_Signed> signedIn(Request request) async {
    final header = request.headers['authorization'] ?? '';
    final signed = header.startsWith('Bearer ')
        ? await accounts.authenticate(header.substring(7))
        : null;
    return signed ??
        (throw const Refused(401, 'not-signed-in', 'Sign in first.'));
  }

  Future<void> asAdmin(Request request) async {
    if ((await signedIn(request)).account.role != Role.admin.name) {
      throw const Refused(403, 'not-allowed', 'Only the admin can do that.');
    }
  }

  String client(Request request) => request.headers['user-agent'] ?? '';

  Response signedInReply(SignedIn result) => json({
    'token': result.token,
    'account': _account(result.account),
  }, status: 201);

  Future<Response> settings() async => json({
    'signUps': await accounts.signUpsAreOpen() ? 'open' : 'inviteOnly',
  });

  final router =
      Router(
          notFoundHandler: (_) =>
              throw const Refused(404, 'not-found', 'No such address.'),
        )
        ..get('$apiPrefix/server', (Request request) async {
          return json({
            'version': apporiumVersion,
            'signUps': await accounts.signUpsAreOpen() ? 'open' : 'inviteOnly',
          });
        })
        ..post('$apiPrefix/accounts', (Request request) async {
          final body = await readJson(request);
          return signedInReply(
            await accounts.signUp(
              field(body, 'username'),
              field(body, 'password'),
              invite: body['invite'] == null ? null : field(body, 'invite'),
              client: client(request),
            ),
          );
        })
        ..post('$apiPrefix/sessions', (Request request) async {
          final body = await readJson(request);
          return signedInReply(
            await accounts.signIn(
              field(body, 'username'),
              field(body, 'password'),
              from: addressOf(request, trustProxy: trustProxy),
              client: client(request),
            ),
          );
        })
        ..get('$apiPrefix/sessions', (Request request) async {
          final signed = await signedIn(request);
          return json([
            for (final s in await accounts.sessions(signed.account.id))
              {
                'id': s.id,
                'client': s.client,
                'createdAt': _time(s.createdAt),
                'lastUsedAt': _time(s.lastUsedAt),
                'current': s.id == signed.session.id,
              },
          ]);
        })
        ..delete('$apiPrefix/sessions/<id>', (
          Request request,
          String id,
        ) async {
          final signed = await signedIn(request);
          await accounts.endSession(signed.account.id, id);
          return _noContent();
        })
        ..get('$apiPrefix/account', (Request request) async {
          return json(_account((await signedIn(request)).account));
        })
        ..delete('$apiPrefix/account', (Request request) async {
          final signed = await signedIn(request);
          final body = await readJson(request);
          await accounts.delete(signed.account, field(body, 'password'));
          return _noContent();
        })
        ..put('$apiPrefix/account/password', (Request request) async {
          final signed = await signedIn(request);
          final body = await readJson(request);
          await accounts.changePassword(
            signed.account,
            field(body, 'current'),
            field(body, 'new'),
            keepSession: signed.session.id,
          );
          return _noContent();
        })
        ..get('$apiPrefix/admin/accounts', (Request request) async {
          await asAdmin(request);
          return json([for (final a in await accounts.all()) _account(a)]);
        })
        ..put('$apiPrefix/admin/accounts/<id>/role', (
          Request request,
          String id,
        ) async {
          await asAdmin(request);
          final name = field(await readJson(request), 'role');
          final role =
              Role.values.asNameMap()[name] ??
              (throw const Refused(400, 'role-invalid', 'No such role.'));
          await accounts.setRole(id, role);
          return _noContent();
        })
        ..put('$apiPrefix/admin/accounts/<id>/password', (
          Request request,
          String id,
        ) async {
          await asAdmin(request);
          final body = await readJson(request);
          await accounts.resetPassword(id, field(body, 'password'));
          return _noContent();
        })
        ..get('$apiPrefix/admin/settings', (Request request) async {
          await asAdmin(request);
          return settings();
        })
        ..put('$apiPrefix/admin/settings', (Request request) async {
          await asAdmin(request);
          final open = switch (field(await readJson(request), 'signUps')) {
            'open' => true,
            'inviteOnly' => false,
            _ => throw const Refused(
              400,
              'bad-request',
              'Sign-ups are open or inviteOnly.',
            ),
          };
          await accounts.setSignUpsOpen(open);
          return settings();
        })
        ..post('$apiPrefix/admin/invites', (Request request) async {
          await asAdmin(request);
          final invite = await accounts.createInvite();
          return json({
            'code': invite.code,
            'expiresAt': invite.expiresAt.toIso8601String(),
          }, status: 201);
        });

  return router.call;
}
