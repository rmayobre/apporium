import 'dart:convert';
import 'dart:math';

import 'package:apporium_shared/apporium_shared.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import 'database.dart';
import 'limiter.dart';
import 'passwords.dart';

/// A request that the server refuses, with the answer to give.
final class Refused implements Exception {
  const Refused(this.status, this.code, this.message);

  final int status;
  final String code;
  final String message;

  ApiError get error => ApiError(code: code, message: message);
}

/// The roles of spec 004. There is one admin, who is the server's owner.
enum Role { admin, curator, member }

const _password = 'password';
const _minimumPasswordLength = 8;
const _maximumPasswordLength = 256;
final _username = RegExp(r'^[a-z0-9][a-z0-9._-]{2,31}$');
const inviteLifetime = Duration(days: 7);

const _signInFailed = Refused(
  401,
  'sign-in-failed',
  'The username or password is wrong.',
);
const _tooMany = Refused(
  429,
  'too-many-attempts',
  'Too many attempts. Try again in 15 minutes.',
);

typedef SignedIn = ({String token, Account account});

/// Accounts, sign-in, sessions, invites and sign-up settings.
class AccountService {
  AccountService(
    this._db, {
    required DateTime Function() clock,
    required this._random,
    required this._hashing,
  }) : _clock = clock,
       _limiter = Limiter(clock);

  final Database _db;
  final DateTime Function() _clock;
  final Random _random;
  final PasswordHashing _hashing;
  final Limiter _limiter;

  /// Compared against when a username is unknown, so that the answer takes as
  /// long as for a known one.
  late final Future<String> _noSuchHash = _hashing.hash(_secret(), _random);

  int get _now => _clock().millisecondsSinceEpoch;

  /// 192 random bits that are safe to put in a header or an address.
  String _secret([int bytes = 24]) => base64Url
      .encode([for (var i = 0; i < bytes; i++) _random.nextInt(256)])
      .replaceAll('=', '');

  String _hashToken(String token) => '${sha256.convert(utf8.encode(token))}';

  Future<bool> hasAdmin() async =>
      await (_db.select(
        _db.accounts,
      )..where((a) => a.role.equals(Role.admin.name))).getSingleOrNull() !=
      null;

  Future<bool> signUpsAreOpen() async =>
      (await (_db.select(
        _db.settings,
      )..where((s) => s.name.equals('signUps'))).getSingleOrNull())?.value ==
      'open';

  Future<void> setSignUpsOpen(bool open) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          name: 'signUps',
          value: open ? 'open' : 'inviteOnly',
        ),
      );

  Future<({String code, DateTime expiresAt})> createInvite() async {
    final code = _secret(12);
    final expiresAt = _clock().add(inviteLifetime);
    await (_db.delete(
      _db.invites,
    )..where((i) => i.expiresAt.isSmallerThanValue(_now))).go();
    await _db
        .into(_db.invites)
        .insert(
          InvitesCompanion.insert(
            codeHash: _hashToken(code),
            expiresAt: expiresAt.millisecondsSinceEpoch,
          ),
        );
    return (code: code, expiresAt: expiresAt);
  }

  /// Creates the admin, unless there is one.
  Future<void> createAdmin(String username, String password) async {
    final name = _checkUsername(username);
    _checkPassword(password);
    final hash = await _hashing.hash(password, _random);
    await _db.transaction(() async {
      if (await hasAdmin()) {
        throw const Refused(404, 'not-found', 'This server is set up.');
      }
      await _insert(name, Role.admin, hash);
    });
  }

  Future<SignedIn> signUp(
    String username,
    String password, {
    String? invite,
    required String client,
  }) async {
    final name = _checkUsername(username);
    _checkPassword(password);
    final open = await signUpsAreOpen();
    if (!open && invite == null) {
      throw const Refused(
        403,
        'invite-required',
        'You need an invite to sign up on this server.',
      );
    }
    final hash = await _hashing.hash(password, _random);
    // One transaction, so that a refused username does not use up the invite.
    final account = await _db.transaction(() async {
      if (!open) {
        final used =
            await (_db.delete(_db.invites)..where(
                  (i) =>
                      i.codeHash.equals(_hashToken(invite!)) &
                      i.expiresAt.isBiggerOrEqualValue(_now),
                ))
                .go();
        if (used == 0) {
          throw const Refused(
            403,
            'invite-invalid',
            'This invite has been used or has expired.',
          );
        }
      }
      return _insert(name, Role.member, hash);
    });
    return _startSession(account, client);
  }

  /// Signs in. [from] is the address asking, used to limit attempts.
  Future<SignedIn> signIn(
    String username,
    String password, {
    required String from,
    required String client,
  }) async {
    final name = username.toLowerCase();
    // Per address too, so one address cannot try a password on every name.
    final keys = ['name $from $name', 'address $from'];
    if (_limiter.isBlocked(keys[0])) throw _tooMany;
    final account = await (_db.select(
      _db.accounts,
    )..where((a) => a.username.equals(name))).getSingleOrNull();
    final hash = account == null ? null : await _passwordHash(account.id);
    final right =
        password.length <= _maximumPasswordLength &&
        await _hashing.verify(hash ?? await _noSuchHash, password);
    if (account == null || hash == null || !right) {
      keys.forEach(_limiter.fail);
      throw _signInFailed;
    }
    _limiter.succeed(keys[0]);
    return _startSession(account, client);
  }

  /// The account and session that [token] belongs to.
  Future<({Account account, Session session})?> authenticate(
    String token,
  ) async {
    final row =
        await (_db.select(_db.sessions).join([
              innerJoin(
                _db.accounts,
                _db.accounts.id.equalsExp(_db.sessions.accountId),
              ),
            ])..where(_db.sessions.tokenHash.equals(_hashToken(token))))
            .getSingleOrNull();
    if (row == null) return null;
    final session = row.readTable(_db.sessions);
    await (_db.update(_db.sessions)..where((s) => s.id.equals(session.id)))
        .write(SessionsCompanion(lastUsedAt: Value(_now)));
    return (account: row.readTable(_db.accounts), session: session);
  }

  Future<List<Session>> sessions(String accountId) =>
      (_db.select(_db.sessions)
            ..where((s) => s.accountId.equals(accountId))
            ..orderBy([(s) => OrderingTerm.asc(s.createdAt)]))
          .get();

  Future<void> endSession(String accountId, String sessionId) async {
    final ended =
        await (_db.delete(_db.sessions)..where(
              (s) => s.id.equals(sessionId) & s.accountId.equals(accountId),
            ))
            .go();
    if (ended == 0) {
      throw const Refused(404, 'not-found', 'No such session.');
    }
  }

  Future<void> changePassword(
    Account account,
    String current,
    String next, {
    required String keepSession,
  }) async {
    await _confirm(account, current);
    await _setPassword(account.id, next, keepSession: keepSession);
  }

  /// The owner sets a new password for someone, which signs them out.
  Future<void> resetPassword(String accountId, String password) async {
    await _find(accountId);
    await _setPassword(accountId, password);
  }

  Future<void> delete(Account account, String password) async {
    if (account.role == Role.admin.name) {
      throw const Refused(
        403,
        'admin-cannot-be-deleted',
        'The admin account owns the server and cannot be deleted.',
      );
    }
    await _confirm(account, password);
    await (_db.delete(
      _db.accounts,
    )..where((a) => a.id.equals(account.id))).go();
  }

  Future<List<Account>> all() => (_db.select(
    _db.accounts,
  )..orderBy([(a) => OrderingTerm.asc(a.username)])).get();

  /// Makes someone a curator or a member.
  Future<void> setRole(String accountId, Role role) async {
    final account = await _find(accountId);
    if (role == Role.admin || account.role == Role.admin.name) {
      throw const Refused(
        403,
        'role-invalid',
        'There is one admin, and that cannot be changed.',
      );
    }
    await (_db.update(_db.accounts)..where((a) => a.id.equals(accountId)))
        .write(AccountsCompanion(role: Value(role.name)));
  }

  Future<Account> _find(String id) async =>
      await (_db.select(
        _db.accounts,
      )..where((a) => a.id.equals(id))).getSingleOrNull() ??
      (throw const Refused(404, 'not-found', 'No such account.'));

  Future<String?> _passwordHash(String accountId) async =>
      (await (_db.select(_db.signInMethods)..where(
                (m) => m.accountId.equals(accountId) & m.kind.equals(_password),
              ))
              .getSingleOrNull())
          ?.secret;

  /// Asks for the password again before something that cannot be taken back,
  /// with the same limit as signing in.
  Future<void> _confirm(Account account, String password) async {
    final key = 'confirm ${account.id}';
    if (_limiter.isBlocked(key)) throw _tooMany;
    final hash = await _passwordHash(account.id);
    if (hash == null || !await _hashing.verify(hash, password)) {
      _limiter.fail(key);
      throw const Refused(403, 'password-wrong', 'The password is wrong.');
    }
    _limiter.succeed(key);
  }

  Future<void> _setPassword(
    String accountId,
    String password, {
    String? keepSession,
  }) async {
    _checkPassword(password);
    final hash = await _hashing.hash(password, _random);
    await _db.transaction(() async {
      await _db
          .into(_db.signInMethods)
          .insertOnConflictUpdate(
            SignInMethodsCompanion.insert(
              accountId: accountId,
              kind: _password,
              secret: hash,
            ),
          );
      await (_db.delete(_db.sessions)..where(
            (s) =>
                s.accountId.equals(accountId) &
                s.id.equals(keepSession ?? '').not(),
          ))
          .go();
    });
  }

  /// Runs inside the caller's transaction.
  Future<Account> _insert(String username, Role role, String hash) async {
    final taken = await (_db.select(
      _db.accounts,
    )..where((a) => a.username.equals(username))).getSingleOrNull();
    if (taken != null) {
      throw const Refused(409, 'username-taken', 'That username is taken.');
    }
    final account = await _db
        .into(_db.accounts)
        .insertReturning(
          AccountsCompanion.insert(
            id: _secret(12),
            username: username,
            role: role.name,
            createdAt: _now,
          ),
        );
    await _db
        .into(_db.signInMethods)
        .insert(
          SignInMethodsCompanion.insert(
            accountId: account.id,
            kind: _password,
            secret: hash,
          ),
        );
    return account;
  }

  Future<SignedIn> _startSession(Account account, String client) async {
    final token = _secret();
    await _db
        .into(_db.sessions)
        .insert(
          SessionsCompanion.insert(
            id: _secret(12),
            accountId: account.id,
            tokenHash: _hashToken(token),
            client: client.length > 200 ? client.substring(0, 200) : client,
            createdAt: _now,
            lastUsedAt: _now,
          ),
        );
    return (token: token, account: account);
  }

  String _checkUsername(String username) {
    final name = username.toLowerCase();
    if (!_username.hasMatch(name)) {
      throw const Refused(
        400,
        'username-invalid',
        'A username has 3 to 32 letters, digits, dots, dashes or underscores, '
            'and starts with a letter or digit.',
      );
    }
    return name;
  }

  void _checkPassword(String password) {
    if (password.length < _minimumPasswordLength) {
      throw const Refused(
        400,
        'password-too-short',
        'A password has at least 8 characters.',
      );
    }
    if (password.length > _maximumPasswordLength) {
      throw const Refused(
        400,
        'password-too-long',
        'A password has at most 256 characters.',
      );
    }
  }
}
