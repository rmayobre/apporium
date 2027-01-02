import 'package:apporium_shared/apporium_shared.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../accounts.dart';
import '../catalog/catalog.dart';
import '../catalog/community.dart';
import '../database.dart';
import '../http.dart';
import 'common.dart';

Map<String, Object?> _account(Account account) => {
  'id': account.id,
  'username': account.username,
  'role': account.role,
  'createdAt': time(account.createdAt),
};

/// Accounts, sessions, saved settings and the server's settings.
void accountRoutes(
  Router router,
  Auth auth,
  Catalog catalog,
  Community community, {
  required bool trustProxy,
}) {
  final accounts = auth.accounts;

  String client(Request request) => request.headers['user-agent'] ?? '';

  Response signedInReply(SignedIn result) => json({
    'token': result.token,
    'account': _account(result.account),
  }, status: 201);

  Future<String> signUps() async =>
      await accounts.signUpsAreOpen() ? 'open' : 'inviteOnly';

  Future<Response> settings() async => json({
    'signUps': await signUps(),
    'sources': (await catalog.sources()).name,
    'checkMinutes': (await catalog.checkInterval()).inMinutes,
  });

  router
    ..get('$apiPrefix/server', (Request request) async {
      return json({
        'version': apporiumVersion,
        'apiVersions': ['v1'],
        'signUps': await signUps(),
      });
    })
    ..post('$apiPrefix/accounts', (Request request) async {
      final body = await readJson(request);
      return signedInReply(
        await accounts.signUp(
          field(body, 'username'),
          field(body, 'password'),
          invite: optionalField(body, 'invite'),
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
      final signed = await auth.signedIn(request);
      return json([
        for (final s in await accounts.sessions(signed.account.id))
          {
            'id': s.id,
            'client': s.client,
            'createdAt': time(s.createdAt),
            'lastUsedAt': time(s.lastUsedAt),
            'current': s.id == signed.session.id,
          },
      ]);
    })
    ..delete('$apiPrefix/sessions/<id>', (Request request, String id) async {
      final signed = await auth.signedIn(request);
      await accounts.endSession(signed.account.id, id);
      return noContent();
    })
    ..get('$apiPrefix/account', (Request request) async {
      return json(_account((await auth.signedIn(request)).account));
    })
    ..delete('$apiPrefix/account', (Request request) async {
      final signed = await auth.signedIn(request);
      final body = await readJson(request);
      await accounts.delete(signed.account, field(body, 'password'));
      return noContent();
    })
    ..put('$apiPrefix/account/password', (Request request) async {
      final signed = await auth.signedIn(request);
      final body = await readJson(request);
      await accounts.changePassword(
        signed.account,
        field(body, 'current'),
        field(body, 'new'),
        keepSession: signed.session.id,
      );
      return noContent();
    })
    ..get('$apiPrefix/account/preferences', (Request request) async {
      final signed = await auth.signedIn(request);
      final profile = await community.profile(signed.account.id);
      return json({
        'preferences': profile.preferences,
        'saveApps': profile.saveApps,
      });
    })
    ..put('$apiPrefix/account/preferences', (Request request) async {
      final signed = await auth.signedIn(request);
      final body = await readJson(request);
      final preferences = body['preferences'];
      final saveApps = body['saveApps'];
      if (preferences is! Map<String, Object?> || saveApps is! bool) {
        throw badRequest;
      }
      await community.savePreferences(
        signed.account.id,
        preferences,
        saveApps: saveApps,
      );
      return noContent();
    })
    ..get('$apiPrefix/account/apps', (Request request) async {
      final signed = await auth.signedIn(request);
      final profile = await community.profile(signed.account.id);
      return json({'apps': profile.apps});
    })
    ..put('$apiPrefix/account/apps', (Request request) async {
      final signed = await auth.signedIn(request);
      final body = await readJson(request, limit: 512 * 1024);
      await community.saveApps(signed.account.id, strings(body, 'apps'));
      return noContent();
    })
    ..get('$apiPrefix/admin/accounts', (Request request) async {
      await auth.admin(request);
      return json([for (final a in await accounts.all()) _account(a)]);
    })
    ..put('$apiPrefix/admin/accounts/<id>/role', (
      Request request,
      String id,
    ) async {
      await auth.admin(request);
      final name = field(await readJson(request), 'role');
      final role =
          Role.values.asNameMap()[name] ??
          (throw const Refused(400, 'role-invalid', 'No such role.'));
      await accounts.setRole(id, role);
      return noContent();
    })
    ..put('$apiPrefix/admin/accounts/<id>/password', (
      Request request,
      String id,
    ) async {
      await auth.admin(request);
      final body = await readJson(request);
      await accounts.resetPassword(id, field(body, 'password'));
      return noContent();
    })
    ..get('$apiPrefix/admin/settings', (Request request) async {
      await auth.admin(request);
      return settings();
    })
    ..put('$apiPrefix/admin/settings', (Request request) async {
      await auth.admin(request);
      final body = await readJson(request);
      // Everything is checked before anything is changed.
      final open = switch (body['signUps']) {
        null => null,
        'open' => true,
        'inviteOnly' => false,
        _ => throw badRequest,
      };
      final sources = body['sources'] == null
          ? null
          : Sources.values.asNameMap()[body['sources']] ?? (throw badRequest);
      final minutes = switch (body['checkMinutes']) {
        null => null,
        final int value => value,
        _ => throw badRequest,
      };
      if (minutes != null) {
        await catalog.setCheckInterval(Duration(minutes: minutes));
      }
      if (open != null) await accounts.setSignUpsOpen(open);
      if (sources != null) await catalog.setSources(sources);
      return settings();
    })
    ..post('$apiPrefix/admin/invites', (Request request) async {
      await auth.admin(request);
      final invite = await accounts.createInvite();
      return json({
        'code': invite.code,
        'expiresAt': invite.expiresAt.toIso8601String(),
      }, status: 201);
    });
}
