import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  late Harness harness;
  late String admin;

  setUp(() async {
    harness = await Harness.start();
    admin = await harness.createAdmin();
  });

  Future<Reply> signUp(String username, {String? invite, String? password}) =>
      harness.call(
        'POST',
        '/api/v1/accounts',
        body: {
          'username': username,
          'password': password ?? 'long-password',
          'invite': ?invite,
        },
      );

  Future<String> invite() async =>
      (await harness.call(
            'POST',
            '/api/v1/admin/invites',
            token: admin,
          )).json['code']!
          as String;

  group('sign-up', () {
    test('starts as invite-only', () async {
      final server = await harness.call('GET', '/api/v1/server');
      expect(server.json['signUps'], 'inviteOnly');
      expect((await signUp('sam')).error, 'invite-required');
    });

    test('an invite works once', () async {
      final code = await invite();
      final first = await signUp('sam', invite: code);
      expect(first.status, 201);
      expect(
        (first.json['account']! as Map<String, Object?>)['role'],
        'member',
      );
      expect((await signUp('kim', invite: code)).error, 'invite-invalid');
    });

    test('an invite expires after 7 days', () async {
      final code = await invite();
      harness.clock.advance(const Duration(days: 7, seconds: 1));
      expect((await signUp('sam', invite: code)).error, 'invite-invalid');
    });

    test('an invite survives a refused username', () async {
      final code = await invite();
      expect((await signUp('owner', invite: code)).error, 'username-taken');
      expect((await signUp('sam', invite: code)).status, 201);
    });

    test('needs no invite once the admin opens it', () async {
      await harness.call(
        'PUT',
        '/api/v1/admin/settings',
        token: admin,
        body: {'signUps': 'open'},
      );
      expect((await signUp('sam')).status, 201);
    });

    test('checks the username and password', () async {
      final code = await invite();
      expect((await signUp('a', invite: code)).error, 'username-invalid');
      expect((await signUp('a b', invite: code)).error, 'username-invalid');
      expect(
        (await signUp('sam', invite: code, password: 'short')).error,
        'password-too-short',
      );
    });

    test('treats usernames without regard to case', () async {
      await harness.createMember(admin, 'sam');
      expect(
        (await signUp('SAM', invite: await invite())).error,
        'username-taken',
      );
      await harness.signIn('Sam', 'sam-password');
    });
  });

  group('sign-in', () {
    test('does not say whether the username exists', () async {
      for (final username in ['owner', 'nobody']) {
        final reply = await harness.call(
          'POST',
          '/api/v1/sessions',
          body: {'username': username, 'password': 'wrong-password'},
        );
        expect(reply.status, 401);
        expect(reply.error, 'sign-in-failed');
      }
    });

    test('is limited after 5 failures, for 15 minutes', () async {
      Future<Reply> attempt(String password) => harness.call(
        'POST',
        '/api/v1/sessions',
        body: {'username': 'owner', 'password': password},
      );
      for (var i = 0; i < 5; i++) {
        await attempt('wrong-password');
      }
      expect((await attempt('owner-password')).error, 'too-many-attempts');
      harness.clock.advance(const Duration(minutes: 16));
      expect((await attempt('owner-password')).status, 201);
    });

    test('ignores a forwarded address unless told to trust it', () async {
      for (var i = 0; i < 6; i++) {
        final reply = await harness.call(
          'POST',
          '/api/v1/sessions',
          body: {'username': 'owner', 'password': 'wrong-password'},
          headers: {'x-forwarded-for': '203.0.113.$i'},
        );
        expect(reply.status, i < 5 ? 401 : 429);
      }
    });
  });

  group('sessions', () {
    test('a request without a token is refused', () async {
      final reply = await harness.call('GET', '/api/v1/account');
      expect(reply.status, 401);
      expect(reply.error, 'not-signed-in');
    });

    test('people can see and end their own sessions', () async {
      final other = await harness.signIn('owner', 'owner-password');
      final sessions = await harness.call(
        'GET',
        '/api/v1/sessions',
        token: admin,
      );
      expect(sessions.list, hasLength(2));
      final id = sessions.list.singleWhere((s) => s['current'] == false)['id'];
      final ended = await harness.call(
        'DELETE',
        '/api/v1/sessions/$id',
        token: admin,
      );
      expect(ended.status, 204);
      expect(
        (await harness.call('GET', '/api/v1/account', token: other)).status,
        401,
      );
    });

    test('nobody can end another person\'s session', () async {
      final sam = await harness.createMember(admin, 'sam');
      final mine = await harness.call('GET', '/api/v1/sessions', token: admin);
      final reply = await harness.call(
        'DELETE',
        '/api/v1/sessions/${mine.list.first['id']}',
        token: sam,
      );
      expect(reply.status, 404);
    });

    test('changing the password ends the other sessions', () async {
      final other = await harness.signIn('owner', 'owner-password');
      final changed = await harness.call(
        'PUT',
        '/api/v1/account/password',
        token: admin,
        body: {'current': 'owner-password', 'new': 'a-new-password'},
      );
      expect(changed.status, 204);
      expect(
        (await harness.call('GET', '/api/v1/account', token: other)).status,
        401,
      );
      await harness.signIn('owner', 'a-new-password');
    });
  });

  group('deleting an account', () {
    test('removes it and its sessions', () async {
      final sam = await harness.createMember(admin, 'sam');
      final reply = await harness.call(
        'DELETE',
        '/api/v1/account',
        token: sam,
        body: {'password': 'sam-password'},
      );
      expect(reply.status, 204);
      expect(
        (await harness.call('GET', '/api/v1/account', token: sam)).status,
        401,
      );
    });

    test('is refused for the admin', () async {
      final reply = await harness.call(
        'DELETE',
        '/api/v1/account',
        token: admin,
        body: {'password': 'owner-password'},
      );
      expect(reply.error, 'admin-cannot-be-deleted');
    });
  });

  group('roles', () {
    Future<String> idOf(String token) async =>
        (await harness.call('GET', '/api/v1/account', token: token)).json['id']!
            as String;

    Future<Reply> setRole(String token, String id, String role) => harness.call(
      'PUT',
      '/api/v1/admin/accounts/$id/role',
      token: token,
      body: {'role': role},
    );

    test('the admin chooses the curators', () async {
      final sam = await harness.createMember(admin, 'sam');
      expect((await setRole(admin, await idOf(sam), 'curator')).status, 204);
      final me = await harness.call('GET', '/api/v1/account', token: sam);
      expect(me.json['role'], 'curator');
    });

    test('there is one admin', () async {
      final sam = await harness.createMember(admin, 'sam');
      expect(
        (await setRole(admin, await idOf(sam), 'admin')).error,
        'role-invalid',
      );
      expect(
        (await setRole(admin, await idOf(admin), 'member')).error,
        'role-invalid',
      );
    });

    test('curators and members cannot touch accounts or settings', () async {
      final sam = await harness.createMember(admin, 'sam');
      await setRole(admin, await idOf(sam), 'curator');
      final kim = await harness.createMember(admin, 'kim');
      for (final token in [sam, kim]) {
        for (final (method, path) in [
          ('GET', '/api/v1/admin/accounts'),
          ('GET', '/api/v1/admin/settings'),
          ('POST', '/api/v1/admin/invites'),
        ]) {
          final reply = await harness.call(method, path, token: token);
          expect(reply.status, 403, reason: '$method $path');
        }
      }
    });

    test(
      'the owner can reset a password, which signs the person out',
      () async {
        final sam = await harness.createMember(admin, 'sam');
        final reply = await harness.call(
          'PUT',
          '/api/v1/admin/accounts/${await idOf(sam)}/password',
          token: admin,
          body: {'password': 'temporary-password'},
        );
        expect(reply.status, 204);
        expect(
          (await harness.call('GET', '/api/v1/account', token: sam)).status,
          401,
        );
        await harness.signIn('sam', 'temporary-password');
      },
    );

    test('accounts list no password hashes', () async {
      final reply = await harness.call(
        'GET',
        '/api/v1/admin/accounts',
        token: admin,
      );
      expect(reply.list.single.keys, ['id', 'username', 'role', 'createdAt']);
    });
  });

  test('a body that is not JSON is a plain error', () async {
    final reply = await harness.call('POST', '/api/v1/sessions');
    expect(reply.status, 400);
    expect(reply.error, 'bad-request');
  });

  test('an unknown path is a plain error', () async {
    final reply = await harness.call('GET', '/api/v1/nothing');
    expect(reply.status, 404);
    expect(reply.error, 'not-found');
  });
}
