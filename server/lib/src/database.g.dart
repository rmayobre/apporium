// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, username, role, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String username;
  final String role;
  final int createdAt;
  const Account({
    required this.id,
    required this.username,
    required this.role,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['username'] = Variable<String>(username);
    map['role'] = Variable<String>(role);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      username: Value(username),
      role: Value(role),
      createdAt: Value(createdAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      username: serializer.fromJson<String>(json['username']),
      role: serializer.fromJson<String>(json['role']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'username': serializer.toJson<String>(username),
      'role': serializer.toJson<String>(role),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  Account copyWith({
    String? id,
    String? username,
    String? role,
    int? createdAt,
  }) => Account(
    id: id ?? this.id,
    username: username ?? this.username,
    role: role ?? this.role,
    createdAt: createdAt ?? this.createdAt,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      role: data.role.present ? data.role.value : this.role,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, username, role, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.username == this.username &&
          other.role == this.role &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> username;
  final Value<String> role;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String username,
    required String role,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       username = Value(username),
       role = Value(role),
       createdAt = Value(createdAt);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? username,
    Expression<String>? role,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (role != null) 'role': role,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? username,
    Value<String>? role,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignInMethodsTable extends SignInMethods
    with TableInfo<$SignInMethodsTable, SignInMethod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignInMethodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secretMeta = const VerificationMeta('secret');
  @override
  late final GeneratedColumn<String> secret = GeneratedColumn<String>(
    'secret',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [accountId, kind, secret];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sign_in_methods';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignInMethod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('secret')) {
      context.handle(
        _secretMeta,
        secret.isAcceptableOrUnknown(data['secret']!, _secretMeta),
      );
    } else if (isInserting) {
      context.missing(_secretMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, kind};
  @override
  SignInMethod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignInMethod(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      secret: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secret'],
      )!,
    );
  }

  @override
  $SignInMethodsTable createAlias(String alias) {
    return $SignInMethodsTable(attachedDatabase, alias);
  }
}

class SignInMethod extends DataClass implements Insertable<SignInMethod> {
  final String accountId;
  final String kind;
  final String secret;
  const SignInMethod({
    required this.accountId,
    required this.kind,
    required this.secret,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['kind'] = Variable<String>(kind);
    map['secret'] = Variable<String>(secret);
    return map;
  }

  SignInMethodsCompanion toCompanion(bool nullToAbsent) {
    return SignInMethodsCompanion(
      accountId: Value(accountId),
      kind: Value(kind),
      secret: Value(secret),
    );
  }

  factory SignInMethod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignInMethod(
      accountId: serializer.fromJson<String>(json['accountId']),
      kind: serializer.fromJson<String>(json['kind']),
      secret: serializer.fromJson<String>(json['secret']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'kind': serializer.toJson<String>(kind),
      'secret': serializer.toJson<String>(secret),
    };
  }

  SignInMethod copyWith({String? accountId, String? kind, String? secret}) =>
      SignInMethod(
        accountId: accountId ?? this.accountId,
        kind: kind ?? this.kind,
        secret: secret ?? this.secret,
      );
  SignInMethod copyWithCompanion(SignInMethodsCompanion data) {
    return SignInMethod(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      kind: data.kind.present ? data.kind.value : this.kind,
      secret: data.secret.present ? data.secret.value : this.secret,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignInMethod(')
          ..write('accountId: $accountId, ')
          ..write('kind: $kind, ')
          ..write('secret: $secret')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, kind, secret);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignInMethod &&
          other.accountId == this.accountId &&
          other.kind == this.kind &&
          other.secret == this.secret);
}

class SignInMethodsCompanion extends UpdateCompanion<SignInMethod> {
  final Value<String> accountId;
  final Value<String> kind;
  final Value<String> secret;
  final Value<int> rowid;
  const SignInMethodsCompanion({
    this.accountId = const Value.absent(),
    this.kind = const Value.absent(),
    this.secret = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignInMethodsCompanion.insert({
    required String accountId,
    required String kind,
    required String secret,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       kind = Value(kind),
       secret = Value(secret);
  static Insertable<SignInMethod> custom({
    Expression<String>? accountId,
    Expression<String>? kind,
    Expression<String>? secret,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (kind != null) 'kind': kind,
      if (secret != null) 'secret': secret,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignInMethodsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? kind,
    Value<String>? secret,
    Value<int>? rowid,
  }) {
    return SignInMethodsCompanion(
      accountId: accountId ?? this.accountId,
      kind: kind ?? this.kind,
      secret: secret ?? this.secret,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (secret.present) {
      map['secret'] = Variable<String>(secret.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignInMethodsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('kind: $kind, ')
          ..write('secret: $secret, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tokenHashMeta = const VerificationMeta(
    'tokenHash',
  );
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
    'token_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _clientMeta = const VerificationMeta('client');
  @override
  late final GeneratedColumn<String> client = GeneratedColumn<String>(
    'client',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<int> lastUsedAt = GeneratedColumn<int>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    tokenHash,
    client,
    createdAt,
    lastUsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('token_hash')) {
      context.handle(
        _tokenHashMeta,
        tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenHashMeta);
    }
    if (data.containsKey('client')) {
      context.handle(
        _clientMeta,
        client.isAcceptableOrUnknown(data['client']!, _clientMeta),
      );
    } else if (isInserting) {
      context.missing(_clientMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      tokenHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_hash'],
      )!,
      client: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_used_at'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final String id;
  final String accountId;
  final String tokenHash;
  final String client;
  final int createdAt;
  final int lastUsedAt;
  const Session({
    required this.id,
    required this.accountId,
    required this.tokenHash,
    required this.client,
    required this.createdAt,
    required this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['token_hash'] = Variable<String>(tokenHash);
    map['client'] = Variable<String>(client);
    map['created_at'] = Variable<int>(createdAt);
    map['last_used_at'] = Variable<int>(lastUsedAt);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      tokenHash: Value(tokenHash),
      client: Value(client),
      createdAt: Value(createdAt),
      lastUsedAt: Value(lastUsedAt),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      tokenHash: serializer.fromJson<String>(json['tokenHash']),
      client: serializer.fromJson<String>(json['client']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      lastUsedAt: serializer.fromJson<int>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'tokenHash': serializer.toJson<String>(tokenHash),
      'client': serializer.toJson<String>(client),
      'createdAt': serializer.toJson<int>(createdAt),
      'lastUsedAt': serializer.toJson<int>(lastUsedAt),
    };
  }

  Session copyWith({
    String? id,
    String? accountId,
    String? tokenHash,
    String? client,
    int? createdAt,
    int? lastUsedAt,
  }) => Session(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    tokenHash: tokenHash ?? this.tokenHash,
    client: client ?? this.client,
    createdAt: createdAt ?? this.createdAt,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      tokenHash: data.tokenHash.present ? data.tokenHash.value : this.tokenHash,
      client: data.client.present ? data.client.value : this.client,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('client: $client, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, accountId, tokenHash, client, createdAt, lastUsedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.tokenHash == this.tokenHash &&
          other.client == this.client &&
          other.createdAt == this.createdAt &&
          other.lastUsedAt == this.lastUsedAt);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> tokenHash;
  final Value<String> client;
  final Value<int> createdAt;
  final Value<int> lastUsedAt;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.tokenHash = const Value.absent(),
    this.client = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    required String accountId,
    required String tokenHash,
    required String client,
    required int createdAt,
    required int lastUsedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       tokenHash = Value(tokenHash),
       client = Value(client),
       createdAt = Value(createdAt),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<Session> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? tokenHash,
    Expression<String>? client,
    Expression<int>? createdAt,
    Expression<int>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (tokenHash != null) 'token_hash': tokenHash,
      if (client != null) 'client': client,
      if (createdAt != null) 'created_at': createdAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? tokenHash,
    Value<String>? client,
    Value<int>? createdAt,
    Value<int>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      tokenHash: tokenHash ?? this.tokenHash,
      client: client ?? this.client,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    if (client.present) {
      map['client'] = Variable<String>(client.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<int>(lastUsedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('client: $client, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvitesTable extends Invites with TableInfo<$InvitesTable, Invite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvitesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeHashMeta = const VerificationMeta(
    'codeHash',
  );
  @override
  late final GeneratedColumn<String> codeHash = GeneratedColumn<String>(
    'code_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [codeHash, expiresAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Invite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code_hash')) {
      context.handle(
        _codeHashMeta,
        codeHash.isAcceptableOrUnknown(data['code_hash']!, _codeHashMeta),
      );
    } else if (isInserting) {
      context.missing(_codeHashMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {codeHash};
  @override
  Invite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Invite(
      codeHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code_hash'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
    );
  }

  @override
  $InvitesTable createAlias(String alias) {
    return $InvitesTable(attachedDatabase, alias);
  }
}

class Invite extends DataClass implements Insertable<Invite> {
  final String codeHash;
  final int expiresAt;
  const Invite({required this.codeHash, required this.expiresAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code_hash'] = Variable<String>(codeHash);
    map['expires_at'] = Variable<int>(expiresAt);
    return map;
  }

  InvitesCompanion toCompanion(bool nullToAbsent) {
    return InvitesCompanion(
      codeHash: Value(codeHash),
      expiresAt: Value(expiresAt),
    );
  }

  factory Invite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Invite(
      codeHash: serializer.fromJson<String>(json['codeHash']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'codeHash': serializer.toJson<String>(codeHash),
      'expiresAt': serializer.toJson<int>(expiresAt),
    };
  }

  Invite copyWith({String? codeHash, int? expiresAt}) => Invite(
    codeHash: codeHash ?? this.codeHash,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  Invite copyWithCompanion(InvitesCompanion data) {
    return Invite(
      codeHash: data.codeHash.present ? data.codeHash.value : this.codeHash,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Invite(')
          ..write('codeHash: $codeHash, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(codeHash, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Invite &&
          other.codeHash == this.codeHash &&
          other.expiresAt == this.expiresAt);
}

class InvitesCompanion extends UpdateCompanion<Invite> {
  final Value<String> codeHash;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const InvitesCompanion({
    this.codeHash = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvitesCompanion.insert({
    required String codeHash,
    required int expiresAt,
    this.rowid = const Value.absent(),
  }) : codeHash = Value(codeHash),
       expiresAt = Value(expiresAt);
  static Insertable<Invite> custom({
    Expression<String>? codeHash,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (codeHash != null) 'code_hash': codeHash,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvitesCompanion copyWith({
    Value<String>? codeHash,
    Value<int>? expiresAt,
    Value<int>? rowid,
  }) {
    return InvitesCompanion(
      codeHash: codeHash ?? this.codeHash,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (codeHash.present) {
      map['code_hash'] = Variable<String>(codeHash.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvitesCompanion(')
          ..write('codeHash: $codeHash, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String name;
  final String value;
  const Setting({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? name, String? value}) =>
      Setting(name: name ?? this.name, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.name == this.name &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProvidersTable extends Providers
    with TableInfo<$ProvidersTable, Provider> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProvidersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, url, token];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'providers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Provider> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Provider map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Provider(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      ),
    );
  }

  @override
  $ProvidersTable createAlias(String alias) {
    return $ProvidersTable(attachedDatabase, alias);
  }
}

class Provider extends DataClass implements Insertable<Provider> {
  final String id;
  final String kind;
  final String url;

  /// The admin's token, encrypted.
  final String? token;
  const Provider({
    required this.id,
    required this.kind,
    required this.url,
    this.token,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || token != null) {
      map['token'] = Variable<String>(token);
    }
    return map;
  }

  ProvidersCompanion toCompanion(bool nullToAbsent) {
    return ProvidersCompanion(
      id: Value(id),
      kind: Value(kind),
      url: Value(url),
      token: token == null && nullToAbsent
          ? const Value.absent()
          : Value(token),
    );
  }

  factory Provider.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Provider(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      url: serializer.fromJson<String>(json['url']),
      token: serializer.fromJson<String?>(json['token']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'url': serializer.toJson<String>(url),
      'token': serializer.toJson<String?>(token),
    };
  }

  Provider copyWith({
    String? id,
    String? kind,
    String? url,
    Value<String?> token = const Value.absent(),
  }) => Provider(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    url: url ?? this.url,
    token: token.present ? token.value : this.token,
  );
  Provider copyWithCompanion(ProvidersCompanion data) {
    return Provider(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      url: data.url.present ? data.url.value : this.url,
      token: data.token.present ? data.token.value : this.token,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Provider(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('url: $url, ')
          ..write('token: $token')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, url, token);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Provider &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.url == this.url &&
          other.token == this.token);
}

class ProvidersCompanion extends UpdateCompanion<Provider> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> url;
  final Value<String?> token;
  final Value<int> rowid;
  const ProvidersCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.url = const Value.absent(),
    this.token = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProvidersCompanion.insert({
    required String id,
    required String kind,
    required String url,
    this.token = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       url = Value(url);
  static Insertable<Provider> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? url,
    Expression<String>? token,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (url != null) 'url': url,
      if (token != null) 'token': token,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProvidersCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? url,
    Value<String?>? token,
    Value<int>? rowid,
  }) {
    return ProvidersCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      url: url ?? this.url,
      token: token ?? this.token,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProvidersCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('url: $url, ')
          ..write('token: $token, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SuggestionsTable extends Suggestions
    with TableInfo<$SuggestionsTable, Suggestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuggestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, url, accountId, status, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suggestions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Suggestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Suggestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Suggestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SuggestionsTable createAlias(String alias) {
    return $SuggestionsTable(attachedDatabase, alias);
  }
}

class Suggestion extends DataClass implements Insertable<Suggestion> {
  final String id;
  final String url;
  final String? accountId;
  final String status;
  final int createdAt;
  const Suggestion({
    required this.id,
    required this.url,
    this.accountId,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SuggestionsCompanion toCompanion(bool nullToAbsent) {
    return SuggestionsCompanion(
      id: Value(id),
      url: Value(url),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory Suggestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Suggestion(
      id: serializer.fromJson<String>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'url': serializer.toJson<String>(url),
      'accountId': serializer.toJson<String?>(accountId),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  Suggestion copyWith({
    String? id,
    String? url,
    Value<String?> accountId = const Value.absent(),
    String? status,
    int? createdAt,
  }) => Suggestion(
    id: id ?? this.id,
    url: url ?? this.url,
    accountId: accountId.present ? accountId.value : this.accountId,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  Suggestion copyWithCompanion(SuggestionsCompanion data) {
    return Suggestion(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Suggestion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('accountId: $accountId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, url, accountId, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Suggestion &&
          other.id == this.id &&
          other.url == this.url &&
          other.accountId == this.accountId &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class SuggestionsCompanion extends UpdateCompanion<Suggestion> {
  final Value<String> id;
  final Value<String> url;
  final Value<String?> accountId;
  final Value<String> status;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SuggestionsCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.accountId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuggestionsCompanion.insert({
    required String id,
    required String url,
    this.accountId = const Value.absent(),
    required String status,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       url = Value(url),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<Suggestion> custom({
    Expression<String>? id,
    Expression<String>? url,
    Expression<String>? accountId,
    Expression<String>? status,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (accountId != null) 'account_id': accountId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuggestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? url,
    Value<String?>? accountId,
    Value<String>? status,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SuggestionsCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      accountId: accountId ?? this.accountId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuggestionsCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('accountId: $accountId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepositoriesTable extends Repositories
    with TableInfo<$RepositoriesTable, Repository> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepositoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id)',
    ),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _privateMeta = const VerificationMeta(
    'private',
  );
  @override
  late final GeneratedColumn<bool> private = GeneratedColumn<bool>(
    'private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("private" IN (0, 1))',
    ),
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCheckedAtMeta = const VerificationMeta(
    'lastCheckedAt',
  );
  @override
  late final GeneratedColumn<int> lastCheckedAt = GeneratedColumn<int>(
    'last_checked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    providerId,
    path,
    private,
    etag,
    lastCheckedAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repositories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Repository> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('private')) {
      context.handle(
        _privateMeta,
        private.isAcceptableOrUnknown(data['private']!, _privateMeta),
      );
    } else if (isInserting) {
      context.missing(_privateMeta);
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('last_checked_at')) {
      context.handle(
        _lastCheckedAtMeta,
        lastCheckedAt.isAcceptableOrUnknown(
          data['last_checked_at']!,
          _lastCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {providerId, path},
  ];
  @override
  Repository map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Repository(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      private: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}private'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      lastCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_checked_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $RepositoriesTable createAlias(String alias) {
    return $RepositoriesTable(attachedDatabase, alias);
  }
}

class Repository extends DataClass implements Insertable<Repository> {
  final String id;
  final String providerId;
  final String path;
  final bool private;
  final String? etag;
  final int? lastCheckedAt;
  final String? lastError;
  const Repository({
    required this.id,
    required this.providerId,
    required this.path,
    required this.private,
    this.etag,
    this.lastCheckedAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['provider_id'] = Variable<String>(providerId);
    map['path'] = Variable<String>(path);
    map['private'] = Variable<bool>(private);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastCheckedAt != null) {
      map['last_checked_at'] = Variable<int>(lastCheckedAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  RepositoriesCompanion toCompanion(bool nullToAbsent) {
    return RepositoriesCompanion(
      id: Value(id),
      providerId: Value(providerId),
      path: Value(path),
      private: Value(private),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastCheckedAt: lastCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckedAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory Repository.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Repository(
      id: serializer.fromJson<String>(json['id']),
      providerId: serializer.fromJson<String>(json['providerId']),
      path: serializer.fromJson<String>(json['path']),
      private: serializer.fromJson<bool>(json['private']),
      etag: serializer.fromJson<String?>(json['etag']),
      lastCheckedAt: serializer.fromJson<int?>(json['lastCheckedAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'providerId': serializer.toJson<String>(providerId),
      'path': serializer.toJson<String>(path),
      'private': serializer.toJson<bool>(private),
      'etag': serializer.toJson<String?>(etag),
      'lastCheckedAt': serializer.toJson<int?>(lastCheckedAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  Repository copyWith({
    String? id,
    String? providerId,
    String? path,
    bool? private,
    Value<String?> etag = const Value.absent(),
    Value<int?> lastCheckedAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => Repository(
    id: id ?? this.id,
    providerId: providerId ?? this.providerId,
    path: path ?? this.path,
    private: private ?? this.private,
    etag: etag.present ? etag.value : this.etag,
    lastCheckedAt: lastCheckedAt.present
        ? lastCheckedAt.value
        : this.lastCheckedAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  Repository copyWithCompanion(RepositoriesCompanion data) {
    return Repository(
      id: data.id.present ? data.id.value : this.id,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      path: data.path.present ? data.path.value : this.path,
      private: data.private.present ? data.private.value : this.private,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastCheckedAt: data.lastCheckedAt.present
          ? data.lastCheckedAt.value
          : this.lastCheckedAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Repository(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('path: $path, ')
          ..write('private: $private, ')
          ..write('etag: $etag, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    providerId,
    path,
    private,
    etag,
    lastCheckedAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Repository &&
          other.id == this.id &&
          other.providerId == this.providerId &&
          other.path == this.path &&
          other.private == this.private &&
          other.etag == this.etag &&
          other.lastCheckedAt == this.lastCheckedAt &&
          other.lastError == this.lastError);
}

class RepositoriesCompanion extends UpdateCompanion<Repository> {
  final Value<String> id;
  final Value<String> providerId;
  final Value<String> path;
  final Value<bool> private;
  final Value<String?> etag;
  final Value<int?> lastCheckedAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const RepositoriesCompanion({
    this.id = const Value.absent(),
    this.providerId = const Value.absent(),
    this.path = const Value.absent(),
    this.private = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepositoriesCompanion.insert({
    required String id,
    required String providerId,
    required String path,
    required bool private,
    this.etag = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       providerId = Value(providerId),
       path = Value(path),
       private = Value(private);
  static Insertable<Repository> custom({
    Expression<String>? id,
    Expression<String>? providerId,
    Expression<String>? path,
    Expression<bool>? private,
    Expression<String>? etag,
    Expression<int>? lastCheckedAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (path != null) 'path': path,
      if (private != null) 'private': private,
      if (etag != null) 'etag': etag,
      if (lastCheckedAt != null) 'last_checked_at': lastCheckedAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepositoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? providerId,
    Value<String>? path,
    Value<bool>? private,
    Value<String?>? etag,
    Value<int?>? lastCheckedAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return RepositoriesCompanion(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      path: path ?? this.path,
      private: private ?? this.private,
      etag: etag ?? this.etag,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (private.present) {
      map['private'] = Variable<bool>(private.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastCheckedAt.present) {
      map['last_checked_at'] = Variable<int>(lastCheckedAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepositoriesCompanion(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('path: $path, ')
          ..write('private: $private, ')
          ..write('etag: $etag, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListingsTable extends Listings with TableInfo<$ListingsTable, Listing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repositoryIdMeta = const VerificationMeta(
    'repositoryId',
  );
  @override
  late final GeneratedColumn<String> repositoryId = GeneratedColumn<String>(
    'repository_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES repositories (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _appIdMeta = const VerificationMeta('appId');
  @override
  late final GeneratedColumn<String> appId = GeneratedColumn<String>(
    'app_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  certificates = GeneratedColumn<String>(
    'certificates',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ListingsTable.$convertercertificates);
  static const VerificationMeta _filePatternMeta = const VerificationMeta(
    'filePattern',
  );
  @override
  late final GeneratedColumn<String> filePattern = GeneratedColumn<String>(
    'file_pattern',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _liveUrlMeta = const VerificationMeta(
    'liveUrl',
  );
  @override
  late final GeneratedColumn<String> liveUrl = GeneratedColumn<String>(
    'live_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconUrlMeta = const VerificationMeta(
    'iconUrl',
  );
  @override
  late final GeneratedColumn<String> iconUrl = GeneratedColumn<String>(
    'icon_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  screenshots = GeneratedColumn<String>(
    'screenshots',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ListingsTable.$converterscreenshots);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> edited =
      GeneratedColumn<String>(
        'edited',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ListingsTable.$converteredited);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unsafeReasonMeta = const VerificationMeta(
    'unsafeReason',
  );
  @override
  late final GeneratedColumn<String> unsafeReason = GeneratedColumn<String>(
    'unsafe_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unsafeSinceMeta = const VerificationMeta(
    'unsafeSince',
  );
  @override
  late final GeneratedColumn<int> unsafeSince = GeneratedColumn<int>(
    'unsafe_since',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    repositoryId,
    appId,
    certificates,
    filePattern,
    liveUrl,
    name,
    summary,
    description,
    category,
    iconUrl,
    screenshots,
    edited,
    createdAt,
    unsafeReason,
    unsafeSince,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'listings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Listing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('repository_id')) {
      context.handle(
        _repositoryIdMeta,
        repositoryId.isAcceptableOrUnknown(
          data['repository_id']!,
          _repositoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repositoryIdMeta);
    }
    if (data.containsKey('app_id')) {
      context.handle(
        _appIdMeta,
        appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta),
      );
    }
    if (data.containsKey('file_pattern')) {
      context.handle(
        _filePatternMeta,
        filePattern.isAcceptableOrUnknown(
          data['file_pattern']!,
          _filePatternMeta,
        ),
      );
    }
    if (data.containsKey('live_url')) {
      context.handle(
        _liveUrlMeta,
        liveUrl.isAcceptableOrUnknown(data['live_url']!, _liveUrlMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('icon_url')) {
      context.handle(
        _iconUrlMeta,
        iconUrl.isAcceptableOrUnknown(data['icon_url']!, _iconUrlMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('unsafe_reason')) {
      context.handle(
        _unsafeReasonMeta,
        unsafeReason.isAcceptableOrUnknown(
          data['unsafe_reason']!,
          _unsafeReasonMeta,
        ),
      );
    }
    if (data.containsKey('unsafe_since')) {
      context.handle(
        _unsafeSinceMeta,
        unsafeSince.isAcceptableOrUnknown(
          data['unsafe_since']!,
          _unsafeSinceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Listing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Listing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      repositoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repository_id'],
      )!,
      appId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_id'],
      ),
      certificates: $ListingsTable.$convertercertificates.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}certificates'],
        )!,
      ),
      filePattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_pattern'],
      ),
      liveUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}live_url'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      iconUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_url'],
      ),
      screenshots: $ListingsTable.$converterscreenshots.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}screenshots'],
        )!,
      ),
      edited: $ListingsTable.$converteredited.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}edited'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      unsafeReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unsafe_reason'],
      ),
      unsafeSince: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unsafe_since'],
      ),
    );
  }

  @override
  $ListingsTable createAlias(String alias) {
    return $ListingsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertercertificates =
      const StringList();
  static TypeConverter<List<String>, String> $converterscreenshots =
      const StringList();
  static TypeConverter<List<String>, String> $converteredited =
      const StringList();
}

class Listing extends DataClass implements Insertable<Listing> {
  final String id;
  final String repositoryId;

  /// Null for a web app.
  final String? appId;

  /// The SHA-256 digests of the approved signing certificates.
  final List<String> certificates;
  final String? filePattern;
  final String? liveUrl;
  final String name;
  final String summary;
  final String description;
  final String category;
  final String? iconUrl;
  final List<String> screenshots;

  /// Details a person changed, which stay as they are (spec 004).
  final List<String> edited;
  final int createdAt;

  /// Why a curator marked it unsafe, and when. Null while it is not.
  final String? unsafeReason;
  final int? unsafeSince;
  const Listing({
    required this.id,
    required this.repositoryId,
    this.appId,
    required this.certificates,
    this.filePattern,
    this.liveUrl,
    required this.name,
    required this.summary,
    required this.description,
    required this.category,
    this.iconUrl,
    required this.screenshots,
    required this.edited,
    required this.createdAt,
    this.unsafeReason,
    this.unsafeSince,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['repository_id'] = Variable<String>(repositoryId);
    if (!nullToAbsent || appId != null) {
      map['app_id'] = Variable<String>(appId);
    }
    {
      map['certificates'] = Variable<String>(
        $ListingsTable.$convertercertificates.toSql(certificates),
      );
    }
    if (!nullToAbsent || filePattern != null) {
      map['file_pattern'] = Variable<String>(filePattern);
    }
    if (!nullToAbsent || liveUrl != null) {
      map['live_url'] = Variable<String>(liveUrl);
    }
    map['name'] = Variable<String>(name);
    map['summary'] = Variable<String>(summary);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || iconUrl != null) {
      map['icon_url'] = Variable<String>(iconUrl);
    }
    {
      map['screenshots'] = Variable<String>(
        $ListingsTable.$converterscreenshots.toSql(screenshots),
      );
    }
    {
      map['edited'] = Variable<String>(
        $ListingsTable.$converteredited.toSql(edited),
      );
    }
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || unsafeReason != null) {
      map['unsafe_reason'] = Variable<String>(unsafeReason);
    }
    if (!nullToAbsent || unsafeSince != null) {
      map['unsafe_since'] = Variable<int>(unsafeSince);
    }
    return map;
  }

  ListingsCompanion toCompanion(bool nullToAbsent) {
    return ListingsCompanion(
      id: Value(id),
      repositoryId: Value(repositoryId),
      appId: appId == null && nullToAbsent
          ? const Value.absent()
          : Value(appId),
      certificates: Value(certificates),
      filePattern: filePattern == null && nullToAbsent
          ? const Value.absent()
          : Value(filePattern),
      liveUrl: liveUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(liveUrl),
      name: Value(name),
      summary: Value(summary),
      description: Value(description),
      category: Value(category),
      iconUrl: iconUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(iconUrl),
      screenshots: Value(screenshots),
      edited: Value(edited),
      createdAt: Value(createdAt),
      unsafeReason: unsafeReason == null && nullToAbsent
          ? const Value.absent()
          : Value(unsafeReason),
      unsafeSince: unsafeSince == null && nullToAbsent
          ? const Value.absent()
          : Value(unsafeSince),
    );
  }

  factory Listing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Listing(
      id: serializer.fromJson<String>(json['id']),
      repositoryId: serializer.fromJson<String>(json['repositoryId']),
      appId: serializer.fromJson<String?>(json['appId']),
      certificates: serializer.fromJson<List<String>>(json['certificates']),
      filePattern: serializer.fromJson<String?>(json['filePattern']),
      liveUrl: serializer.fromJson<String?>(json['liveUrl']),
      name: serializer.fromJson<String>(json['name']),
      summary: serializer.fromJson<String>(json['summary']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      iconUrl: serializer.fromJson<String?>(json['iconUrl']),
      screenshots: serializer.fromJson<List<String>>(json['screenshots']),
      edited: serializer.fromJson<List<String>>(json['edited']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      unsafeReason: serializer.fromJson<String?>(json['unsafeReason']),
      unsafeSince: serializer.fromJson<int?>(json['unsafeSince']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'repositoryId': serializer.toJson<String>(repositoryId),
      'appId': serializer.toJson<String?>(appId),
      'certificates': serializer.toJson<List<String>>(certificates),
      'filePattern': serializer.toJson<String?>(filePattern),
      'liveUrl': serializer.toJson<String?>(liveUrl),
      'name': serializer.toJson<String>(name),
      'summary': serializer.toJson<String>(summary),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'iconUrl': serializer.toJson<String?>(iconUrl),
      'screenshots': serializer.toJson<List<String>>(screenshots),
      'edited': serializer.toJson<List<String>>(edited),
      'createdAt': serializer.toJson<int>(createdAt),
      'unsafeReason': serializer.toJson<String?>(unsafeReason),
      'unsafeSince': serializer.toJson<int?>(unsafeSince),
    };
  }

  Listing copyWith({
    String? id,
    String? repositoryId,
    Value<String?> appId = const Value.absent(),
    List<String>? certificates,
    Value<String?> filePattern = const Value.absent(),
    Value<String?> liveUrl = const Value.absent(),
    String? name,
    String? summary,
    String? description,
    String? category,
    Value<String?> iconUrl = const Value.absent(),
    List<String>? screenshots,
    List<String>? edited,
    int? createdAt,
    Value<String?> unsafeReason = const Value.absent(),
    Value<int?> unsafeSince = const Value.absent(),
  }) => Listing(
    id: id ?? this.id,
    repositoryId: repositoryId ?? this.repositoryId,
    appId: appId.present ? appId.value : this.appId,
    certificates: certificates ?? this.certificates,
    filePattern: filePattern.present ? filePattern.value : this.filePattern,
    liveUrl: liveUrl.present ? liveUrl.value : this.liveUrl,
    name: name ?? this.name,
    summary: summary ?? this.summary,
    description: description ?? this.description,
    category: category ?? this.category,
    iconUrl: iconUrl.present ? iconUrl.value : this.iconUrl,
    screenshots: screenshots ?? this.screenshots,
    edited: edited ?? this.edited,
    createdAt: createdAt ?? this.createdAt,
    unsafeReason: unsafeReason.present ? unsafeReason.value : this.unsafeReason,
    unsafeSince: unsafeSince.present ? unsafeSince.value : this.unsafeSince,
  );
  Listing copyWithCompanion(ListingsCompanion data) {
    return Listing(
      id: data.id.present ? data.id.value : this.id,
      repositoryId: data.repositoryId.present
          ? data.repositoryId.value
          : this.repositoryId,
      appId: data.appId.present ? data.appId.value : this.appId,
      certificates: data.certificates.present
          ? data.certificates.value
          : this.certificates,
      filePattern: data.filePattern.present
          ? data.filePattern.value
          : this.filePattern,
      liveUrl: data.liveUrl.present ? data.liveUrl.value : this.liveUrl,
      name: data.name.present ? data.name.value : this.name,
      summary: data.summary.present ? data.summary.value : this.summary,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      iconUrl: data.iconUrl.present ? data.iconUrl.value : this.iconUrl,
      screenshots: data.screenshots.present
          ? data.screenshots.value
          : this.screenshots,
      edited: data.edited.present ? data.edited.value : this.edited,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      unsafeReason: data.unsafeReason.present
          ? data.unsafeReason.value
          : this.unsafeReason,
      unsafeSince: data.unsafeSince.present
          ? data.unsafeSince.value
          : this.unsafeSince,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Listing(')
          ..write('id: $id, ')
          ..write('repositoryId: $repositoryId, ')
          ..write('appId: $appId, ')
          ..write('certificates: $certificates, ')
          ..write('filePattern: $filePattern, ')
          ..write('liveUrl: $liveUrl, ')
          ..write('name: $name, ')
          ..write('summary: $summary, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('iconUrl: $iconUrl, ')
          ..write('screenshots: $screenshots, ')
          ..write('edited: $edited, ')
          ..write('createdAt: $createdAt, ')
          ..write('unsafeReason: $unsafeReason, ')
          ..write('unsafeSince: $unsafeSince')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    repositoryId,
    appId,
    certificates,
    filePattern,
    liveUrl,
    name,
    summary,
    description,
    category,
    iconUrl,
    screenshots,
    edited,
    createdAt,
    unsafeReason,
    unsafeSince,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Listing &&
          other.id == this.id &&
          other.repositoryId == this.repositoryId &&
          other.appId == this.appId &&
          other.certificates == this.certificates &&
          other.filePattern == this.filePattern &&
          other.liveUrl == this.liveUrl &&
          other.name == this.name &&
          other.summary == this.summary &&
          other.description == this.description &&
          other.category == this.category &&
          other.iconUrl == this.iconUrl &&
          other.screenshots == this.screenshots &&
          other.edited == this.edited &&
          other.createdAt == this.createdAt &&
          other.unsafeReason == this.unsafeReason &&
          other.unsafeSince == this.unsafeSince);
}

class ListingsCompanion extends UpdateCompanion<Listing> {
  final Value<String> id;
  final Value<String> repositoryId;
  final Value<String?> appId;
  final Value<List<String>> certificates;
  final Value<String?> filePattern;
  final Value<String?> liveUrl;
  final Value<String> name;
  final Value<String> summary;
  final Value<String> description;
  final Value<String> category;
  final Value<String?> iconUrl;
  final Value<List<String>> screenshots;
  final Value<List<String>> edited;
  final Value<int> createdAt;
  final Value<String?> unsafeReason;
  final Value<int?> unsafeSince;
  final Value<int> rowid;
  const ListingsCompanion({
    this.id = const Value.absent(),
    this.repositoryId = const Value.absent(),
    this.appId = const Value.absent(),
    this.certificates = const Value.absent(),
    this.filePattern = const Value.absent(),
    this.liveUrl = const Value.absent(),
    this.name = const Value.absent(),
    this.summary = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.iconUrl = const Value.absent(),
    this.screenshots = const Value.absent(),
    this.edited = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.unsafeReason = const Value.absent(),
    this.unsafeSince = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListingsCompanion.insert({
    required String id,
    required String repositoryId,
    this.appId = const Value.absent(),
    required List<String> certificates,
    this.filePattern = const Value.absent(),
    this.liveUrl = const Value.absent(),
    required String name,
    required String summary,
    required String description,
    required String category,
    this.iconUrl = const Value.absent(),
    required List<String> screenshots,
    required List<String> edited,
    required int createdAt,
    this.unsafeReason = const Value.absent(),
    this.unsafeSince = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       repositoryId = Value(repositoryId),
       certificates = Value(certificates),
       name = Value(name),
       summary = Value(summary),
       description = Value(description),
       category = Value(category),
       screenshots = Value(screenshots),
       edited = Value(edited),
       createdAt = Value(createdAt);
  static Insertable<Listing> custom({
    Expression<String>? id,
    Expression<String>? repositoryId,
    Expression<String>? appId,
    Expression<String>? certificates,
    Expression<String>? filePattern,
    Expression<String>? liveUrl,
    Expression<String>? name,
    Expression<String>? summary,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? iconUrl,
    Expression<String>? screenshots,
    Expression<String>? edited,
    Expression<int>? createdAt,
    Expression<String>? unsafeReason,
    Expression<int>? unsafeSince,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repositoryId != null) 'repository_id': repositoryId,
      if (appId != null) 'app_id': appId,
      if (certificates != null) 'certificates': certificates,
      if (filePattern != null) 'file_pattern': filePattern,
      if (liveUrl != null) 'live_url': liveUrl,
      if (name != null) 'name': name,
      if (summary != null) 'summary': summary,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (iconUrl != null) 'icon_url': iconUrl,
      if (screenshots != null) 'screenshots': screenshots,
      if (edited != null) 'edited': edited,
      if (createdAt != null) 'created_at': createdAt,
      if (unsafeReason != null) 'unsafe_reason': unsafeReason,
      if (unsafeSince != null) 'unsafe_since': unsafeSince,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListingsCompanion copyWith({
    Value<String>? id,
    Value<String>? repositoryId,
    Value<String?>? appId,
    Value<List<String>>? certificates,
    Value<String?>? filePattern,
    Value<String?>? liveUrl,
    Value<String>? name,
    Value<String>? summary,
    Value<String>? description,
    Value<String>? category,
    Value<String?>? iconUrl,
    Value<List<String>>? screenshots,
    Value<List<String>>? edited,
    Value<int>? createdAt,
    Value<String?>? unsafeReason,
    Value<int?>? unsafeSince,
    Value<int>? rowid,
  }) {
    return ListingsCompanion(
      id: id ?? this.id,
      repositoryId: repositoryId ?? this.repositoryId,
      appId: appId ?? this.appId,
      certificates: certificates ?? this.certificates,
      filePattern: filePattern ?? this.filePattern,
      liveUrl: liveUrl ?? this.liveUrl,
      name: name ?? this.name,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      category: category ?? this.category,
      iconUrl: iconUrl ?? this.iconUrl,
      screenshots: screenshots ?? this.screenshots,
      edited: edited ?? this.edited,
      createdAt: createdAt ?? this.createdAt,
      unsafeReason: unsafeReason ?? this.unsafeReason,
      unsafeSince: unsafeSince ?? this.unsafeSince,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (repositoryId.present) {
      map['repository_id'] = Variable<String>(repositoryId.value);
    }
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (certificates.present) {
      map['certificates'] = Variable<String>(
        $ListingsTable.$convertercertificates.toSql(certificates.value),
      );
    }
    if (filePattern.present) {
      map['file_pattern'] = Variable<String>(filePattern.value);
    }
    if (liveUrl.present) {
      map['live_url'] = Variable<String>(liveUrl.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (iconUrl.present) {
      map['icon_url'] = Variable<String>(iconUrl.value);
    }
    if (screenshots.present) {
      map['screenshots'] = Variable<String>(
        $ListingsTable.$converterscreenshots.toSql(screenshots.value),
      );
    }
    if (edited.present) {
      map['edited'] = Variable<String>(
        $ListingsTable.$converteredited.toSql(edited.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (unsafeReason.present) {
      map['unsafe_reason'] = Variable<String>(unsafeReason.value);
    }
    if (unsafeSince.present) {
      map['unsafe_since'] = Variable<int>(unsafeSince.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListingsCompanion(')
          ..write('id: $id, ')
          ..write('repositoryId: $repositoryId, ')
          ..write('appId: $appId, ')
          ..write('certificates: $certificates, ')
          ..write('filePattern: $filePattern, ')
          ..write('liveUrl: $liveUrl, ')
          ..write('name: $name, ')
          ..write('summary: $summary, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('iconUrl: $iconUrl, ')
          ..write('screenshots: $screenshots, ')
          ..write('edited: $edited, ')
          ..write('createdAt: $createdAt, ')
          ..write('unsafeReason: $unsafeReason, ')
          ..write('unsafeSince: $unsafeSince, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReleasesTable extends Releases with TableInfo<$ReleasesTable, Release> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReleasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _listingIdMeta = const VerificationMeta(
    'listingId',
  );
  @override
  late final GeneratedColumn<String> listingId = GeneratedColumn<String>(
    'listing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES listings (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prereleaseMeta = const VerificationMeta(
    'prerelease',
  );
  @override
  late final GeneratedColumn<bool> prerelease = GeneratedColumn<bool>(
    'prerelease',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prerelease" IN (0, 1))',
    ),
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<int> publishedAt = GeneratedColumn<int>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> heldFor =
      GeneratedColumn<String>(
        'held_for',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ReleasesTable.$converterheldFor);
  @override
  List<GeneratedColumn> get $columns => [
    listingId,
    tag,
    name,
    notes,
    prerelease,
    publishedAt,
    heldFor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'releases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Release> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('listing_id')) {
      context.handle(
        _listingIdMeta,
        listingId.isAcceptableOrUnknown(data['listing_id']!, _listingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listingIdMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('prerelease')) {
      context.handle(
        _prereleaseMeta,
        prerelease.isAcceptableOrUnknown(data['prerelease']!, _prereleaseMeta),
      );
    } else if (isInserting) {
      context.missing(_prereleaseMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {listingId, tag};
  @override
  Release map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Release(
      listingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_id'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      prerelease: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prerelease'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}published_at'],
      )!,
      heldFor: $ReleasesTable.$converterheldFor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}held_for'],
        )!,
      ),
    );
  }

  @override
  $ReleasesTable createAlias(String alias) {
    return $ReleasesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterheldFor =
      const StringList();
}

class Release extends DataClass implements Insertable<Release> {
  final String listingId;
  final String tag;
  final String name;
  final String notes;
  final bool prerelease;
  final int publishedAt;

  /// Why it waits for a curator. Empty once it is published.
  final List<String> heldFor;
  const Release({
    required this.listingId,
    required this.tag,
    required this.name,
    required this.notes,
    required this.prerelease,
    required this.publishedAt,
    required this.heldFor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['listing_id'] = Variable<String>(listingId);
    map['tag'] = Variable<String>(tag);
    map['name'] = Variable<String>(name);
    map['notes'] = Variable<String>(notes);
    map['prerelease'] = Variable<bool>(prerelease);
    map['published_at'] = Variable<int>(publishedAt);
    {
      map['held_for'] = Variable<String>(
        $ReleasesTable.$converterheldFor.toSql(heldFor),
      );
    }
    return map;
  }

  ReleasesCompanion toCompanion(bool nullToAbsent) {
    return ReleasesCompanion(
      listingId: Value(listingId),
      tag: Value(tag),
      name: Value(name),
      notes: Value(notes),
      prerelease: Value(prerelease),
      publishedAt: Value(publishedAt),
      heldFor: Value(heldFor),
    );
  }

  factory Release.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Release(
      listingId: serializer.fromJson<String>(json['listingId']),
      tag: serializer.fromJson<String>(json['tag']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String>(json['notes']),
      prerelease: serializer.fromJson<bool>(json['prerelease']),
      publishedAt: serializer.fromJson<int>(json['publishedAt']),
      heldFor: serializer.fromJson<List<String>>(json['heldFor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'listingId': serializer.toJson<String>(listingId),
      'tag': serializer.toJson<String>(tag),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String>(notes),
      'prerelease': serializer.toJson<bool>(prerelease),
      'publishedAt': serializer.toJson<int>(publishedAt),
      'heldFor': serializer.toJson<List<String>>(heldFor),
    };
  }

  Release copyWith({
    String? listingId,
    String? tag,
    String? name,
    String? notes,
    bool? prerelease,
    int? publishedAt,
    List<String>? heldFor,
  }) => Release(
    listingId: listingId ?? this.listingId,
    tag: tag ?? this.tag,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    prerelease: prerelease ?? this.prerelease,
    publishedAt: publishedAt ?? this.publishedAt,
    heldFor: heldFor ?? this.heldFor,
  );
  Release copyWithCompanion(ReleasesCompanion data) {
    return Release(
      listingId: data.listingId.present ? data.listingId.value : this.listingId,
      tag: data.tag.present ? data.tag.value : this.tag,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      prerelease: data.prerelease.present
          ? data.prerelease.value
          : this.prerelease,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      heldFor: data.heldFor.present ? data.heldFor.value : this.heldFor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Release(')
          ..write('listingId: $listingId, ')
          ..write('tag: $tag, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('prerelease: $prerelease, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('heldFor: $heldFor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    listingId,
    tag,
    name,
    notes,
    prerelease,
    publishedAt,
    heldFor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Release &&
          other.listingId == this.listingId &&
          other.tag == this.tag &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.prerelease == this.prerelease &&
          other.publishedAt == this.publishedAt &&
          other.heldFor == this.heldFor);
}

class ReleasesCompanion extends UpdateCompanion<Release> {
  final Value<String> listingId;
  final Value<String> tag;
  final Value<String> name;
  final Value<String> notes;
  final Value<bool> prerelease;
  final Value<int> publishedAt;
  final Value<List<String>> heldFor;
  final Value<int> rowid;
  const ReleasesCompanion({
    this.listingId = const Value.absent(),
    this.tag = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.prerelease = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.heldFor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReleasesCompanion.insert({
    required String listingId,
    required String tag,
    required String name,
    required String notes,
    required bool prerelease,
    required int publishedAt,
    required List<String> heldFor,
    this.rowid = const Value.absent(),
  }) : listingId = Value(listingId),
       tag = Value(tag),
       name = Value(name),
       notes = Value(notes),
       prerelease = Value(prerelease),
       publishedAt = Value(publishedAt),
       heldFor = Value(heldFor);
  static Insertable<Release> custom({
    Expression<String>? listingId,
    Expression<String>? tag,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<bool>? prerelease,
    Expression<int>? publishedAt,
    Expression<String>? heldFor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (listingId != null) 'listing_id': listingId,
      if (tag != null) 'tag': tag,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (prerelease != null) 'prerelease': prerelease,
      if (publishedAt != null) 'published_at': publishedAt,
      if (heldFor != null) 'held_for': heldFor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReleasesCompanion copyWith({
    Value<String>? listingId,
    Value<String>? tag,
    Value<String>? name,
    Value<String>? notes,
    Value<bool>? prerelease,
    Value<int>? publishedAt,
    Value<List<String>>? heldFor,
    Value<int>? rowid,
  }) {
    return ReleasesCompanion(
      listingId: listingId ?? this.listingId,
      tag: tag ?? this.tag,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      prerelease: prerelease ?? this.prerelease,
      publishedAt: publishedAt ?? this.publishedAt,
      heldFor: heldFor ?? this.heldFor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (listingId.present) {
      map['listing_id'] = Variable<String>(listingId.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (prerelease.present) {
      map['prerelease'] = Variable<bool>(prerelease.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<int>(publishedAt.value);
    }
    if (heldFor.present) {
      map['held_for'] = Variable<String>(
        $ReleasesTable.$converterheldFor.toSql(heldFor.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReleasesCompanion(')
          ..write('listingId: $listingId, ')
          ..write('tag: $tag, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('prerelease: $prerelease, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('heldFor: $heldFor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReleaseFilesTable extends ReleaseFiles
    with TableInfo<$ReleaseFilesTable, ReleaseFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReleaseFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _listingIdMeta = const VerificationMeta(
    'listingId',
  );
  @override
  late final GeneratedColumn<String> listingId = GeneratedColumn<String>(
    'listing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicUrlMeta = const VerificationMeta(
    'publicUrl',
  );
  @override
  late final GeneratedColumn<String> publicUrl = GeneratedColumn<String>(
    'public_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stampMeta = const VerificationMeta('stamp');
  @override
  late final GeneratedColumn<String> stamp = GeneratedColumn<String>(
    'stamp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionCodeMeta = const VerificationMeta(
    'versionCode',
  );
  @override
  late final GeneratedColumn<int> versionCode = GeneratedColumn<int>(
    'version_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionNameMeta = const VerificationMeta(
    'versionName',
  );
  @override
  late final GeneratedColumn<String> versionName = GeneratedColumn<String>(
    'version_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minSdkMeta = const VerificationMeta('minSdk');
  @override
  late final GeneratedColumn<int> minSdk = GeneratedColumn<int>(
    'min_sdk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetSdkMeta = const VerificationMeta(
    'targetSdk',
  );
  @override
  late final GeneratedColumn<int> targetSdk = GeneratedColumn<int>(
    'target_sdk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> abis =
      GeneratedColumn<String>(
        'abis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ReleaseFilesTable.$converterabis);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  permissions = GeneratedColumn<String>(
    'permissions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ReleaseFilesTable.$converterpermissions);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  certificates = GeneratedColumn<String>(
    'certificates',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ReleaseFilesTable.$convertercertificates);
  @override
  List<GeneratedColumn> get $columns => [
    listingId,
    tag,
    name,
    url,
    publicUrl,
    stamp,
    sha256,
    size,
    versionCode,
    versionName,
    minSdk,
    targetSdk,
    abis,
    permissions,
    certificates,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'release_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReleaseFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('listing_id')) {
      context.handle(
        _listingIdMeta,
        listingId.isAcceptableOrUnknown(data['listing_id']!, _listingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listingIdMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('public_url')) {
      context.handle(
        _publicUrlMeta,
        publicUrl.isAcceptableOrUnknown(data['public_url']!, _publicUrlMeta),
      );
    }
    if (data.containsKey('stamp')) {
      context.handle(
        _stampMeta,
        stamp.isAcceptableOrUnknown(data['stamp']!, _stampMeta),
      );
    } else if (isInserting) {
      context.missing(_stampMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('version_code')) {
      context.handle(
        _versionCodeMeta,
        versionCode.isAcceptableOrUnknown(
          data['version_code']!,
          _versionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionCodeMeta);
    }
    if (data.containsKey('version_name')) {
      context.handle(
        _versionNameMeta,
        versionName.isAcceptableOrUnknown(
          data['version_name']!,
          _versionNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionNameMeta);
    }
    if (data.containsKey('min_sdk')) {
      context.handle(
        _minSdkMeta,
        minSdk.isAcceptableOrUnknown(data['min_sdk']!, _minSdkMeta),
      );
    } else if (isInserting) {
      context.missing(_minSdkMeta);
    }
    if (data.containsKey('target_sdk')) {
      context.handle(
        _targetSdkMeta,
        targetSdk.isAcceptableOrUnknown(data['target_sdk']!, _targetSdkMeta),
      );
    } else if (isInserting) {
      context.missing(_targetSdkMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {listingId, tag, name};
  @override
  ReleaseFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReleaseFile(
      listingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_id'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      publicUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_url'],
      )!,
      stamp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stamp'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      versionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_code'],
      )!,
      versionName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_name'],
      )!,
      minSdk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_sdk'],
      )!,
      targetSdk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sdk'],
      )!,
      abis: $ReleaseFilesTable.$converterabis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}abis'],
        )!,
      ),
      permissions: $ReleaseFilesTable.$converterpermissions.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}permissions'],
        )!,
      ),
      certificates: $ReleaseFilesTable.$convertercertificates.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}certificates'],
        )!,
      ),
    );
  }

  @override
  $ReleaseFilesTable createAlias(String alias) {
    return $ReleaseFilesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterabis =
      const StringList();
  static TypeConverter<List<String>, String> $converterpermissions =
      const StringList();
  static TypeConverter<List<String>, String> $convertercertificates =
      const StringList();
}

class ReleaseFile extends DataClass implements Insertable<ReleaseFile> {
  final String listingId;
  final String tag;
  final String name;

  /// Where the server fetches it, which may need the provider token.
  final String url;

  /// Where clients fetch it from a public repository.
  final String publicUrl;
  final String stamp;
  final String sha256;
  final int size;
  final int versionCode;
  final String versionName;
  final int minSdk;
  final int targetSdk;
  final List<String> abis;
  final List<String> permissions;
  final List<String> certificates;
  const ReleaseFile({
    required this.listingId,
    required this.tag,
    required this.name,
    required this.url,
    required this.publicUrl,
    required this.stamp,
    required this.sha256,
    required this.size,
    required this.versionCode,
    required this.versionName,
    required this.minSdk,
    required this.targetSdk,
    required this.abis,
    required this.permissions,
    required this.certificates,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['listing_id'] = Variable<String>(listingId);
    map['tag'] = Variable<String>(tag);
    map['name'] = Variable<String>(name);
    map['url'] = Variable<String>(url);
    map['public_url'] = Variable<String>(publicUrl);
    map['stamp'] = Variable<String>(stamp);
    map['sha256'] = Variable<String>(sha256);
    map['size'] = Variable<int>(size);
    map['version_code'] = Variable<int>(versionCode);
    map['version_name'] = Variable<String>(versionName);
    map['min_sdk'] = Variable<int>(minSdk);
    map['target_sdk'] = Variable<int>(targetSdk);
    {
      map['abis'] = Variable<String>(
        $ReleaseFilesTable.$converterabis.toSql(abis),
      );
    }
    {
      map['permissions'] = Variable<String>(
        $ReleaseFilesTable.$converterpermissions.toSql(permissions),
      );
    }
    {
      map['certificates'] = Variable<String>(
        $ReleaseFilesTable.$convertercertificates.toSql(certificates),
      );
    }
    return map;
  }

  ReleaseFilesCompanion toCompanion(bool nullToAbsent) {
    return ReleaseFilesCompanion(
      listingId: Value(listingId),
      tag: Value(tag),
      name: Value(name),
      url: Value(url),
      publicUrl: Value(publicUrl),
      stamp: Value(stamp),
      sha256: Value(sha256),
      size: Value(size),
      versionCode: Value(versionCode),
      versionName: Value(versionName),
      minSdk: Value(minSdk),
      targetSdk: Value(targetSdk),
      abis: Value(abis),
      permissions: Value(permissions),
      certificates: Value(certificates),
    );
  }

  factory ReleaseFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReleaseFile(
      listingId: serializer.fromJson<String>(json['listingId']),
      tag: serializer.fromJson<String>(json['tag']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String>(json['url']),
      publicUrl: serializer.fromJson<String>(json['publicUrl']),
      stamp: serializer.fromJson<String>(json['stamp']),
      sha256: serializer.fromJson<String>(json['sha256']),
      size: serializer.fromJson<int>(json['size']),
      versionCode: serializer.fromJson<int>(json['versionCode']),
      versionName: serializer.fromJson<String>(json['versionName']),
      minSdk: serializer.fromJson<int>(json['minSdk']),
      targetSdk: serializer.fromJson<int>(json['targetSdk']),
      abis: serializer.fromJson<List<String>>(json['abis']),
      permissions: serializer.fromJson<List<String>>(json['permissions']),
      certificates: serializer.fromJson<List<String>>(json['certificates']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'listingId': serializer.toJson<String>(listingId),
      'tag': serializer.toJson<String>(tag),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String>(url),
      'publicUrl': serializer.toJson<String>(publicUrl),
      'stamp': serializer.toJson<String>(stamp),
      'sha256': serializer.toJson<String>(sha256),
      'size': serializer.toJson<int>(size),
      'versionCode': serializer.toJson<int>(versionCode),
      'versionName': serializer.toJson<String>(versionName),
      'minSdk': serializer.toJson<int>(minSdk),
      'targetSdk': serializer.toJson<int>(targetSdk),
      'abis': serializer.toJson<List<String>>(abis),
      'permissions': serializer.toJson<List<String>>(permissions),
      'certificates': serializer.toJson<List<String>>(certificates),
    };
  }

  ReleaseFile copyWith({
    String? listingId,
    String? tag,
    String? name,
    String? url,
    String? publicUrl,
    String? stamp,
    String? sha256,
    int? size,
    int? versionCode,
    String? versionName,
    int? minSdk,
    int? targetSdk,
    List<String>? abis,
    List<String>? permissions,
    List<String>? certificates,
  }) => ReleaseFile(
    listingId: listingId ?? this.listingId,
    tag: tag ?? this.tag,
    name: name ?? this.name,
    url: url ?? this.url,
    publicUrl: publicUrl ?? this.publicUrl,
    stamp: stamp ?? this.stamp,
    sha256: sha256 ?? this.sha256,
    size: size ?? this.size,
    versionCode: versionCode ?? this.versionCode,
    versionName: versionName ?? this.versionName,
    minSdk: minSdk ?? this.minSdk,
    targetSdk: targetSdk ?? this.targetSdk,
    abis: abis ?? this.abis,
    permissions: permissions ?? this.permissions,
    certificates: certificates ?? this.certificates,
  );
  ReleaseFile copyWithCompanion(ReleaseFilesCompanion data) {
    return ReleaseFile(
      listingId: data.listingId.present ? data.listingId.value : this.listingId,
      tag: data.tag.present ? data.tag.value : this.tag,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      publicUrl: data.publicUrl.present ? data.publicUrl.value : this.publicUrl,
      stamp: data.stamp.present ? data.stamp.value : this.stamp,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      size: data.size.present ? data.size.value : this.size,
      versionCode: data.versionCode.present
          ? data.versionCode.value
          : this.versionCode,
      versionName: data.versionName.present
          ? data.versionName.value
          : this.versionName,
      minSdk: data.minSdk.present ? data.minSdk.value : this.minSdk,
      targetSdk: data.targetSdk.present ? data.targetSdk.value : this.targetSdk,
      abis: data.abis.present ? data.abis.value : this.abis,
      permissions: data.permissions.present
          ? data.permissions.value
          : this.permissions,
      certificates: data.certificates.present
          ? data.certificates.value
          : this.certificates,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReleaseFile(')
          ..write('listingId: $listingId, ')
          ..write('tag: $tag, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('publicUrl: $publicUrl, ')
          ..write('stamp: $stamp, ')
          ..write('sha256: $sha256, ')
          ..write('size: $size, ')
          ..write('versionCode: $versionCode, ')
          ..write('versionName: $versionName, ')
          ..write('minSdk: $minSdk, ')
          ..write('targetSdk: $targetSdk, ')
          ..write('abis: $abis, ')
          ..write('permissions: $permissions, ')
          ..write('certificates: $certificates')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    listingId,
    tag,
    name,
    url,
    publicUrl,
    stamp,
    sha256,
    size,
    versionCode,
    versionName,
    minSdk,
    targetSdk,
    abis,
    permissions,
    certificates,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReleaseFile &&
          other.listingId == this.listingId &&
          other.tag == this.tag &&
          other.name == this.name &&
          other.url == this.url &&
          other.publicUrl == this.publicUrl &&
          other.stamp == this.stamp &&
          other.sha256 == this.sha256 &&
          other.size == this.size &&
          other.versionCode == this.versionCode &&
          other.versionName == this.versionName &&
          other.minSdk == this.minSdk &&
          other.targetSdk == this.targetSdk &&
          other.abis == this.abis &&
          other.permissions == this.permissions &&
          other.certificates == this.certificates);
}

class ReleaseFilesCompanion extends UpdateCompanion<ReleaseFile> {
  final Value<String> listingId;
  final Value<String> tag;
  final Value<String> name;
  final Value<String> url;
  final Value<String> publicUrl;
  final Value<String> stamp;
  final Value<String> sha256;
  final Value<int> size;
  final Value<int> versionCode;
  final Value<String> versionName;
  final Value<int> minSdk;
  final Value<int> targetSdk;
  final Value<List<String>> abis;
  final Value<List<String>> permissions;
  final Value<List<String>> certificates;
  final Value<int> rowid;
  const ReleaseFilesCompanion({
    this.listingId = const Value.absent(),
    this.tag = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.publicUrl = const Value.absent(),
    this.stamp = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.size = const Value.absent(),
    this.versionCode = const Value.absent(),
    this.versionName = const Value.absent(),
    this.minSdk = const Value.absent(),
    this.targetSdk = const Value.absent(),
    this.abis = const Value.absent(),
    this.permissions = const Value.absent(),
    this.certificates = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReleaseFilesCompanion.insert({
    required String listingId,
    required String tag,
    required String name,
    required String url,
    this.publicUrl = const Value.absent(),
    required String stamp,
    required String sha256,
    required int size,
    required int versionCode,
    required String versionName,
    required int minSdk,
    required int targetSdk,
    required List<String> abis,
    required List<String> permissions,
    required List<String> certificates,
    this.rowid = const Value.absent(),
  }) : listingId = Value(listingId),
       tag = Value(tag),
       name = Value(name),
       url = Value(url),
       stamp = Value(stamp),
       sha256 = Value(sha256),
       size = Value(size),
       versionCode = Value(versionCode),
       versionName = Value(versionName),
       minSdk = Value(minSdk),
       targetSdk = Value(targetSdk),
       abis = Value(abis),
       permissions = Value(permissions),
       certificates = Value(certificates);
  static Insertable<ReleaseFile> custom({
    Expression<String>? listingId,
    Expression<String>? tag,
    Expression<String>? name,
    Expression<String>? url,
    Expression<String>? publicUrl,
    Expression<String>? stamp,
    Expression<String>? sha256,
    Expression<int>? size,
    Expression<int>? versionCode,
    Expression<String>? versionName,
    Expression<int>? minSdk,
    Expression<int>? targetSdk,
    Expression<String>? abis,
    Expression<String>? permissions,
    Expression<String>? certificates,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (listingId != null) 'listing_id': listingId,
      if (tag != null) 'tag': tag,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (publicUrl != null) 'public_url': publicUrl,
      if (stamp != null) 'stamp': stamp,
      if (sha256 != null) 'sha256': sha256,
      if (size != null) 'size': size,
      if (versionCode != null) 'version_code': versionCode,
      if (versionName != null) 'version_name': versionName,
      if (minSdk != null) 'min_sdk': minSdk,
      if (targetSdk != null) 'target_sdk': targetSdk,
      if (abis != null) 'abis': abis,
      if (permissions != null) 'permissions': permissions,
      if (certificates != null) 'certificates': certificates,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReleaseFilesCompanion copyWith({
    Value<String>? listingId,
    Value<String>? tag,
    Value<String>? name,
    Value<String>? url,
    Value<String>? publicUrl,
    Value<String>? stamp,
    Value<String>? sha256,
    Value<int>? size,
    Value<int>? versionCode,
    Value<String>? versionName,
    Value<int>? minSdk,
    Value<int>? targetSdk,
    Value<List<String>>? abis,
    Value<List<String>>? permissions,
    Value<List<String>>? certificates,
    Value<int>? rowid,
  }) {
    return ReleaseFilesCompanion(
      listingId: listingId ?? this.listingId,
      tag: tag ?? this.tag,
      name: name ?? this.name,
      url: url ?? this.url,
      publicUrl: publicUrl ?? this.publicUrl,
      stamp: stamp ?? this.stamp,
      sha256: sha256 ?? this.sha256,
      size: size ?? this.size,
      versionCode: versionCode ?? this.versionCode,
      versionName: versionName ?? this.versionName,
      minSdk: minSdk ?? this.minSdk,
      targetSdk: targetSdk ?? this.targetSdk,
      abis: abis ?? this.abis,
      permissions: permissions ?? this.permissions,
      certificates: certificates ?? this.certificates,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (listingId.present) {
      map['listing_id'] = Variable<String>(listingId.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (publicUrl.present) {
      map['public_url'] = Variable<String>(publicUrl.value);
    }
    if (stamp.present) {
      map['stamp'] = Variable<String>(stamp.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (versionCode.present) {
      map['version_code'] = Variable<int>(versionCode.value);
    }
    if (versionName.present) {
      map['version_name'] = Variable<String>(versionName.value);
    }
    if (minSdk.present) {
      map['min_sdk'] = Variable<int>(minSdk.value);
    }
    if (targetSdk.present) {
      map['target_sdk'] = Variable<int>(targetSdk.value);
    }
    if (abis.present) {
      map['abis'] = Variable<String>(
        $ReleaseFilesTable.$converterabis.toSql(abis.value),
      );
    }
    if (permissions.present) {
      map['permissions'] = Variable<String>(
        $ReleaseFilesTable.$converterpermissions.toSql(permissions.value),
      );
    }
    if (certificates.present) {
      map['certificates'] = Variable<String>(
        $ReleaseFilesTable.$convertercertificates.toSql(certificates.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReleaseFilesCompanion(')
          ..write('listingId: $listingId, ')
          ..write('tag: $tag, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('publicUrl: $publicUrl, ')
          ..write('stamp: $stamp, ')
          ..write('sha256: $sha256, ')
          ..write('size: $size, ')
          ..write('versionCode: $versionCode, ')
          ..write('versionName: $versionName, ')
          ..write('minSdk: $minSdk, ')
          ..write('targetSdk: $targetSdk, ')
          ..write('abis: $abis, ')
          ..write('permissions: $permissions, ')
          ..write('certificates: $certificates, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReportsTable extends Reports with TableInfo<$ReportsTable, Report> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listingIdMeta = const VerificationMeta(
    'listingId',
  );
  @override
  late final GeneratedColumn<String> listingId = GeneratedColumn<String>(
    'listing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES listings (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listingId,
    accountId,
    reason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reports';
  @override
  VerificationContext validateIntegrity(
    Insertable<Report> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('listing_id')) {
      context.handle(
        _listingIdMeta,
        listingId.isAcceptableOrUnknown(data['listing_id']!, _listingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listingIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {listingId, accountId},
  ];
  @override
  Report map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Report(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      listingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReportsTable createAlias(String alias) {
    return $ReportsTable(attachedDatabase, alias);
  }
}

class Report extends DataClass implements Insertable<Report> {
  final String id;
  final String listingId;
  final String accountId;
  final String reason;
  final int createdAt;
  const Report({
    required this.id,
    required this.listingId,
    required this.accountId,
    required this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['listing_id'] = Variable<String>(listingId);
    map['account_id'] = Variable<String>(accountId);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ReportsCompanion toCompanion(bool nullToAbsent) {
    return ReportsCompanion(
      id: Value(id),
      listingId: Value(listingId),
      accountId: Value(accountId),
      reason: Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory Report.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Report(
      id: serializer.fromJson<String>(json['id']),
      listingId: serializer.fromJson<String>(json['listingId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'listingId': serializer.toJson<String>(listingId),
      'accountId': serializer.toJson<String>(accountId),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  Report copyWith({
    String? id,
    String? listingId,
    String? accountId,
    String? reason,
    int? createdAt,
  }) => Report(
    id: id ?? this.id,
    listingId: listingId ?? this.listingId,
    accountId: accountId ?? this.accountId,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  Report copyWithCompanion(ReportsCompanion data) {
    return Report(
      id: data.id.present ? data.id.value : this.id,
      listingId: data.listingId.present ? data.listingId.value : this.listingId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Report(')
          ..write('id: $id, ')
          ..write('listingId: $listingId, ')
          ..write('accountId: $accountId, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, listingId, accountId, reason, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Report &&
          other.id == this.id &&
          other.listingId == this.listingId &&
          other.accountId == this.accountId &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class ReportsCompanion extends UpdateCompanion<Report> {
  final Value<String> id;
  final Value<String> listingId;
  final Value<String> accountId;
  final Value<String> reason;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ReportsCompanion({
    this.id = const Value.absent(),
    this.listingId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReportsCompanion.insert({
    required String id,
    required String listingId,
    required String accountId,
    required String reason,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       listingId = Value(listingId),
       accountId = Value(accountId),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<Report> custom({
    Expression<String>? id,
    Expression<String>? listingId,
    Expression<String>? accountId,
    Expression<String>? reason,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listingId != null) 'listing_id': listingId,
      if (accountId != null) 'account_id': accountId,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReportsCompanion copyWith({
    Value<String>? id,
    Value<String>? listingId,
    Value<String>? accountId,
    Value<String>? reason,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ReportsCompanion(
      id: id ?? this.id,
      listingId: listingId ?? this.listingId,
      accountId: accountId ?? this.accountId,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (listingId.present) {
      map['listing_id'] = Variable<String>(listingId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportsCompanion(')
          ..write('id: $id, ')
          ..write('listingId: $listingId, ')
          ..write('accountId: $accountId, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GrantsTable extends Grants with TableInfo<$GrantsTable, Grant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _listingIdMeta = const VerificationMeta(
    'listingId',
  );
  @override
  late final GeneratedColumn<String> listingId = GeneratedColumn<String>(
    'listing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES listings (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [listingId, accountId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grants';
  @override
  VerificationContext validateIntegrity(
    Insertable<Grant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('listing_id')) {
      context.handle(
        _listingIdMeta,
        listingId.isAcceptableOrUnknown(data['listing_id']!, _listingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listingIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {listingId, accountId};
  @override
  Grant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Grant(
      listingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
    );
  }

  @override
  $GrantsTable createAlias(String alias) {
    return $GrantsTable(attachedDatabase, alias);
  }
}

class Grant extends DataClass implements Insertable<Grant> {
  final String listingId;
  final String accountId;
  const Grant({required this.listingId, required this.accountId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['listing_id'] = Variable<String>(listingId);
    map['account_id'] = Variable<String>(accountId);
    return map;
  }

  GrantsCompanion toCompanion(bool nullToAbsent) {
    return GrantsCompanion(
      listingId: Value(listingId),
      accountId: Value(accountId),
    );
  }

  factory Grant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Grant(
      listingId: serializer.fromJson<String>(json['listingId']),
      accountId: serializer.fromJson<String>(json['accountId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'listingId': serializer.toJson<String>(listingId),
      'accountId': serializer.toJson<String>(accountId),
    };
  }

  Grant copyWith({String? listingId, String? accountId}) => Grant(
    listingId: listingId ?? this.listingId,
    accountId: accountId ?? this.accountId,
  );
  Grant copyWithCompanion(GrantsCompanion data) {
    return Grant(
      listingId: data.listingId.present ? data.listingId.value : this.listingId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Grant(')
          ..write('listingId: $listingId, ')
          ..write('accountId: $accountId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(listingId, accountId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Grant &&
          other.listingId == this.listingId &&
          other.accountId == this.accountId);
}

class GrantsCompanion extends UpdateCompanion<Grant> {
  final Value<String> listingId;
  final Value<String> accountId;
  final Value<int> rowid;
  const GrantsCompanion({
    this.listingId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrantsCompanion.insert({
    required String listingId,
    required String accountId,
    this.rowid = const Value.absent(),
  }) : listingId = Value(listingId),
       accountId = Value(accountId);
  static Insertable<Grant> custom({
    Expression<String>? listingId,
    Expression<String>? accountId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (listingId != null) 'listing_id': listingId,
      if (accountId != null) 'account_id': accountId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrantsCompanion copyWith({
    Value<String>? listingId,
    Value<String>? accountId,
    Value<int>? rowid,
  }) {
    return GrantsCompanion(
      listingId: listingId ?? this.listingId,
      accountId: accountId ?? this.accountId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (listingId.present) {
      map['listing_id'] = Variable<String>(listingId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrantsCompanion(')
          ..write('listingId: $listingId, ')
          ..write('accountId: $accountId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _preferencesMeta = const VerificationMeta(
    'preferences',
  );
  @override
  late final GeneratedColumn<String> preferences = GeneratedColumn<String>(
    'preferences',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _saveAppsMeta = const VerificationMeta(
    'saveApps',
  );
  @override
  late final GeneratedColumn<bool> saveApps = GeneratedColumn<bool>(
    'save_apps',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("save_apps" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> apps =
      GeneratedColumn<String>(
        'apps',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($ProfilesTable.$converterapps);
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    preferences,
    saveApps,
    apps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('preferences')) {
      context.handle(
        _preferencesMeta,
        preferences.isAcceptableOrUnknown(
          data['preferences']!,
          _preferencesMeta,
        ),
      );
    }
    if (data.containsKey('save_apps')) {
      context.handle(
        _saveAppsMeta,
        saveApps.isAcceptableOrUnknown(data['save_apps']!, _saveAppsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      preferences: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferences'],
      )!,
      saveApps: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}save_apps'],
      )!,
      apps: $ProfilesTable.$converterapps.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}apps'],
        )!,
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterapps =
      const StringList();
}

class Profile extends DataClass implements Insertable<Profile> {
  final String accountId;
  final String preferences;
  final bool saveApps;
  final List<String> apps;
  const Profile({
    required this.accountId,
    required this.preferences,
    required this.saveApps,
    required this.apps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['preferences'] = Variable<String>(preferences);
    map['save_apps'] = Variable<bool>(saveApps);
    {
      map['apps'] = Variable<String>($ProfilesTable.$converterapps.toSql(apps));
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      accountId: Value(accountId),
      preferences: Value(preferences),
      saveApps: Value(saveApps),
      apps: Value(apps),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      accountId: serializer.fromJson<String>(json['accountId']),
      preferences: serializer.fromJson<String>(json['preferences']),
      saveApps: serializer.fromJson<bool>(json['saveApps']),
      apps: serializer.fromJson<List<String>>(json['apps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'preferences': serializer.toJson<String>(preferences),
      'saveApps': serializer.toJson<bool>(saveApps),
      'apps': serializer.toJson<List<String>>(apps),
    };
  }

  Profile copyWith({
    String? accountId,
    String? preferences,
    bool? saveApps,
    List<String>? apps,
  }) => Profile(
    accountId: accountId ?? this.accountId,
    preferences: preferences ?? this.preferences,
    saveApps: saveApps ?? this.saveApps,
    apps: apps ?? this.apps,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      preferences: data.preferences.present
          ? data.preferences.value
          : this.preferences,
      saveApps: data.saveApps.present ? data.saveApps.value : this.saveApps,
      apps: data.apps.present ? data.apps.value : this.apps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('accountId: $accountId, ')
          ..write('preferences: $preferences, ')
          ..write('saveApps: $saveApps, ')
          ..write('apps: $apps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, preferences, saveApps, apps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.accountId == this.accountId &&
          other.preferences == this.preferences &&
          other.saveApps == this.saveApps &&
          other.apps == this.apps);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> accountId;
  final Value<String> preferences;
  final Value<bool> saveApps;
  final Value<List<String>> apps;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.accountId = const Value.absent(),
    this.preferences = const Value.absent(),
    this.saveApps = const Value.absent(),
    this.apps = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String accountId,
    this.preferences = const Value.absent(),
    this.saveApps = const Value.absent(),
    this.apps = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId);
  static Insertable<Profile> custom({
    Expression<String>? accountId,
    Expression<String>? preferences,
    Expression<bool>? saveApps,
    Expression<String>? apps,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (preferences != null) 'preferences': preferences,
      if (saveApps != null) 'save_apps': saveApps,
      if (apps != null) 'apps': apps,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? accountId,
    Value<String>? preferences,
    Value<bool>? saveApps,
    Value<List<String>>? apps,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      accountId: accountId ?? this.accountId,
      preferences: preferences ?? this.preferences,
      saveApps: saveApps ?? this.saveApps,
      apps: apps ?? this.apps,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (preferences.present) {
      map['preferences'] = Variable<String>(preferences.value);
    }
    if (saveApps.present) {
      map['save_apps'] = Variable<bool>(saveApps.value);
    }
    if (apps.present) {
      map['apps'] = Variable<String>(
        $ProfilesTable.$converterapps.toSql(apps.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('accountId: $accountId, ')
          ..write('preferences: $preferences, ')
          ..write('saveApps: $saveApps, ')
          ..write('apps: $apps, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Database extends GeneratedDatabase {
  _$Database(QueryExecutor e) : super(e);
  $DatabaseManager get managers => $DatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $SignInMethodsTable signInMethods = $SignInMethodsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $InvitesTable invites = $InvitesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ProvidersTable providers = $ProvidersTable(this);
  late final $SuggestionsTable suggestions = $SuggestionsTable(this);
  late final $RepositoriesTable repositories = $RepositoriesTable(this);
  late final $ListingsTable listings = $ListingsTable(this);
  late final $ReleasesTable releases = $ReleasesTable(this);
  late final $ReleaseFilesTable releaseFiles = $ReleaseFilesTable(this);
  late final $ReportsTable reports = $ReportsTable(this);
  late final $GrantsTable grants = $GrantsTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    signInMethods,
    sessions,
    invites,
    settings,
    providers,
    suggestions,
    repositories,
    listings,
    releases,
    releaseFiles,
    reports,
    grants,
    profiles,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sign_in_methods', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('suggestions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'repositories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('listings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'listings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('releases', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'listings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reports', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reports', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'listings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grants', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grants', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('profiles', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String username,
  required String role,
  required int createdAt,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> username,
  Value<String> role,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$Database, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SignInMethodsTable, List<SignInMethod>>
  _signInMethodsRefsTable(_$Database db) => MultiTypedResultKey.fromTable(
    db.signInMethods,
    aliasName: 'accounts__id__sign_in_methods__account_id',
  );

  $$SignInMethodsTableProcessedTableManager get signInMethodsRefs {
    final manager = $$SignInMethodsTableTableManager(
      $_db,
      $_db.signInMethods,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_signInMethodsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'accounts__id__sessions__account_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SuggestionsTable, List<Suggestion>>
  _suggestionsRefsTable(_$Database db) => MultiTypedResultKey.fromTable(
    db.suggestions,
    aliasName: 'accounts__id__suggestions__account_id',
  );

  $$SuggestionsTableProcessedTableManager get suggestionsRefs {
    final manager = $$SuggestionsTableTableManager(
      $_db,
      $_db.suggestions,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_suggestionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReportsTable, List<Report>> _reportsRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.reports,
    aliasName: 'accounts__id__reports__account_id',
  );

  $$ReportsTableProcessedTableManager get reportsRefs {
    final manager = $$ReportsTableTableManager(
      $_db,
      $_db.reports,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reportsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GrantsTable, List<Grant>> _grantsRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.grants,
    aliasName: 'accounts__id__grants__account_id',
  );

  $$GrantsTableProcessedTableManager get grantsRefs {
    final manager = $$GrantsTableTableManager(
      $_db,
      $_db.grants,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_grantsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProfilesTable, List<Profile>> _profilesRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.profiles,
    aliasName: 'accounts__id__profiles__account_id',
  );

  $$ProfilesTableProcessedTableManager get profilesRefs {
    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_profilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$Database, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> signInMethodsRefs(
    Expression<bool> Function($$SignInMethodsTableFilterComposer f) f,
  ) {
    final $$SignInMethodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.signInMethods,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignInMethodsTableFilterComposer(
            $db: $db,
            $table: $db.signInMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> suggestionsRefs(
    Expression<bool> Function($$SuggestionsTableFilterComposer f) f,
  ) {
    final $$SuggestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableFilterComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reportsRefs(
    Expression<bool> Function($$ReportsTableFilterComposer f) f,
  ) {
    final $$ReportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reports,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReportsTableFilterComposer(
            $db: $db,
            $table: $db.reports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> grantsRefs(
    Expression<bool> Function($$GrantsTableFilterComposer f) f,
  ) {
    final $$GrantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grants,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrantsTableFilterComposer(
            $db: $db,
            $table: $db.grants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> profilesRefs(
    Expression<bool> Function($$ProfilesTableFilterComposer f) f,
  ) {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$Database, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$Database, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> signInMethodsRefs<T extends Object>(
    Expression<T> Function($$SignInMethodsTableAnnotationComposer a) f,
  ) {
    final $$SignInMethodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.signInMethods,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SignInMethodsTableAnnotationComposer(
            $db: $db,
            $table: $db.signInMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> suggestionsRefs<T extends Object>(
    Expression<T> Function($$SuggestionsTableAnnotationComposer a) f,
  ) {
    final $$SuggestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reportsRefs<T extends Object>(
    Expression<T> Function($$ReportsTableAnnotationComposer a) f,
  ) {
    final $$ReportsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reports,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReportsTableAnnotationComposer(
            $db: $db,
            $table: $db.reports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> grantsRefs<T extends Object>(
    Expression<T> Function($$GrantsTableAnnotationComposer a) f,
  ) {
    final $$GrantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grants,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrantsTableAnnotationComposer(
            $db: $db,
            $table: $db.grants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> profilesRefs<T extends Object>(
    Expression<T> Function($$ProfilesTableAnnotationComposer a) f,
  ) {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({
            bool signInMethodsRefs,
            bool sessionsRefs,
            bool suggestionsRefs,
            bool reportsRefs,
            bool grantsRefs,
            bool profilesRefs,
          })
        > {
  $$AccountsTableTableManager(_$Database db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                username: username,
                role: role,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String username,
                required String role,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                username: username,
                role: role,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                signInMethodsRefs = false,
                sessionsRefs = false,
                suggestionsRefs = false,
                reportsRefs = false,
                grantsRefs = false,
                profilesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (signInMethodsRefs) db.signInMethods,
                    if (sessionsRefs) db.sessions,
                    if (suggestionsRefs) db.suggestions,
                    if (reportsRefs) db.reports,
                    if (grantsRefs) db.grants,
                    if (profilesRefs) db.profiles,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (signInMethodsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          SignInMethod,
                          $SignInMethodsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._signInMethodsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).signInMethodsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Session,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (suggestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Suggestion,
                          $SuggestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._suggestionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).suggestionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (reportsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Report,
                          $ReportsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._reportsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).reportsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (grantsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Grant,
                          $GrantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._grantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).grantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (profilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Profile,
                          $ProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._profilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).profilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({
        bool signInMethodsRefs,
        bool sessionsRefs,
        bool suggestionsRefs,
        bool reportsRefs,
        bool grantsRefs,
        bool profilesRefs,
      })
    >;
typedef $$SignInMethodsTableCreateCompanionBuilder =
    SignInMethodsCompanion Function({
      required String accountId,
      required String kind,
      required String secret,
      Value<int> rowid,
    });
typedef $$SignInMethodsTableUpdateCompanionBuilder =
    SignInMethodsCompanion Function({
      Value<String> accountId,
      Value<String> kind,
      Value<String> secret,
      Value<int> rowid,
    });

final class $$SignInMethodsTableReferences
    extends BaseReferences<_$Database, $SignInMethodsTable, SignInMethod> {
  $$SignInMethodsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$Database db) =>
      db.accounts.createAlias('sign_in_methods__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SignInMethodsTableFilterComposer
    extends Composer<_$Database, $SignInMethodsTable> {
  $$SignInMethodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secret => $composableBuilder(
    column: $table.secret,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SignInMethodsTableOrderingComposer
    extends Composer<_$Database, $SignInMethodsTable> {
  $$SignInMethodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secret => $composableBuilder(
    column: $table.secret,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SignInMethodsTableAnnotationComposer
    extends Composer<_$Database, $SignInMethodsTable> {
  $$SignInMethodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get secret =>
      $composableBuilder(column: $table.secret, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SignInMethodsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $SignInMethodsTable,
          SignInMethod,
          $$SignInMethodsTableFilterComposer,
          $$SignInMethodsTableOrderingComposer,
          $$SignInMethodsTableAnnotationComposer,
          $$SignInMethodsTableCreateCompanionBuilder,
          $$SignInMethodsTableUpdateCompanionBuilder,
          (SignInMethod, $$SignInMethodsTableReferences),
          SignInMethod,
          PrefetchHooks Function({bool accountId})
        > {
  $$SignInMethodsTableTableManager(_$Database db, $SignInMethodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignInMethodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignInMethodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignInMethodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> secret = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignInMethodsCompanion(
                accountId: accountId,
                kind: kind,
                secret: secret,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String kind,
                required String secret,
                Value<int> rowid = const Value.absent(),
              }) => SignInMethodsCompanion.insert(
                accountId: accountId,
                kind: kind,
                secret: secret,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignInMethodsTable, SignInMethod>(table),
                  $$SignInMethodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$SignInMethodsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$SignInMethodsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SignInMethodsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $SignInMethodsTable,
      SignInMethod,
      $$SignInMethodsTableFilterComposer,
      $$SignInMethodsTableOrderingComposer,
      $$SignInMethodsTableAnnotationComposer,
      $$SignInMethodsTableCreateCompanionBuilder,
      $$SignInMethodsTableUpdateCompanionBuilder,
      (SignInMethod, $$SignInMethodsTableReferences),
      SignInMethod,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  required String id,
  required String accountId,
  required String tokenHash,
  required String client,
  required int createdAt,
  required int lastUsedAt,
  Value<int> rowid,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<String> id,
  Value<String> accountId,
  Value<String> tokenHash,
  Value<String> client,
  Value<int> createdAt,
  Value<int> lastUsedAt,
  Value<int> rowid,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$Database, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$Database db) =>
      db.accounts.createAlias('sessions__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$Database, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get client => $composableBuilder(
    column: $table.client,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$Database, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get client => $composableBuilder(
    column: $table.client,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$Database, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tokenHash =>
      $composableBuilder(column: $table.tokenHash, builder: (column) => column);

  GeneratedColumn<String> get client =>
      $composableBuilder(column: $table.client, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({bool accountId})
        > {
  $$SessionsTableTableManager(_$Database db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> tokenHash = const Value.absent(),
                Value<String> client = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                accountId: accountId,
                tokenHash: tokenHash,
                client: client,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String tokenHash,
                required String client,
                required int createdAt,
                required int lastUsedAt,
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                accountId: accountId,
                tokenHash: tokenHash,
                client: client,
                createdAt: createdAt,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$SessionsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$SessionsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$InvitesTableCreateCompanionBuilder = InvitesCompanion Function({
  required String codeHash,
  required int expiresAt,
  Value<int> rowid,
});
typedef $$InvitesTableUpdateCompanionBuilder = InvitesCompanion Function({
  Value<String> codeHash,
  Value<int> expiresAt,
  Value<int> rowid,
});

class $$InvitesTableFilterComposer extends Composer<_$Database, $InvitesTable> {
  $$InvitesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get codeHash => $composableBuilder(
    column: $table.codeHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvitesTableOrderingComposer
    extends Composer<_$Database, $InvitesTable> {
  $$InvitesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get codeHash => $composableBuilder(
    column: $table.codeHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvitesTableAnnotationComposer
    extends Composer<_$Database, $InvitesTable> {
  $$InvitesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get codeHash =>
      $composableBuilder(column: $table.codeHash, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$InvitesTableTableManager
    extends
        RootTableManager<
          _$Database,
          $InvitesTable,
          Invite,
          $$InvitesTableFilterComposer,
          $$InvitesTableOrderingComposer,
          $$InvitesTableAnnotationComposer,
          $$InvitesTableCreateCompanionBuilder,
          $$InvitesTableUpdateCompanionBuilder,
          (Invite, BaseReferences<_$Database, $InvitesTable, Invite>),
          Invite,
          PrefetchHooks Function()
        > {
  $$InvitesTableTableManager(_$Database db, $InvitesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvitesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvitesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvitesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> codeHash = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvitesCompanion(
                codeHash: codeHash,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String codeHash,
                required int expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => InvitesCompanion.insert(
                codeHash: codeHash,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvitesTable, Invite>(table),
                  BaseReferences<_$Database, $InvitesTable, Invite>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvitesTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $InvitesTable,
      Invite,
      $$InvitesTableFilterComposer,
      $$InvitesTableOrderingComposer,
      $$InvitesTableAnnotationComposer,
      $$InvitesTableCreateCompanionBuilder,
      $$InvitesTableUpdateCompanionBuilder,
      (Invite, BaseReferences<_$Database, $InvitesTable, Invite>),
      Invite,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$Database, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$Database, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$Database, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$Database, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$Database db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$Database, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$Database, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$ProvidersTableCreateCompanionBuilder = ProvidersCompanion Function({
  required String id,
  required String kind,
  required String url,
  Value<String?> token,
  Value<int> rowid,
});
typedef $$ProvidersTableUpdateCompanionBuilder = ProvidersCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> url,
  Value<String?> token,
  Value<int> rowid,
});

final class $$ProvidersTableReferences
    extends BaseReferences<_$Database, $ProvidersTable, Provider> {
  $$ProvidersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RepositoriesTable, List<Repository>>
  _repositoriesRefsTable(_$Database db) => MultiTypedResultKey.fromTable(
    db.repositories,
    aliasName: 'providers__id__repositories__provider_id',
  );

  $$RepositoriesTableProcessedTableManager get repositoriesRefs {
    final manager = $$RepositoriesTableTableManager(
      $_db,
      $_db.repositories,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_repositoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProvidersTableFilterComposer
    extends Composer<_$Database, $ProvidersTable> {
  $$ProvidersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> repositoriesRefs(
    Expression<bool> Function($$RepositoriesTableFilterComposer f) f,
  ) {
    final $$RepositoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repositories,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepositoriesTableFilterComposer(
            $db: $db,
            $table: $db.repositories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProvidersTableOrderingComposer
    extends Composer<_$Database, $ProvidersTable> {
  $$ProvidersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProvidersTableAnnotationComposer
    extends Composer<_$Database, $ProvidersTable> {
  $$ProvidersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  Expression<T> repositoriesRefs<T extends Object>(
    Expression<T> Function($$RepositoriesTableAnnotationComposer a) f,
  ) {
    final $$RepositoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repositories,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepositoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.repositories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProvidersTableTableManager
    extends
        RootTableManager<
          _$Database,
          $ProvidersTable,
          Provider,
          $$ProvidersTableFilterComposer,
          $$ProvidersTableOrderingComposer,
          $$ProvidersTableAnnotationComposer,
          $$ProvidersTableCreateCompanionBuilder,
          $$ProvidersTableUpdateCompanionBuilder,
          (Provider, $$ProvidersTableReferences),
          Provider,
          PrefetchHooks Function({bool repositoriesRefs})
        > {
  $$ProvidersTableTableManager(_$Database db, $ProvidersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProvidersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProvidersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProvidersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> token = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProvidersCompanion(
                id: id,
                kind: kind,
                url: url,
                token: token,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String url,
                Value<String?> token = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProvidersCompanion.insert(
                id: id,
                kind: kind,
                url: url,
                token: token,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProvidersTable, Provider>(table),
                  $$ProvidersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({repositoriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (repositoriesRefs) db.repositories],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (repositoriesRefs)
                    await $_getPrefetchedDataByColumns<
                      Provider,
                      $ProvidersTable,
                      Repository,
                      $RepositoriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProvidersTableReferences
                          ._repositoriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProvidersTableReferences(
                            db,
                            table,
                            p0,
                          ).repositoriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'provider_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProvidersTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $ProvidersTable,
      Provider,
      $$ProvidersTableFilterComposer,
      $$ProvidersTableOrderingComposer,
      $$ProvidersTableAnnotationComposer,
      $$ProvidersTableCreateCompanionBuilder,
      $$ProvidersTableUpdateCompanionBuilder,
      (Provider, $$ProvidersTableReferences),
      Provider,
      PrefetchHooks Function({bool repositoriesRefs})
    >;
typedef $$SuggestionsTableCreateCompanionBuilder =
    SuggestionsCompanion Function({
      required String id,
      required String url,
      Value<String?> accountId,
      required String status,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$SuggestionsTableUpdateCompanionBuilder =
    SuggestionsCompanion Function({
      Value<String> id,
      Value<String> url,
      Value<String?> accountId,
      Value<String> status,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$SuggestionsTableReferences
    extends BaseReferences<_$Database, $SuggestionsTable, Suggestion> {
  $$SuggestionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$Database db) =>
      db.accounts.createAlias('suggestions__account_id__accounts__id');

  $$AccountsTableProcessedTableManager? get accountId {
    final $_column = $_itemColumn<String>('account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SuggestionsTableFilterComposer
    extends Composer<_$Database, $SuggestionsTable> {
  $$SuggestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuggestionsTableOrderingComposer
    extends Composer<_$Database, $SuggestionsTable> {
  $$SuggestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuggestionsTableAnnotationComposer
    extends Composer<_$Database, $SuggestionsTable> {
  $$SuggestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuggestionsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $SuggestionsTable,
          Suggestion,
          $$SuggestionsTableFilterComposer,
          $$SuggestionsTableOrderingComposer,
          $$SuggestionsTableAnnotationComposer,
          $$SuggestionsTableCreateCompanionBuilder,
          $$SuggestionsTableUpdateCompanionBuilder,
          (Suggestion, $$SuggestionsTableReferences),
          Suggestion,
          PrefetchHooks Function({bool accountId})
        > {
  $$SuggestionsTableTableManager(_$Database db, $SuggestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuggestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuggestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuggestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestionsCompanion(
                id: id,
                url: url,
                accountId: accountId,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String url,
                Value<String?> accountId = const Value.absent(),
                required String status,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SuggestionsCompanion.insert(
                id: id,
                url: url,
                accountId: accountId,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuggestionsTable, Suggestion>(table),
                  $$SuggestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$SuggestionsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$SuggestionsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SuggestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $SuggestionsTable,
      Suggestion,
      $$SuggestionsTableFilterComposer,
      $$SuggestionsTableOrderingComposer,
      $$SuggestionsTableAnnotationComposer,
      $$SuggestionsTableCreateCompanionBuilder,
      $$SuggestionsTableUpdateCompanionBuilder,
      (Suggestion, $$SuggestionsTableReferences),
      Suggestion,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$RepositoriesTableCreateCompanionBuilder =
    RepositoriesCompanion Function({
      required String id,
      required String providerId,
      required String path,
      required bool private,
      Value<String?> etag,
      Value<int?> lastCheckedAt,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$RepositoriesTableUpdateCompanionBuilder =
    RepositoriesCompanion Function({
      Value<String> id,
      Value<String> providerId,
      Value<String> path,
      Value<bool> private,
      Value<String?> etag,
      Value<int?> lastCheckedAt,
      Value<String?> lastError,
      Value<int> rowid,
    });

final class $$RepositoriesTableReferences
    extends BaseReferences<_$Database, $RepositoriesTable, Repository> {
  $$RepositoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProvidersTable _providerIdTable(_$Database db) =>
      db.providers.createAlias('repositories__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager get providerId {
    final $_column = $_itemColumn<String>('provider_id')!;

    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ListingsTable, List<Listing>> _listingsRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.listings,
    aliasName: 'repositories__id__listings__repository_id',
  );

  $$ListingsTableProcessedTableManager get listingsRefs {
    final manager = $$ListingsTableTableManager(
      $_db,
      $_db.listings,
    ).filter((f) => f.repositoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_listingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RepositoriesTableFilterComposer
    extends Composer<_$Database, $RepositoriesTable> {
  $$RepositoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get private => $composableBuilder(
    column: $table.private,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> listingsRefs(
    Expression<bool> Function($$ListingsTableFilterComposer f) f,
  ) {
    final $$ListingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.repositoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableFilterComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepositoriesTableOrderingComposer
    extends Composer<_$Database, $RepositoriesTable> {
  $$RepositoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get private => $composableBuilder(
    column: $table.private,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepositoriesTableAnnotationComposer
    extends Composer<_$Database, $RepositoriesTable> {
  $$RepositoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<bool> get private =>
      $composableBuilder(column: $table.private, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<int> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> listingsRefs<T extends Object>(
    Expression<T> Function($$ListingsTableAnnotationComposer a) f,
  ) {
    final $$ListingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.repositoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableAnnotationComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepositoriesTableTableManager
    extends
        RootTableManager<
          _$Database,
          $RepositoriesTable,
          Repository,
          $$RepositoriesTableFilterComposer,
          $$RepositoriesTableOrderingComposer,
          $$RepositoriesTableAnnotationComposer,
          $$RepositoriesTableCreateCompanionBuilder,
          $$RepositoriesTableUpdateCompanionBuilder,
          (Repository, $$RepositoriesTableReferences),
          Repository,
          PrefetchHooks Function({bool providerId, bool listingsRefs})
        > {
  $$RepositoriesTableTableManager(_$Database db, $RepositoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepositoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepositoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepositoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<bool> private = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<int?> lastCheckedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepositoriesCompanion(
                id: id,
                providerId: providerId,
                path: path,
                private: private,
                etag: etag,
                lastCheckedAt: lastCheckedAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String providerId,
                required String path,
                required bool private,
                Value<String?> etag = const Value.absent(),
                Value<int?> lastCheckedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepositoriesCompanion.insert(
                id: id,
                providerId: providerId,
                path: path,
                private: private,
                etag: etag,
                lastCheckedAt: lastCheckedAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepositoriesTable, Repository>(table),
                  $$RepositoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({providerId = false, listingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (listingsRefs) db.listings],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (providerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.providerId,
                        referencedTable: $$RepositoriesTableReferences
                            ._providerIdTable(db),
                        referencedColumn: $$RepositoriesTableReferences
                            ._providerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (listingsRefs)
                    await $_getPrefetchedDataByColumns<
                      Repository,
                      $RepositoriesTable,
                      Listing,
                      $ListingsTable
                    >(
                      currentTable: table,
                      referencedTable: $$RepositoriesTableReferences
                          ._listingsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RepositoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).listingsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'repository_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RepositoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $RepositoriesTable,
      Repository,
      $$RepositoriesTableFilterComposer,
      $$RepositoriesTableOrderingComposer,
      $$RepositoriesTableAnnotationComposer,
      $$RepositoriesTableCreateCompanionBuilder,
      $$RepositoriesTableUpdateCompanionBuilder,
      (Repository, $$RepositoriesTableReferences),
      Repository,
      PrefetchHooks Function({bool providerId, bool listingsRefs})
    >;
typedef $$ListingsTableCreateCompanionBuilder = ListingsCompanion Function({
  required String id,
  required String repositoryId,
  Value<String?> appId,
  required List<String> certificates,
  Value<String?> filePattern,
  Value<String?> liveUrl,
  required String name,
  required String summary,
  required String description,
  required String category,
  Value<String?> iconUrl,
  required List<String> screenshots,
  required List<String> edited,
  required int createdAt,
  Value<String?> unsafeReason,
  Value<int?> unsafeSince,
  Value<int> rowid,
});
typedef $$ListingsTableUpdateCompanionBuilder = ListingsCompanion Function({
  Value<String> id,
  Value<String> repositoryId,
  Value<String?> appId,
  Value<List<String>> certificates,
  Value<String?> filePattern,
  Value<String?> liveUrl,
  Value<String> name,
  Value<String> summary,
  Value<String> description,
  Value<String> category,
  Value<String?> iconUrl,
  Value<List<String>> screenshots,
  Value<List<String>> edited,
  Value<int> createdAt,
  Value<String?> unsafeReason,
  Value<int?> unsafeSince,
  Value<int> rowid,
});

final class $$ListingsTableReferences
    extends BaseReferences<_$Database, $ListingsTable, Listing> {
  $$ListingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RepositoriesTable _repositoryIdTable(_$Database db) =>
      db.repositories.createAlias('listings__repository_id__repositories__id');

  $$RepositoriesTableProcessedTableManager get repositoryId {
    final $_column = $_itemColumn<String>('repository_id')!;

    final manager = $$RepositoriesTableTableManager(
      $_db,
      $_db.repositories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_repositoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReleasesTable, List<Release>> _releasesRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.releases,
    aliasName: 'listings__id__releases__listing_id',
  );

  $$ReleasesTableProcessedTableManager get releasesRefs {
    final manager = $$ReleasesTableTableManager(
      $_db,
      $_db.releases,
    ).filter((f) => f.listingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_releasesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReportsTable, List<Report>> _reportsRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.reports,
    aliasName: 'listings__id__reports__listing_id',
  );

  $$ReportsTableProcessedTableManager get reportsRefs {
    final manager = $$ReportsTableTableManager(
      $_db,
      $_db.reports,
    ).filter((f) => f.listingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reportsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GrantsTable, List<Grant>> _grantsRefsTable(
    _$Database db,
  ) => MultiTypedResultKey.fromTable(
    db.grants,
    aliasName: 'listings__id__grants__listing_id',
  );

  $$GrantsTableProcessedTableManager get grantsRefs {
    final manager = $$GrantsTableTableManager(
      $_db,
      $_db.grants,
    ).filter((f) => f.listingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_grantsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ListingsTableFilterComposer
    extends Composer<_$Database, $ListingsTable> {
  $$ListingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appId => $composableBuilder(
    column: $table.appId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get certificates => $composableBuilder(
    column: $table.certificates,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get filePattern => $composableBuilder(
    column: $table.filePattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get liveUrl => $composableBuilder(
    column: $table.liveUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconUrl => $composableBuilder(
    column: $table.iconUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get screenshots => $composableBuilder(
    column: $table.screenshots,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get edited => $composableBuilder(
    column: $table.edited,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unsafeReason => $composableBuilder(
    column: $table.unsafeReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unsafeSince => $composableBuilder(
    column: $table.unsafeSince,
    builder: (column) => ColumnFilters(column),
  );

  $$RepositoriesTableFilterComposer get repositoryId {
    final $$RepositoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repositoryId,
      referencedTable: $db.repositories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepositoriesTableFilterComposer(
            $db: $db,
            $table: $db.repositories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> releasesRefs(
    Expression<bool> Function($$ReleasesTableFilterComposer f) f,
  ) {
    final $$ReleasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.releases,
      getReferencedColumn: (t) => t.listingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReleasesTableFilterComposer(
            $db: $db,
            $table: $db.releases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reportsRefs(
    Expression<bool> Function($$ReportsTableFilterComposer f) f,
  ) {
    final $$ReportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reports,
      getReferencedColumn: (t) => t.listingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReportsTableFilterComposer(
            $db: $db,
            $table: $db.reports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> grantsRefs(
    Expression<bool> Function($$GrantsTableFilterComposer f) f,
  ) {
    final $$GrantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grants,
      getReferencedColumn: (t) => t.listingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrantsTableFilterComposer(
            $db: $db,
            $table: $db.grants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListingsTableOrderingComposer
    extends Composer<_$Database, $ListingsTable> {
  $$ListingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appId => $composableBuilder(
    column: $table.appId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get certificates => $composableBuilder(
    column: $table.certificates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePattern => $composableBuilder(
    column: $table.filePattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get liveUrl => $composableBuilder(
    column: $table.liveUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconUrl => $composableBuilder(
    column: $table.iconUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get screenshots => $composableBuilder(
    column: $table.screenshots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get edited => $composableBuilder(
    column: $table.edited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unsafeReason => $composableBuilder(
    column: $table.unsafeReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unsafeSince => $composableBuilder(
    column: $table.unsafeSince,
    builder: (column) => ColumnOrderings(column),
  );

  $$RepositoriesTableOrderingComposer get repositoryId {
    final $$RepositoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repositoryId,
      referencedTable: $db.repositories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepositoriesTableOrderingComposer(
            $db: $db,
            $table: $db.repositories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListingsTableAnnotationComposer
    extends Composer<_$Database, $ListingsTable> {
  $$ListingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get appId =>
      $composableBuilder(column: $table.appId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get certificates =>
      $composableBuilder(
        column: $table.certificates,
        builder: (column) => column,
      );

  GeneratedColumn<String> get filePattern => $composableBuilder(
    column: $table.filePattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get liveUrl =>
      $composableBuilder(column: $table.liveUrl, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get iconUrl =>
      $composableBuilder(column: $table.iconUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get screenshots =>
      $composableBuilder(
        column: $table.screenshots,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get edited =>
      $composableBuilder(column: $table.edited, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get unsafeReason => $composableBuilder(
    column: $table.unsafeReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unsafeSince => $composableBuilder(
    column: $table.unsafeSince,
    builder: (column) => column,
  );

  $$RepositoriesTableAnnotationComposer get repositoryId {
    final $$RepositoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repositoryId,
      referencedTable: $db.repositories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepositoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.repositories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> releasesRefs<T extends Object>(
    Expression<T> Function($$ReleasesTableAnnotationComposer a) f,
  ) {
    final $$ReleasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.releases,
      getReferencedColumn: (t) => t.listingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReleasesTableAnnotationComposer(
            $db: $db,
            $table: $db.releases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reportsRefs<T extends Object>(
    Expression<T> Function($$ReportsTableAnnotationComposer a) f,
  ) {
    final $$ReportsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reports,
      getReferencedColumn: (t) => t.listingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReportsTableAnnotationComposer(
            $db: $db,
            $table: $db.reports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> grantsRefs<T extends Object>(
    Expression<T> Function($$GrantsTableAnnotationComposer a) f,
  ) {
    final $$GrantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grants,
      getReferencedColumn: (t) => t.listingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrantsTableAnnotationComposer(
            $db: $db,
            $table: $db.grants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListingsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $ListingsTable,
          Listing,
          $$ListingsTableFilterComposer,
          $$ListingsTableOrderingComposer,
          $$ListingsTableAnnotationComposer,
          $$ListingsTableCreateCompanionBuilder,
          $$ListingsTableUpdateCompanionBuilder,
          (Listing, $$ListingsTableReferences),
          Listing,
          PrefetchHooks Function({
            bool repositoryId,
            bool releasesRefs,
            bool reportsRefs,
            bool grantsRefs,
          })
        > {
  $$ListingsTableTableManager(_$Database db, $ListingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> repositoryId = const Value.absent(),
                Value<String?> appId = const Value.absent(),
                Value<List<String>> certificates = const Value.absent(),
                Value<String?> filePattern = const Value.absent(),
                Value<String?> liveUrl = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> iconUrl = const Value.absent(),
                Value<List<String>> screenshots = const Value.absent(),
                Value<List<String>> edited = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> unsafeReason = const Value.absent(),
                Value<int?> unsafeSince = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListingsCompanion(
                id: id,
                repositoryId: repositoryId,
                appId: appId,
                certificates: certificates,
                filePattern: filePattern,
                liveUrl: liveUrl,
                name: name,
                summary: summary,
                description: description,
                category: category,
                iconUrl: iconUrl,
                screenshots: screenshots,
                edited: edited,
                createdAt: createdAt,
                unsafeReason: unsafeReason,
                unsafeSince: unsafeSince,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String repositoryId,
                Value<String?> appId = const Value.absent(),
                required List<String> certificates,
                Value<String?> filePattern = const Value.absent(),
                Value<String?> liveUrl = const Value.absent(),
                required String name,
                required String summary,
                required String description,
                required String category,
                Value<String?> iconUrl = const Value.absent(),
                required List<String> screenshots,
                required List<String> edited,
                required int createdAt,
                Value<String?> unsafeReason = const Value.absent(),
                Value<int?> unsafeSince = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListingsCompanion.insert(
                id: id,
                repositoryId: repositoryId,
                appId: appId,
                certificates: certificates,
                filePattern: filePattern,
                liveUrl: liveUrl,
                name: name,
                summary: summary,
                description: description,
                category: category,
                iconUrl: iconUrl,
                screenshots: screenshots,
                edited: edited,
                createdAt: createdAt,
                unsafeReason: unsafeReason,
                unsafeSince: unsafeSince,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListingsTable, Listing>(table),
                  $$ListingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                repositoryId = false,
                releasesRefs = false,
                reportsRefs = false,
                grantsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (releasesRefs) db.releases,
                    if (reportsRefs) db.reports,
                    if (grantsRefs) db.grants,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (repositoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.repositoryId,
                            referencedTable: $$ListingsTableReferences
                                ._repositoryIdTable(db),
                            referencedColumn: $$ListingsTableReferences
                                ._repositoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (releasesRefs)
                        await $_getPrefetchedDataByColumns<
                          Listing,
                          $ListingsTable,
                          Release,
                          $ReleasesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ListingsTableReferences
                              ._releasesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ListingsTableReferences(
                                db,
                                table,
                                p0,
                              ).releasesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'listing_id',
                          typedResults: items,
                        ),
                      if (reportsRefs)
                        await $_getPrefetchedDataByColumns<
                          Listing,
                          $ListingsTable,
                          Report,
                          $ReportsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ListingsTableReferences
                              ._reportsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ListingsTableReferences(
                                db,
                                table,
                                p0,
                              ).reportsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'listing_id',
                          typedResults: items,
                        ),
                      if (grantsRefs)
                        await $_getPrefetchedDataByColumns<
                          Listing,
                          $ListingsTable,
                          Grant,
                          $GrantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ListingsTableReferences
                              ._grantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ListingsTableReferences(
                                db,
                                table,
                                p0,
                              ).grantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'listing_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ListingsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $ListingsTable,
      Listing,
      $$ListingsTableFilterComposer,
      $$ListingsTableOrderingComposer,
      $$ListingsTableAnnotationComposer,
      $$ListingsTableCreateCompanionBuilder,
      $$ListingsTableUpdateCompanionBuilder,
      (Listing, $$ListingsTableReferences),
      Listing,
      PrefetchHooks Function({
        bool repositoryId,
        bool releasesRefs,
        bool reportsRefs,
        bool grantsRefs,
      })
    >;
typedef $$ReleasesTableCreateCompanionBuilder = ReleasesCompanion Function({
  required String listingId,
  required String tag,
  required String name,
  required String notes,
  required bool prerelease,
  required int publishedAt,
  required List<String> heldFor,
  Value<int> rowid,
});
typedef $$ReleasesTableUpdateCompanionBuilder = ReleasesCompanion Function({
  Value<String> listingId,
  Value<String> tag,
  Value<String> name,
  Value<String> notes,
  Value<bool> prerelease,
  Value<int> publishedAt,
  Value<List<String>> heldFor,
  Value<int> rowid,
});

final class $$ReleasesTableReferences
    extends BaseReferences<_$Database, $ReleasesTable, Release> {
  $$ReleasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ListingsTable _listingIdTable(_$Database db) =>
      db.listings.createAlias('releases__listing_id__listings__id');

  $$ListingsTableProcessedTableManager get listingId {
    final $_column = $_itemColumn<String>('listing_id')!;

    final manager = $$ListingsTableTableManager(
      $_db,
      $_db.listings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReleasesTableFilterComposer
    extends Composer<_$Database, $ReleasesTable> {
  $$ReleasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get prerelease => $composableBuilder(
    column: $table.prerelease,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get heldFor => $composableBuilder(
    column: $table.heldFor,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ListingsTableFilterComposer get listingId {
    final $$ListingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableFilterComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReleasesTableOrderingComposer
    extends Composer<_$Database, $ReleasesTable> {
  $$ReleasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get prerelease => $composableBuilder(
    column: $table.prerelease,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heldFor => $composableBuilder(
    column: $table.heldFor,
    builder: (column) => ColumnOrderings(column),
  );

  $$ListingsTableOrderingComposer get listingId {
    final $$ListingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableOrderingComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReleasesTableAnnotationComposer
    extends Composer<_$Database, $ReleasesTable> {
  $$ReleasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get prerelease => $composableBuilder(
    column: $table.prerelease,
    builder: (column) => column,
  );

  GeneratedColumn<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get heldFor =>
      $composableBuilder(column: $table.heldFor, builder: (column) => column);

  $$ListingsTableAnnotationComposer get listingId {
    final $$ListingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableAnnotationComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReleasesTableTableManager
    extends
        RootTableManager<
          _$Database,
          $ReleasesTable,
          Release,
          $$ReleasesTableFilterComposer,
          $$ReleasesTableOrderingComposer,
          $$ReleasesTableAnnotationComposer,
          $$ReleasesTableCreateCompanionBuilder,
          $$ReleasesTableUpdateCompanionBuilder,
          (Release, $$ReleasesTableReferences),
          Release,
          PrefetchHooks Function({bool listingId})
        > {
  $$ReleasesTableTableManager(_$Database db, $ReleasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReleasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReleasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReleasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> listingId = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> prerelease = const Value.absent(),
                Value<int> publishedAt = const Value.absent(),
                Value<List<String>> heldFor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReleasesCompanion(
                listingId: listingId,
                tag: tag,
                name: name,
                notes: notes,
                prerelease: prerelease,
                publishedAt: publishedAt,
                heldFor: heldFor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String listingId,
                required String tag,
                required String name,
                required String notes,
                required bool prerelease,
                required int publishedAt,
                required List<String> heldFor,
                Value<int> rowid = const Value.absent(),
              }) => ReleasesCompanion.insert(
                listingId: listingId,
                tag: tag,
                name: name,
                notes: notes,
                prerelease: prerelease,
                publishedAt: publishedAt,
                heldFor: heldFor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReleasesTable, Release>(table),
                  $$ReleasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listingId,
                        referencedTable: $$ReleasesTableReferences
                            ._listingIdTable(db),
                        referencedColumn: $$ReleasesTableReferences
                            ._listingIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReleasesTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $ReleasesTable,
      Release,
      $$ReleasesTableFilterComposer,
      $$ReleasesTableOrderingComposer,
      $$ReleasesTableAnnotationComposer,
      $$ReleasesTableCreateCompanionBuilder,
      $$ReleasesTableUpdateCompanionBuilder,
      (Release, $$ReleasesTableReferences),
      Release,
      PrefetchHooks Function({bool listingId})
    >;
typedef $$ReleaseFilesTableCreateCompanionBuilder =
    ReleaseFilesCompanion Function({
      required String listingId,
      required String tag,
      required String name,
      required String url,
      Value<String> publicUrl,
      required String stamp,
      required String sha256,
      required int size,
      required int versionCode,
      required String versionName,
      required int minSdk,
      required int targetSdk,
      required List<String> abis,
      required List<String> permissions,
      required List<String> certificates,
      Value<int> rowid,
    });
typedef $$ReleaseFilesTableUpdateCompanionBuilder =
    ReleaseFilesCompanion Function({
      Value<String> listingId,
      Value<String> tag,
      Value<String> name,
      Value<String> url,
      Value<String> publicUrl,
      Value<String> stamp,
      Value<String> sha256,
      Value<int> size,
      Value<int> versionCode,
      Value<String> versionName,
      Value<int> minSdk,
      Value<int> targetSdk,
      Value<List<String>> abis,
      Value<List<String>> permissions,
      Value<List<String>> certificates,
      Value<int> rowid,
    });

class $$ReleaseFilesTableFilterComposer
    extends Composer<_$Database, $ReleaseFilesTable> {
  $$ReleaseFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get listingId => $composableBuilder(
    column: $table.listingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicUrl => $composableBuilder(
    column: $table.publicUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionCode => $composableBuilder(
    column: $table.versionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionName => $composableBuilder(
    column: $table.versionName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minSdk => $composableBuilder(
    column: $table.minSdk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSdk => $composableBuilder(
    column: $table.targetSdk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get abis =>
      $composableBuilder(
        column: $table.abis,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get permissions => $composableBuilder(
    column: $table.permissions,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get certificates => $composableBuilder(
    column: $table.certificates,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$ReleaseFilesTableOrderingComposer
    extends Composer<_$Database, $ReleaseFilesTable> {
  $$ReleaseFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get listingId => $composableBuilder(
    column: $table.listingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicUrl => $composableBuilder(
    column: $table.publicUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionCode => $composableBuilder(
    column: $table.versionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionName => $composableBuilder(
    column: $table.versionName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minSdk => $composableBuilder(
    column: $table.minSdk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSdk => $composableBuilder(
    column: $table.targetSdk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get abis => $composableBuilder(
    column: $table.abis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get permissions => $composableBuilder(
    column: $table.permissions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get certificates => $composableBuilder(
    column: $table.certificates,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReleaseFilesTableAnnotationComposer
    extends Composer<_$Database, $ReleaseFilesTable> {
  $$ReleaseFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get listingId =>
      $composableBuilder(column: $table.listingId, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get publicUrl =>
      $composableBuilder(column: $table.publicUrl, builder: (column) => column);

  GeneratedColumn<String> get stamp =>
      $composableBuilder(column: $table.stamp, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get versionCode => $composableBuilder(
    column: $table.versionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionName => $composableBuilder(
    column: $table.versionName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minSdk =>
      $composableBuilder(column: $table.minSdk, builder: (column) => column);

  GeneratedColumn<int> get targetSdk =>
      $composableBuilder(column: $table.targetSdk, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get abis =>
      $composableBuilder(column: $table.abis, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get permissions =>
      $composableBuilder(
        column: $table.permissions,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get certificates =>
      $composableBuilder(
        column: $table.certificates,
        builder: (column) => column,
      );
}

class $$ReleaseFilesTableTableManager
    extends
        RootTableManager<
          _$Database,
          $ReleaseFilesTable,
          ReleaseFile,
          $$ReleaseFilesTableFilterComposer,
          $$ReleaseFilesTableOrderingComposer,
          $$ReleaseFilesTableAnnotationComposer,
          $$ReleaseFilesTableCreateCompanionBuilder,
          $$ReleaseFilesTableUpdateCompanionBuilder,
          (
            ReleaseFile,
            BaseReferences<_$Database, $ReleaseFilesTable, ReleaseFile>,
          ),
          ReleaseFile,
          PrefetchHooks Function()
        > {
  $$ReleaseFilesTableTableManager(_$Database db, $ReleaseFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReleaseFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReleaseFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReleaseFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> listingId = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> publicUrl = const Value.absent(),
                Value<String> stamp = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> versionCode = const Value.absent(),
                Value<String> versionName = const Value.absent(),
                Value<int> minSdk = const Value.absent(),
                Value<int> targetSdk = const Value.absent(),
                Value<List<String>> abis = const Value.absent(),
                Value<List<String>> permissions = const Value.absent(),
                Value<List<String>> certificates = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReleaseFilesCompanion(
                listingId: listingId,
                tag: tag,
                name: name,
                url: url,
                publicUrl: publicUrl,
                stamp: stamp,
                sha256: sha256,
                size: size,
                versionCode: versionCode,
                versionName: versionName,
                minSdk: minSdk,
                targetSdk: targetSdk,
                abis: abis,
                permissions: permissions,
                certificates: certificates,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String listingId,
                required String tag,
                required String name,
                required String url,
                Value<String> publicUrl = const Value.absent(),
                required String stamp,
                required String sha256,
                required int size,
                required int versionCode,
                required String versionName,
                required int minSdk,
                required int targetSdk,
                required List<String> abis,
                required List<String> permissions,
                required List<String> certificates,
                Value<int> rowid = const Value.absent(),
              }) => ReleaseFilesCompanion.insert(
                listingId: listingId,
                tag: tag,
                name: name,
                url: url,
                publicUrl: publicUrl,
                stamp: stamp,
                sha256: sha256,
                size: size,
                versionCode: versionCode,
                versionName: versionName,
                minSdk: minSdk,
                targetSdk: targetSdk,
                abis: abis,
                permissions: permissions,
                certificates: certificates,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReleaseFilesTable, ReleaseFile>(table),
                  BaseReferences<_$Database, $ReleaseFilesTable, ReleaseFile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReleaseFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $ReleaseFilesTable,
      ReleaseFile,
      $$ReleaseFilesTableFilterComposer,
      $$ReleaseFilesTableOrderingComposer,
      $$ReleaseFilesTableAnnotationComposer,
      $$ReleaseFilesTableCreateCompanionBuilder,
      $$ReleaseFilesTableUpdateCompanionBuilder,
      (
        ReleaseFile,
        BaseReferences<_$Database, $ReleaseFilesTable, ReleaseFile>,
      ),
      ReleaseFile,
      PrefetchHooks Function()
    >;
typedef $$ReportsTableCreateCompanionBuilder = ReportsCompanion Function({
  required String id,
  required String listingId,
  required String accountId,
  required String reason,
  required int createdAt,
  Value<int> rowid,
});
typedef $$ReportsTableUpdateCompanionBuilder = ReportsCompanion Function({
  Value<String> id,
  Value<String> listingId,
  Value<String> accountId,
  Value<String> reason,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$ReportsTableReferences
    extends BaseReferences<_$Database, $ReportsTable, Report> {
  $$ReportsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ListingsTable _listingIdTable(_$Database db) =>
      db.listings.createAlias('reports__listing_id__listings__id');

  $$ListingsTableProcessedTableManager get listingId {
    final $_column = $_itemColumn<String>('listing_id')!;

    final manager = $$ListingsTableTableManager(
      $_db,
      $_db.listings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _accountIdTable(_$Database db) =>
      db.accounts.createAlias('reports__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReportsTableFilterComposer extends Composer<_$Database, $ReportsTable> {
  $$ReportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ListingsTableFilterComposer get listingId {
    final $$ListingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableFilterComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReportsTableOrderingComposer
    extends Composer<_$Database, $ReportsTable> {
  $$ReportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ListingsTableOrderingComposer get listingId {
    final $$ListingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableOrderingComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReportsTableAnnotationComposer
    extends Composer<_$Database, $ReportsTable> {
  $$ReportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ListingsTableAnnotationComposer get listingId {
    final $$ListingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableAnnotationComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReportsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $ReportsTable,
          Report,
          $$ReportsTableFilterComposer,
          $$ReportsTableOrderingComposer,
          $$ReportsTableAnnotationComposer,
          $$ReportsTableCreateCompanionBuilder,
          $$ReportsTableUpdateCompanionBuilder,
          (Report, $$ReportsTableReferences),
          Report,
          PrefetchHooks Function({bool listingId, bool accountId})
        > {
  $$ReportsTableTableManager(_$Database db, $ReportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> listingId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportsCompanion(
                id: id,
                listingId: listingId,
                accountId: accountId,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String listingId,
                required String accountId,
                required String reason,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ReportsCompanion.insert(
                id: id,
                listingId: listingId,
                accountId: accountId,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReportsTable, Report>(table),
                  $$ReportsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listingId = false, accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listingId,
                        referencedTable: $$ReportsTableReferences
                            ._listingIdTable(db),
                        referencedColumn: $$ReportsTableReferences
                            ._listingIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$ReportsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$ReportsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReportsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $ReportsTable,
      Report,
      $$ReportsTableFilterComposer,
      $$ReportsTableOrderingComposer,
      $$ReportsTableAnnotationComposer,
      $$ReportsTableCreateCompanionBuilder,
      $$ReportsTableUpdateCompanionBuilder,
      (Report, $$ReportsTableReferences),
      Report,
      PrefetchHooks Function({bool listingId, bool accountId})
    >;
typedef $$GrantsTableCreateCompanionBuilder = GrantsCompanion Function({
  required String listingId,
  required String accountId,
  Value<int> rowid,
});
typedef $$GrantsTableUpdateCompanionBuilder = GrantsCompanion Function({
  Value<String> listingId,
  Value<String> accountId,
  Value<int> rowid,
});

final class $$GrantsTableReferences
    extends BaseReferences<_$Database, $GrantsTable, Grant> {
  $$GrantsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ListingsTable _listingIdTable(_$Database db) =>
      db.listings.createAlias('grants__listing_id__listings__id');

  $$ListingsTableProcessedTableManager get listingId {
    final $_column = $_itemColumn<String>('listing_id')!;

    final manager = $$ListingsTableTableManager(
      $_db,
      $_db.listings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _accountIdTable(_$Database db) =>
      db.accounts.createAlias('grants__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GrantsTableFilterComposer extends Composer<_$Database, $GrantsTable> {
  $$GrantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ListingsTableFilterComposer get listingId {
    final $$ListingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableFilterComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrantsTableOrderingComposer extends Composer<_$Database, $GrantsTable> {
  $$GrantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ListingsTableOrderingComposer get listingId {
    final $$ListingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableOrderingComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrantsTableAnnotationComposer
    extends Composer<_$Database, $GrantsTable> {
  $$GrantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ListingsTableAnnotationComposer get listingId {
    final $$ListingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listingId,
      referencedTable: $db.listings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListingsTableAnnotationComposer(
            $db: $db,
            $table: $db.listings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrantsTableTableManager
    extends
        RootTableManager<
          _$Database,
          $GrantsTable,
          Grant,
          $$GrantsTableFilterComposer,
          $$GrantsTableOrderingComposer,
          $$GrantsTableAnnotationComposer,
          $$GrantsTableCreateCompanionBuilder,
          $$GrantsTableUpdateCompanionBuilder,
          (Grant, $$GrantsTableReferences),
          Grant,
          PrefetchHooks Function({bool listingId, bool accountId})
        > {
  $$GrantsTableTableManager(_$Database db, $GrantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> listingId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrantsCompanion(
                listingId: listingId,
                accountId: accountId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String listingId,
                required String accountId,
                Value<int> rowid = const Value.absent(),
              }) => GrantsCompanion.insert(
                listingId: listingId,
                accountId: accountId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrantsTable, Grant>(table),
                  $$GrantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listingId = false, accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listingId,
                        referencedTable: $$GrantsTableReferences
                            ._listingIdTable(db),
                        referencedColumn: $$GrantsTableReferences
                            ._listingIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$GrantsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$GrantsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GrantsTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $GrantsTable,
      Grant,
      $$GrantsTableFilterComposer,
      $$GrantsTableOrderingComposer,
      $$GrantsTableAnnotationComposer,
      $$GrantsTableCreateCompanionBuilder,
      $$GrantsTableUpdateCompanionBuilder,
      (Grant, $$GrantsTableReferences),
      Grant,
      PrefetchHooks Function({bool listingId, bool accountId})
    >;
typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String accountId,
  Value<String> preferences,
  Value<bool> saveApps,
  Value<List<String>> apps,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> accountId,
  Value<String> preferences,
  Value<bool> saveApps,
  Value<List<String>> apps,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$Database, $ProfilesTable, Profile> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$Database db) =>
      db.accounts.createAlias('profiles__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$Database, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get preferences => $composableBuilder(
    column: $table.preferences,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get saveApps => $composableBuilder(
    column: $table.saveApps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get apps =>
      $composableBuilder(
        column: $table.apps,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$Database, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get preferences => $composableBuilder(
    column: $table.preferences,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get saveApps => $composableBuilder(
    column: $table.saveApps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apps => $composableBuilder(
    column: $table.apps,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$Database, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get preferences => $composableBuilder(
    column: $table.preferences,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get saveApps =>
      $composableBuilder(column: $table.saveApps, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get apps =>
      $composableBuilder(column: $table.apps, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$Database,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, $$ProfilesTableReferences),
          Profile,
          PrefetchHooks Function({bool accountId})
        > {
  $$ProfilesTableTableManager(_$Database db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> preferences = const Value.absent(),
                Value<bool> saveApps = const Value.absent(),
                Value<List<String>> apps = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                accountId: accountId,
                preferences: preferences,
                saveApps: saveApps,
                apps: apps,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                Value<String> preferences = const Value.absent(),
                Value<bool> saveApps = const Value.absent(),
                Value<List<String>> apps = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                accountId: accountId,
                preferences: preferences,
                saveApps: saveApps,
                apps: apps,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$ProfilesTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$ProfilesTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$Database,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, $$ProfilesTableReferences),
      Profile,
      PrefetchHooks Function({bool accountId})
    >;

class $DatabaseManager {
  final _$Database _db;
  $DatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$SignInMethodsTableTableManager get signInMethods =>
      $$SignInMethodsTableTableManager(_db, _db.signInMethods);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$InvitesTableTableManager get invites =>
      $$InvitesTableTableManager(_db, _db.invites);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ProvidersTableTableManager get providers =>
      $$ProvidersTableTableManager(_db, _db.providers);
  $$SuggestionsTableTableManager get suggestions =>
      $$SuggestionsTableTableManager(_db, _db.suggestions);
  $$RepositoriesTableTableManager get repositories =>
      $$RepositoriesTableTableManager(_db, _db.repositories);
  $$ListingsTableTableManager get listings =>
      $$ListingsTableTableManager(_db, _db.listings);
  $$ReleasesTableTableManager get releases =>
      $$ReleasesTableTableManager(_db, _db.releases);
  $$ReleaseFilesTableTableManager get releaseFiles =>
      $$ReleaseFilesTableTableManager(_db, _db.releaseFiles);
  $$ReportsTableTableManager get reports =>
      $$ReportsTableTableManager(_db, _db.reports);
  $$GrantsTableTableManager get grants =>
      $$GrantsTableTableManager(_db, _db.grants);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
}
