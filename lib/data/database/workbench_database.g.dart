// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workbench_database.dart';

// ignore_for_file: type=lint
class $SourceArchivesTable extends SourceArchives
    with TableInfo<$SourceArchivesTable, SourceArchiveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourceArchivesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceType,
    sender,
    body,
    receivedAt,
    fingerprint,
    isDeleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_archives';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceArchiveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SourceArchiveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceArchiveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
    );
  }

  @override
  $SourceArchivesTable createAlias(String alias) {
    return $SourceArchivesTable(attachedDatabase, alias);
  }
}

class SourceArchiveRow extends DataClass
    implements Insertable<SourceArchiveRow> {
  final String id;
  final String sourceType;
  final String sender;
  final String body;
  final DateTime receivedAt;
  final String fingerprint;
  final bool isDeleted;
  const SourceArchiveRow({
    required this.id,
    required this.sourceType,
    required this.sender,
    required this.body,
    required this.receivedAt,
    required this.fingerprint,
    required this.isDeleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_type'] = Variable<String>(sourceType);
    map['sender'] = Variable<String>(sender);
    map['body'] = Variable<String>(body);
    map['received_at'] = Variable<DateTime>(receivedAt);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  SourceArchivesCompanion toCompanion(bool nullToAbsent) {
    return SourceArchivesCompanion(
      id: Value(id),
      sourceType: Value(sourceType),
      sender: Value(sender),
      body: Value(body),
      receivedAt: Value(receivedAt),
      fingerprint: Value(fingerprint),
      isDeleted: Value(isDeleted),
    );
  }

  factory SourceArchiveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceArchiveRow(
      id: serializer.fromJson<String>(json['id']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sender: serializer.fromJson<String>(json['sender']),
      body: serializer.fromJson<String>(json['body']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceType': serializer.toJson<String>(sourceType),
      'sender': serializer.toJson<String>(sender),
      'body': serializer.toJson<String>(body),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  SourceArchiveRow copyWith({
    String? id,
    String? sourceType,
    String? sender,
    String? body,
    DateTime? receivedAt,
    String? fingerprint,
    bool? isDeleted,
  }) => SourceArchiveRow(
    id: id ?? this.id,
    sourceType: sourceType ?? this.sourceType,
    sender: sender ?? this.sender,
    body: body ?? this.body,
    receivedAt: receivedAt ?? this.receivedAt,
    fingerprint: fingerprint ?? this.fingerprint,
    isDeleted: isDeleted ?? this.isDeleted,
  );
  SourceArchiveRow copyWithCompanion(SourceArchivesCompanion data) {
    return SourceArchiveRow(
      id: data.id.present ? data.id.value : this.id,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sender: data.sender.present ? data.sender.value : this.sender,
      body: data.body.present ? data.body.value : this.body,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceArchiveRow(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceType,
    sender,
    body,
    receivedAt,
    fingerprint,
    isDeleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceArchiveRow &&
          other.id == this.id &&
          other.sourceType == this.sourceType &&
          other.sender == this.sender &&
          other.body == this.body &&
          other.receivedAt == this.receivedAt &&
          other.fingerprint == this.fingerprint &&
          other.isDeleted == this.isDeleted);
}

class SourceArchivesCompanion extends UpdateCompanion<SourceArchiveRow> {
  final Value<String> id;
  final Value<String> sourceType;
  final Value<String> sender;
  final Value<String> body;
  final Value<DateTime> receivedAt;
  final Value<String> fingerprint;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const SourceArchivesCompanion({
    this.id = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sender = const Value.absent(),
    this.body = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceArchivesCompanion.insert({
    required String id,
    required String sourceType,
    required String sender,
    required String body,
    required DateTime receivedAt,
    required String fingerprint,
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceType = Value(sourceType),
       sender = Value(sender),
       body = Value(body),
       receivedAt = Value(receivedAt),
       fingerprint = Value(fingerprint);
  static Insertable<SourceArchiveRow> custom({
    Expression<String>? id,
    Expression<String>? sourceType,
    Expression<String>? sender,
    Expression<String>? body,
    Expression<DateTime>? receivedAt,
    Expression<String>? fingerprint,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceType != null) 'source_type': sourceType,
      if (sender != null) 'sender': sender,
      if (body != null) 'body': body,
      if (receivedAt != null) 'received_at': receivedAt,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceArchivesCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceType,
    Value<String>? sender,
    Value<String>? body,
    Value<DateTime>? receivedAt,
    Value<String>? fingerprint,
    Value<bool>? isDeleted,
    Value<int>? rowid,
  }) {
    return SourceArchivesCompanion(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      receivedAt: receivedAt ?? this.receivedAt,
      fingerprint: fingerprint ?? this.fingerprint,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceArchivesCompanion(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts
    with TableInfo<$AccountsTable, AccountRow> {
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _last4Meta = const VerificationMeta('last4');
  @override
  late final GeneratedColumn<String> last4 = GeneratedColumn<String>(
    'last4',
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
  static const VerificationMeta _manualBalancePaiseMeta =
      const VerificationMeta('manualBalancePaise');
  @override
  late final GeneratedColumn<int> manualBalancePaise = GeneratedColumn<int>(
    'manual_balance_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manualBalanceUpdatedAtMeta =
      const VerificationMeta('manualBalanceUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> manualBalanceUpdatedAt =
      GeneratedColumn<DateTime>(
        'manual_balance_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _creditLimitPaiseMeta = const VerificationMeta(
    'creditLimitPaise',
  );
  @override
  late final GeneratedColumn<int> creditLimitPaise = GeneratedColumn<int>(
    'credit_limit_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statementCloseDayMeta = const VerificationMeta(
    'statementCloseDay',
  );
  @override
  late final GeneratedColumn<int> statementCloseDay = GeneratedColumn<int>(
    'statement_close_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(19),
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aprBpsMeta = const VerificationMeta('aprBps');
  @override
  late final GeneratedColumn<int> aprBps = GeneratedColumn<int>(
    'apr_bps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isIncludedMeta = const VerificationMeta(
    'isIncluded',
  );
  @override
  late final GeneratedColumn<bool> isIncluded = GeneratedColumn<bool>(
    'is_included',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_included" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    institution,
    last4,
    kind,
    manualBalancePaise,
    manualBalanceUpdatedAt,
    creditLimitPaise,
    statementCloseDay,
    dueDay,
    aprBps,
    isIncluded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_institutionMeta);
    }
    if (data.containsKey('last4')) {
      context.handle(
        _last4Meta,
        last4.isAcceptableOrUnknown(data['last4']!, _last4Meta),
      );
    } else if (isInserting) {
      context.missing(_last4Meta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('manual_balance_paise')) {
      context.handle(
        _manualBalancePaiseMeta,
        manualBalancePaise.isAcceptableOrUnknown(
          data['manual_balance_paise']!,
          _manualBalancePaiseMeta,
        ),
      );
    }
    if (data.containsKey('manual_balance_updated_at')) {
      context.handle(
        _manualBalanceUpdatedAtMeta,
        manualBalanceUpdatedAt.isAcceptableOrUnknown(
          data['manual_balance_updated_at']!,
          _manualBalanceUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('credit_limit_paise')) {
      context.handle(
        _creditLimitPaiseMeta,
        creditLimitPaise.isAcceptableOrUnknown(
          data['credit_limit_paise']!,
          _creditLimitPaiseMeta,
        ),
      );
    }
    if (data.containsKey('statement_close_day')) {
      context.handle(
        _statementCloseDayMeta,
        statementCloseDay.isAcceptableOrUnknown(
          data['statement_close_day']!,
          _statementCloseDayMeta,
        ),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('apr_bps')) {
      context.handle(
        _aprBpsMeta,
        aprBps.isAcceptableOrUnknown(data['apr_bps']!, _aprBpsMeta),
      );
    }
    if (data.containsKey('is_included')) {
      context.handle(
        _isIncludedMeta,
        isIncluded.isAcceptableOrUnknown(data['is_included']!, _isIncludedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
      last4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last4'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      manualBalancePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}manual_balance_paise'],
      ),
      manualBalanceUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}manual_balance_updated_at'],
      ),
      creditLimitPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_paise'],
      ),
      statementCloseDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_close_day'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      aprBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}apr_bps'],
      ),
      isIncluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_included'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final String id;
  final String name;
  final String institution;
  final String last4;
  final String kind;
  final int? manualBalancePaise;
  final DateTime? manualBalanceUpdatedAt;
  final int? creditLimitPaise;
  final int statementCloseDay;
  final int? dueDay;
  final int? aprBps;
  final bool isIncluded;
  const AccountRow({
    required this.id,
    required this.name,
    required this.institution,
    required this.last4,
    required this.kind,
    this.manualBalancePaise,
    this.manualBalanceUpdatedAt,
    this.creditLimitPaise,
    required this.statementCloseDay,
    this.dueDay,
    this.aprBps,
    required this.isIncluded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['institution'] = Variable<String>(institution);
    map['last4'] = Variable<String>(last4);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || manualBalancePaise != null) {
      map['manual_balance_paise'] = Variable<int>(manualBalancePaise);
    }
    if (!nullToAbsent || manualBalanceUpdatedAt != null) {
      map['manual_balance_updated_at'] = Variable<DateTime>(
        manualBalanceUpdatedAt,
      );
    }
    if (!nullToAbsent || creditLimitPaise != null) {
      map['credit_limit_paise'] = Variable<int>(creditLimitPaise);
    }
    map['statement_close_day'] = Variable<int>(statementCloseDay);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || aprBps != null) {
      map['apr_bps'] = Variable<int>(aprBps);
    }
    map['is_included'] = Variable<bool>(isIncluded);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      institution: Value(institution),
      last4: Value(last4),
      kind: Value(kind),
      manualBalancePaise: manualBalancePaise == null && nullToAbsent
          ? const Value.absent()
          : Value(manualBalancePaise),
      manualBalanceUpdatedAt: manualBalanceUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(manualBalanceUpdatedAt),
      creditLimitPaise: creditLimitPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitPaise),
      statementCloseDay: Value(statementCloseDay),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      aprBps: aprBps == null && nullToAbsent
          ? const Value.absent()
          : Value(aprBps),
      isIncluded: Value(isIncluded),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      institution: serializer.fromJson<String>(json['institution']),
      last4: serializer.fromJson<String>(json['last4']),
      kind: serializer.fromJson<String>(json['kind']),
      manualBalancePaise: serializer.fromJson<int?>(json['manualBalancePaise']),
      manualBalanceUpdatedAt: serializer.fromJson<DateTime?>(
        json['manualBalanceUpdatedAt'],
      ),
      creditLimitPaise: serializer.fromJson<int?>(json['creditLimitPaise']),
      statementCloseDay: serializer.fromJson<int>(json['statementCloseDay']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      aprBps: serializer.fromJson<int?>(json['aprBps']),
      isIncluded: serializer.fromJson<bool>(json['isIncluded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'institution': serializer.toJson<String>(institution),
      'last4': serializer.toJson<String>(last4),
      'kind': serializer.toJson<String>(kind),
      'manualBalancePaise': serializer.toJson<int?>(manualBalancePaise),
      'manualBalanceUpdatedAt': serializer.toJson<DateTime?>(
        manualBalanceUpdatedAt,
      ),
      'creditLimitPaise': serializer.toJson<int?>(creditLimitPaise),
      'statementCloseDay': serializer.toJson<int>(statementCloseDay),
      'dueDay': serializer.toJson<int?>(dueDay),
      'aprBps': serializer.toJson<int?>(aprBps),
      'isIncluded': serializer.toJson<bool>(isIncluded),
    };
  }

  AccountRow copyWith({
    String? id,
    String? name,
    String? institution,
    String? last4,
    String? kind,
    Value<int?> manualBalancePaise = const Value.absent(),
    Value<DateTime?> manualBalanceUpdatedAt = const Value.absent(),
    Value<int?> creditLimitPaise = const Value.absent(),
    int? statementCloseDay,
    Value<int?> dueDay = const Value.absent(),
    Value<int?> aprBps = const Value.absent(),
    bool? isIncluded,
  }) => AccountRow(
    id: id ?? this.id,
    name: name ?? this.name,
    institution: institution ?? this.institution,
    last4: last4 ?? this.last4,
    kind: kind ?? this.kind,
    manualBalancePaise: manualBalancePaise.present
        ? manualBalancePaise.value
        : this.manualBalancePaise,
    manualBalanceUpdatedAt: manualBalanceUpdatedAt.present
        ? manualBalanceUpdatedAt.value
        : this.manualBalanceUpdatedAt,
    creditLimitPaise: creditLimitPaise.present
        ? creditLimitPaise.value
        : this.creditLimitPaise,
    statementCloseDay: statementCloseDay ?? this.statementCloseDay,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    aprBps: aprBps.present ? aprBps.value : this.aprBps,
    isIncluded: isIncluded ?? this.isIncluded,
  );
  AccountRow copyWithCompanion(AccountsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      last4: data.last4.present ? data.last4.value : this.last4,
      kind: data.kind.present ? data.kind.value : this.kind,
      manualBalancePaise: data.manualBalancePaise.present
          ? data.manualBalancePaise.value
          : this.manualBalancePaise,
      manualBalanceUpdatedAt: data.manualBalanceUpdatedAt.present
          ? data.manualBalanceUpdatedAt.value
          : this.manualBalanceUpdatedAt,
      creditLimitPaise: data.creditLimitPaise.present
          ? data.creditLimitPaise.value
          : this.creditLimitPaise,
      statementCloseDay: data.statementCloseDay.present
          ? data.statementCloseDay.value
          : this.statementCloseDay,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      aprBps: data.aprBps.present ? data.aprBps.value : this.aprBps,
      isIncluded: data.isIncluded.present
          ? data.isIncluded.value
          : this.isIncluded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('institution: $institution, ')
          ..write('last4: $last4, ')
          ..write('kind: $kind, ')
          ..write('manualBalancePaise: $manualBalancePaise, ')
          ..write('manualBalanceUpdatedAt: $manualBalanceUpdatedAt, ')
          ..write('creditLimitPaise: $creditLimitPaise, ')
          ..write('statementCloseDay: $statementCloseDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('aprBps: $aprBps, ')
          ..write('isIncluded: $isIncluded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    institution,
    last4,
    kind,
    manualBalancePaise,
    manualBalanceUpdatedAt,
    creditLimitPaise,
    statementCloseDay,
    dueDay,
    aprBps,
    isIncluded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.institution == this.institution &&
          other.last4 == this.last4 &&
          other.kind == this.kind &&
          other.manualBalancePaise == this.manualBalancePaise &&
          other.manualBalanceUpdatedAt == this.manualBalanceUpdatedAt &&
          other.creditLimitPaise == this.creditLimitPaise &&
          other.statementCloseDay == this.statementCloseDay &&
          other.dueDay == this.dueDay &&
          other.aprBps == this.aprBps &&
          other.isIncluded == this.isIncluded);
}

class AccountsCompanion extends UpdateCompanion<AccountRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> institution;
  final Value<String> last4;
  final Value<String> kind;
  final Value<int?> manualBalancePaise;
  final Value<DateTime?> manualBalanceUpdatedAt;
  final Value<int?> creditLimitPaise;
  final Value<int> statementCloseDay;
  final Value<int?> dueDay;
  final Value<int?> aprBps;
  final Value<bool> isIncluded;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.institution = const Value.absent(),
    this.last4 = const Value.absent(),
    this.kind = const Value.absent(),
    this.manualBalancePaise = const Value.absent(),
    this.manualBalanceUpdatedAt = const Value.absent(),
    this.creditLimitPaise = const Value.absent(),
    this.statementCloseDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.aprBps = const Value.absent(),
    this.isIncluded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String name,
    required String institution,
    required String last4,
    required String kind,
    this.manualBalancePaise = const Value.absent(),
    this.manualBalanceUpdatedAt = const Value.absent(),
    this.creditLimitPaise = const Value.absent(),
    this.statementCloseDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.aprBps = const Value.absent(),
    this.isIncluded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       institution = Value(institution),
       last4 = Value(last4),
       kind = Value(kind);
  static Insertable<AccountRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? institution,
    Expression<String>? last4,
    Expression<String>? kind,
    Expression<int>? manualBalancePaise,
    Expression<DateTime>? manualBalanceUpdatedAt,
    Expression<int>? creditLimitPaise,
    Expression<int>? statementCloseDay,
    Expression<int>? dueDay,
    Expression<int>? aprBps,
    Expression<bool>? isIncluded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (institution != null) 'institution': institution,
      if (last4 != null) 'last4': last4,
      if (kind != null) 'kind': kind,
      if (manualBalancePaise != null)
        'manual_balance_paise': manualBalancePaise,
      if (manualBalanceUpdatedAt != null)
        'manual_balance_updated_at': manualBalanceUpdatedAt,
      if (creditLimitPaise != null) 'credit_limit_paise': creditLimitPaise,
      if (statementCloseDay != null) 'statement_close_day': statementCloseDay,
      if (dueDay != null) 'due_day': dueDay,
      if (aprBps != null) 'apr_bps': aprBps,
      if (isIncluded != null) 'is_included': isIncluded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? institution,
    Value<String>? last4,
    Value<String>? kind,
    Value<int?>? manualBalancePaise,
    Value<DateTime?>? manualBalanceUpdatedAt,
    Value<int?>? creditLimitPaise,
    Value<int>? statementCloseDay,
    Value<int?>? dueDay,
    Value<int?>? aprBps,
    Value<bool>? isIncluded,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      institution: institution ?? this.institution,
      last4: last4 ?? this.last4,
      kind: kind ?? this.kind,
      manualBalancePaise: manualBalancePaise ?? this.manualBalancePaise,
      manualBalanceUpdatedAt:
          manualBalanceUpdatedAt ?? this.manualBalanceUpdatedAt,
      creditLimitPaise: creditLimitPaise ?? this.creditLimitPaise,
      statementCloseDay: statementCloseDay ?? this.statementCloseDay,
      dueDay: dueDay ?? this.dueDay,
      aprBps: aprBps ?? this.aprBps,
      isIncluded: isIncluded ?? this.isIncluded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (last4.present) {
      map['last4'] = Variable<String>(last4.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (manualBalancePaise.present) {
      map['manual_balance_paise'] = Variable<int>(manualBalancePaise.value);
    }
    if (manualBalanceUpdatedAt.present) {
      map['manual_balance_updated_at'] = Variable<DateTime>(
        manualBalanceUpdatedAt.value,
      );
    }
    if (creditLimitPaise.present) {
      map['credit_limit_paise'] = Variable<int>(creditLimitPaise.value);
    }
    if (statementCloseDay.present) {
      map['statement_close_day'] = Variable<int>(statementCloseDay.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (aprBps.present) {
      map['apr_bps'] = Variable<int>(aprBps.value);
    }
    if (isIncluded.present) {
      map['is_included'] = Variable<bool>(isIncluded.value);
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
          ..write('name: $name, ')
          ..write('institution: $institution, ')
          ..write('last4: $last4, ')
          ..write('kind: $kind, ')
          ..write('manualBalancePaise: $manualBalancePaise, ')
          ..write('manualBalanceUpdatedAt: $manualBalanceUpdatedAt, ')
          ..write('creditLimitPaise: $creditLimitPaise, ')
          ..write('statementCloseDay: $statementCloseDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('aprBps: $aprBps, ')
          ..write('isIncluded: $isIncluded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BalanceObservationsTable extends BalanceObservations
    with TableInfo<$BalanceObservationsTable, BalanceObservationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BalanceObservationsTable(this.attachedDatabase, [this._alias]);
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
  );
  static const VerificationMeta _observedAtMeta = const VerificationMeta(
    'observedAt',
  );
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
    'observed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balancePaiseMeta = const VerificationMeta(
    'balancePaise',
  );
  @override
  late final GeneratedColumn<int> balancePaise = GeneratedColumn<int>(
    'balance_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _availableCreditPaiseMeta =
      const VerificationMeta('availableCreditPaise');
  @override
  late final GeneratedColumn<int> availableCreditPaise = GeneratedColumn<int>(
    'available_credit_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportedOutstandingPaiseMeta =
      const VerificationMeta('reportedOutstandingPaise');
  @override
  late final GeneratedColumn<int> reportedOutstandingPaise =
      GeneratedColumn<int>(
        'reported_outstanding_paise',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isValidMeta = const VerificationMeta(
    'isValid',
  );
  @override
  late final GeneratedColumn<bool> isValid = GeneratedColumn<bool>(
    'is_valid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_valid" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    observedAt,
    balancePaise,
    availableCreditPaise,
    reportedOutstandingPaise,
    sourceId,
    isValid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'balance_observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<BalanceObservationRow> instance, {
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
    if (data.containsKey('observed_at')) {
      context.handle(
        _observedAtMeta,
        observedAt.isAcceptableOrUnknown(data['observed_at']!, _observedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_observedAtMeta);
    }
    if (data.containsKey('balance_paise')) {
      context.handle(
        _balancePaiseMeta,
        balancePaise.isAcceptableOrUnknown(
          data['balance_paise']!,
          _balancePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balancePaiseMeta);
    }
    if (data.containsKey('available_credit_paise')) {
      context.handle(
        _availableCreditPaiseMeta,
        availableCreditPaise.isAcceptableOrUnknown(
          data['available_credit_paise']!,
          _availableCreditPaiseMeta,
        ),
      );
    }
    if (data.containsKey('reported_outstanding_paise')) {
      context.handle(
        _reportedOutstandingPaiseMeta,
        reportedOutstandingPaise.isAcceptableOrUnknown(
          data['reported_outstanding_paise']!,
          _reportedOutstandingPaiseMeta,
        ),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('is_valid')) {
      context.handle(
        _isValidMeta,
        isValid.isAcceptableOrUnknown(data['is_valid']!, _isValidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BalanceObservationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BalanceObservationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      observedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}observed_at'],
      )!,
      balancePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_paise'],
      )!,
      availableCreditPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available_credit_paise'],
      ),
      reportedOutstandingPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reported_outstanding_paise'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      isValid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_valid'],
      )!,
    );
  }

  @override
  $BalanceObservationsTable createAlias(String alias) {
    return $BalanceObservationsTable(attachedDatabase, alias);
  }
}

class BalanceObservationRow extends DataClass
    implements Insertable<BalanceObservationRow> {
  final String id;
  final String accountId;
  final DateTime observedAt;
  final int balancePaise;
  final int? availableCreditPaise;
  final int? reportedOutstandingPaise;
  final String? sourceId;
  final bool isValid;
  const BalanceObservationRow({
    required this.id,
    required this.accountId,
    required this.observedAt,
    required this.balancePaise,
    this.availableCreditPaise,
    this.reportedOutstandingPaise,
    this.sourceId,
    required this.isValid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['observed_at'] = Variable<DateTime>(observedAt);
    map['balance_paise'] = Variable<int>(balancePaise);
    if (!nullToAbsent || availableCreditPaise != null) {
      map['available_credit_paise'] = Variable<int>(availableCreditPaise);
    }
    if (!nullToAbsent || reportedOutstandingPaise != null) {
      map['reported_outstanding_paise'] = Variable<int>(
        reportedOutstandingPaise,
      );
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['is_valid'] = Variable<bool>(isValid);
    return map;
  }

  BalanceObservationsCompanion toCompanion(bool nullToAbsent) {
    return BalanceObservationsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      observedAt: Value(observedAt),
      balancePaise: Value(balancePaise),
      availableCreditPaise: availableCreditPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(availableCreditPaise),
      reportedOutstandingPaise: reportedOutstandingPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedOutstandingPaise),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      isValid: Value(isValid),
    );
  }

  factory BalanceObservationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BalanceObservationRow(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
      balancePaise: serializer.fromJson<int>(json['balancePaise']),
      availableCreditPaise: serializer.fromJson<int?>(
        json['availableCreditPaise'],
      ),
      reportedOutstandingPaise: serializer.fromJson<int?>(
        json['reportedOutstandingPaise'],
      ),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      isValid: serializer.fromJson<bool>(json['isValid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'observedAt': serializer.toJson<DateTime>(observedAt),
      'balancePaise': serializer.toJson<int>(balancePaise),
      'availableCreditPaise': serializer.toJson<int?>(availableCreditPaise),
      'reportedOutstandingPaise': serializer.toJson<int?>(
        reportedOutstandingPaise,
      ),
      'sourceId': serializer.toJson<String?>(sourceId),
      'isValid': serializer.toJson<bool>(isValid),
    };
  }

  BalanceObservationRow copyWith({
    String? id,
    String? accountId,
    DateTime? observedAt,
    int? balancePaise,
    Value<int?> availableCreditPaise = const Value.absent(),
    Value<int?> reportedOutstandingPaise = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
    bool? isValid,
  }) => BalanceObservationRow(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    observedAt: observedAt ?? this.observedAt,
    balancePaise: balancePaise ?? this.balancePaise,
    availableCreditPaise: availableCreditPaise.present
        ? availableCreditPaise.value
        : this.availableCreditPaise,
    reportedOutstandingPaise: reportedOutstandingPaise.present
        ? reportedOutstandingPaise.value
        : this.reportedOutstandingPaise,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    isValid: isValid ?? this.isValid,
  );
  BalanceObservationRow copyWithCompanion(BalanceObservationsCompanion data) {
    return BalanceObservationRow(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      observedAt: data.observedAt.present
          ? data.observedAt.value
          : this.observedAt,
      balancePaise: data.balancePaise.present
          ? data.balancePaise.value
          : this.balancePaise,
      availableCreditPaise: data.availableCreditPaise.present
          ? data.availableCreditPaise.value
          : this.availableCreditPaise,
      reportedOutstandingPaise: data.reportedOutstandingPaise.present
          ? data.reportedOutstandingPaise.value
          : this.reportedOutstandingPaise,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      isValid: data.isValid.present ? data.isValid.value : this.isValid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BalanceObservationRow(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('observedAt: $observedAt, ')
          ..write('balancePaise: $balancePaise, ')
          ..write('availableCreditPaise: $availableCreditPaise, ')
          ..write('reportedOutstandingPaise: $reportedOutstandingPaise, ')
          ..write('sourceId: $sourceId, ')
          ..write('isValid: $isValid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    observedAt,
    balancePaise,
    availableCreditPaise,
    reportedOutstandingPaise,
    sourceId,
    isValid,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BalanceObservationRow &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.observedAt == this.observedAt &&
          other.balancePaise == this.balancePaise &&
          other.availableCreditPaise == this.availableCreditPaise &&
          other.reportedOutstandingPaise == this.reportedOutstandingPaise &&
          other.sourceId == this.sourceId &&
          other.isValid == this.isValid);
}

class BalanceObservationsCompanion
    extends UpdateCompanion<BalanceObservationRow> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<DateTime> observedAt;
  final Value<int> balancePaise;
  final Value<int?> availableCreditPaise;
  final Value<int?> reportedOutstandingPaise;
  final Value<String?> sourceId;
  final Value<bool> isValid;
  final Value<int> rowid;
  const BalanceObservationsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.balancePaise = const Value.absent(),
    this.availableCreditPaise = const Value.absent(),
    this.reportedOutstandingPaise = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.isValid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BalanceObservationsCompanion.insert({
    required String id,
    required String accountId,
    required DateTime observedAt,
    required int balancePaise,
    this.availableCreditPaise = const Value.absent(),
    this.reportedOutstandingPaise = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.isValid = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       observedAt = Value(observedAt),
       balancePaise = Value(balancePaise);
  static Insertable<BalanceObservationRow> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<DateTime>? observedAt,
    Expression<int>? balancePaise,
    Expression<int>? availableCreditPaise,
    Expression<int>? reportedOutstandingPaise,
    Expression<String>? sourceId,
    Expression<bool>? isValid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (observedAt != null) 'observed_at': observedAt,
      if (balancePaise != null) 'balance_paise': balancePaise,
      if (availableCreditPaise != null)
        'available_credit_paise': availableCreditPaise,
      if (reportedOutstandingPaise != null)
        'reported_outstanding_paise': reportedOutstandingPaise,
      if (sourceId != null) 'source_id': sourceId,
      if (isValid != null) 'is_valid': isValid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BalanceObservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<DateTime>? observedAt,
    Value<int>? balancePaise,
    Value<int?>? availableCreditPaise,
    Value<int?>? reportedOutstandingPaise,
    Value<String?>? sourceId,
    Value<bool>? isValid,
    Value<int>? rowid,
  }) {
    return BalanceObservationsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      observedAt: observedAt ?? this.observedAt,
      balancePaise: balancePaise ?? this.balancePaise,
      availableCreditPaise: availableCreditPaise ?? this.availableCreditPaise,
      reportedOutstandingPaise:
          reportedOutstandingPaise ?? this.reportedOutstandingPaise,
      sourceId: sourceId ?? this.sourceId,
      isValid: isValid ?? this.isValid,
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
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    if (balancePaise.present) {
      map['balance_paise'] = Variable<int>(balancePaise.value);
    }
    if (availableCreditPaise.present) {
      map['available_credit_paise'] = Variable<int>(availableCreditPaise.value);
    }
    if (reportedOutstandingPaise.present) {
      map['reported_outstanding_paise'] = Variable<int>(
        reportedOutstandingPaise.value,
      );
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (isValid.present) {
      map['is_valid'] = Variable<bool>(isValid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BalanceObservationsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('observedAt: $observedAt, ')
          ..write('balancePaise: $balancePaise, ')
          ..write('availableCreditPaise: $availableCreditPaise, ')
          ..write('reportedOutstandingPaise: $reportedOutstandingPaise, ')
          ..write('sourceId: $sourceId, ')
          ..write('isValid: $isValid, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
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
  );
  static const VerificationMeta _linkedAccountIdMeta = const VerificationMeta(
    'linkedAccountId',
  );
  @override
  late final GeneratedColumn<String> linkedAccountId = GeneratedColumn<String>(
    'linked_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDebitMeta = const VerificationMeta(
    'isDebit',
  );
  @override
  late final GeneratedColumn<bool> isDebit = GeneratedColumn<bool>(
    'is_debit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_debit" IN (0, 1))',
    ),
  );
  static const VerificationMeta _personalSharePaiseMeta =
      const VerificationMeta('personalSharePaise');
  @override
  late final GeneratedColumn<int> personalSharePaise = GeneratedColumn<int>(
    'personal_share_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refundAdjustmentPaiseMeta =
      const VerificationMeta('refundAdjustmentPaise');
  @override
  late final GeneratedColumn<int> refundAdjustmentPaise = GeneratedColumn<int>(
    'refund_adjustment_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _effectivePersonalPaiseMeta =
      const VerificationMeta('effectivePersonalPaise');
  @override
  late final GeneratedColumn<int> effectivePersonalPaise = GeneratedColumn<int>(
    'effective_personal_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _transferHoldActiveMeta =
      const VerificationMeta('transferHoldActive');
  @override
  late final GeneratedColumn<bool> transferHoldActive = GeneratedColumn<bool>(
    'transfer_hold_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("transfer_hold_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDuplicateMeta = const VerificationMeta(
    'isDuplicate',
  );
  @override
  late final GeneratedColumn<bool> isDuplicate = GeneratedColumn<bool>(
    'is_duplicate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_duplicate" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _duplicateOfIdMeta = const VerificationMeta(
    'duplicateOfId',
  );
  @override
  late final GeneratedColumn<String> duplicateOfId = GeneratedColumn<String>(
    'duplicate_of_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCardFundedUpiMeta = const VerificationMeta(
    'isCardFundedUpi',
  );
  @override
  late final GeneratedColumn<bool> isCardFundedUpi = GeneratedColumn<bool>(
    'is_card_funded_upi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_card_funded_upi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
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
  static const VerificationMeta _payeeMeta = const VerificationMeta('payee');
  @override
  late final GeneratedColumn<String> payee = GeneratedColumn<String>(
    'payee',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _effectiveAtMeta = const VerificationMeta(
    'effectiveAt',
  );
  @override
  late final GeneratedColumn<DateTime> effectiveAt = GeneratedColumn<DateTime>(
    'effective_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRecordIdMeta = const VerificationMeta(
    'sourceRecordId',
  );
  @override
  late final GeneratedColumn<String> sourceRecordId = GeneratedColumn<String>(
    'source_record_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasExplicitUserChoiceMeta =
      const VerificationMeta('hasExplicitUserChoice');
  @override
  late final GeneratedColumn<bool> hasExplicitUserChoice =
      GeneratedColumn<bool>(
        'has_explicit_user_choice',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_explicit_user_choice" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _locationLabelMeta = const VerificationMeta(
    'locationLabel',
  );
  @override
  late final GeneratedColumn<String> locationLabel = GeneratedColumn<String>(
    'location_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceNumberMeta = const VerificationMeta(
    'referenceNumber',
  );
  @override
  late final GeneratedColumn<String> referenceNumber = GeneratedColumn<String>(
    'reference_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fingerprint,
    accountId,
    linkedAccountId,
    flow,
    amountPaise,
    isDebit,
    personalSharePaise,
    refundAdjustmentPaise,
    effectivePersonalPaise,
    transferHoldActive,
    isDuplicate,
    duplicateOfId,
    isCardFundedUpi,
    paymentMethod,
    category,
    payee,
    note,
    tagsJson,
    effectiveAt,
    sourceRecordId,
    hasExplicitUserChoice,
    locationLabel,
    referenceNumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('linked_account_id')) {
      context.handle(
        _linkedAccountIdMeta,
        linkedAccountId.isAcceptableOrUnknown(
          data['linked_account_id']!,
          _linkedAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    } else if (isInserting) {
      context.missing(_flowMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('is_debit')) {
      context.handle(
        _isDebitMeta,
        isDebit.isAcceptableOrUnknown(data['is_debit']!, _isDebitMeta),
      );
    } else if (isInserting) {
      context.missing(_isDebitMeta);
    }
    if (data.containsKey('personal_share_paise')) {
      context.handle(
        _personalSharePaiseMeta,
        personalSharePaise.isAcceptableOrUnknown(
          data['personal_share_paise']!,
          _personalSharePaiseMeta,
        ),
      );
    }
    if (data.containsKey('refund_adjustment_paise')) {
      context.handle(
        _refundAdjustmentPaiseMeta,
        refundAdjustmentPaise.isAcceptableOrUnknown(
          data['refund_adjustment_paise']!,
          _refundAdjustmentPaiseMeta,
        ),
      );
    }
    if (data.containsKey('effective_personal_paise')) {
      context.handle(
        _effectivePersonalPaiseMeta,
        effectivePersonalPaise.isAcceptableOrUnknown(
          data['effective_personal_paise']!,
          _effectivePersonalPaiseMeta,
        ),
      );
    }
    if (data.containsKey('transfer_hold_active')) {
      context.handle(
        _transferHoldActiveMeta,
        transferHoldActive.isAcceptableOrUnknown(
          data['transfer_hold_active']!,
          _transferHoldActiveMeta,
        ),
      );
    }
    if (data.containsKey('is_duplicate')) {
      context.handle(
        _isDuplicateMeta,
        isDuplicate.isAcceptableOrUnknown(
          data['is_duplicate']!,
          _isDuplicateMeta,
        ),
      );
    }
    if (data.containsKey('duplicate_of_id')) {
      context.handle(
        _duplicateOfIdMeta,
        duplicateOfId.isAcceptableOrUnknown(
          data['duplicate_of_id']!,
          _duplicateOfIdMeta,
        ),
      );
    }
    if (data.containsKey('is_card_funded_upi')) {
      context.handle(
        _isCardFundedUpiMeta,
        isCardFundedUpi.isAcceptableOrUnknown(
          data['is_card_funded_upi']!,
          _isCardFundedUpiMeta,
        ),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentMethodMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('payee')) {
      context.handle(
        _payeeMeta,
        payee.isAcceptableOrUnknown(data['payee']!, _payeeMeta),
      );
    } else if (isInserting) {
      context.missing(_payeeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('effective_at')) {
      context.handle(
        _effectiveAtMeta,
        effectiveAt.isAcceptableOrUnknown(
          data['effective_at']!,
          _effectiveAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveAtMeta);
    }
    if (data.containsKey('source_record_id')) {
      context.handle(
        _sourceRecordIdMeta,
        sourceRecordId.isAcceptableOrUnknown(
          data['source_record_id']!,
          _sourceRecordIdMeta,
        ),
      );
    }
    if (data.containsKey('has_explicit_user_choice')) {
      context.handle(
        _hasExplicitUserChoiceMeta,
        hasExplicitUserChoice.isAcceptableOrUnknown(
          data['has_explicit_user_choice']!,
          _hasExplicitUserChoiceMeta,
        ),
      );
    }
    if (data.containsKey('location_label')) {
      context.handle(
        _locationLabelMeta,
        locationLabel.isAcceptableOrUnknown(
          data['location_label']!,
          _locationLabelMeta,
        ),
      );
    }
    if (data.containsKey('reference_number')) {
      context.handle(
        _referenceNumberMeta,
        referenceNumber.isAcceptableOrUnknown(
          data['reference_number']!,
          _referenceNumberMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      linkedAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_account_id'],
      ),
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      isDebit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_debit'],
      )!,
      personalSharePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}personal_share_paise'],
      ),
      refundAdjustmentPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refund_adjustment_paise'],
      )!,
      effectivePersonalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effective_personal_paise'],
      )!,
      transferHoldActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}transfer_hold_active'],
      )!,
      isDuplicate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_duplicate'],
      )!,
      duplicateOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duplicate_of_id'],
      ),
      isCardFundedUpi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_card_funded_upi'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      payee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      effectiveAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}effective_at'],
      )!,
      sourceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_record_id'],
      ),
      hasExplicitUserChoice: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_explicit_user_choice'],
      )!,
      locationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_label'],
      ),
      referenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_number'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String fingerprint;
  final String accountId;
  final String? linkedAccountId;
  final String flow;
  final int amountPaise;
  final bool isDebit;
  final int? personalSharePaise;
  final int refundAdjustmentPaise;
  final int effectivePersonalPaise;
  final bool transferHoldActive;
  final bool isDuplicate;
  final String? duplicateOfId;
  final bool isCardFundedUpi;
  final String paymentMethod;
  final String category;
  final String payee;
  final String note;
  final String tagsJson;
  final DateTime effectiveAt;
  final String? sourceRecordId;
  final bool hasExplicitUserChoice;
  final String? locationLabel;
  final String? referenceNumber;
  const TransactionRow({
    required this.id,
    required this.fingerprint,
    required this.accountId,
    this.linkedAccountId,
    required this.flow,
    required this.amountPaise,
    required this.isDebit,
    this.personalSharePaise,
    required this.refundAdjustmentPaise,
    required this.effectivePersonalPaise,
    required this.transferHoldActive,
    required this.isDuplicate,
    this.duplicateOfId,
    required this.isCardFundedUpi,
    required this.paymentMethod,
    required this.category,
    required this.payee,
    required this.note,
    required this.tagsJson,
    required this.effectiveAt,
    this.sourceRecordId,
    required this.hasExplicitUserChoice,
    this.locationLabel,
    this.referenceNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || linkedAccountId != null) {
      map['linked_account_id'] = Variable<String>(linkedAccountId);
    }
    map['flow'] = Variable<String>(flow);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['is_debit'] = Variable<bool>(isDebit);
    if (!nullToAbsent || personalSharePaise != null) {
      map['personal_share_paise'] = Variable<int>(personalSharePaise);
    }
    map['refund_adjustment_paise'] = Variable<int>(refundAdjustmentPaise);
    map['effective_personal_paise'] = Variable<int>(effectivePersonalPaise);
    map['transfer_hold_active'] = Variable<bool>(transferHoldActive);
    map['is_duplicate'] = Variable<bool>(isDuplicate);
    if (!nullToAbsent || duplicateOfId != null) {
      map['duplicate_of_id'] = Variable<String>(duplicateOfId);
    }
    map['is_card_funded_upi'] = Variable<bool>(isCardFundedUpi);
    map['payment_method'] = Variable<String>(paymentMethod);
    map['category'] = Variable<String>(category);
    map['payee'] = Variable<String>(payee);
    map['note'] = Variable<String>(note);
    map['tags_json'] = Variable<String>(tagsJson);
    map['effective_at'] = Variable<DateTime>(effectiveAt);
    if (!nullToAbsent || sourceRecordId != null) {
      map['source_record_id'] = Variable<String>(sourceRecordId);
    }
    map['has_explicit_user_choice'] = Variable<bool>(hasExplicitUserChoice);
    if (!nullToAbsent || locationLabel != null) {
      map['location_label'] = Variable<String>(locationLabel);
    }
    if (!nullToAbsent || referenceNumber != null) {
      map['reference_number'] = Variable<String>(referenceNumber);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      fingerprint: Value(fingerprint),
      accountId: Value(accountId),
      linkedAccountId: linkedAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedAccountId),
      flow: Value(flow),
      amountPaise: Value(amountPaise),
      isDebit: Value(isDebit),
      personalSharePaise: personalSharePaise == null && nullToAbsent
          ? const Value.absent()
          : Value(personalSharePaise),
      refundAdjustmentPaise: Value(refundAdjustmentPaise),
      effectivePersonalPaise: Value(effectivePersonalPaise),
      transferHoldActive: Value(transferHoldActive),
      isDuplicate: Value(isDuplicate),
      duplicateOfId: duplicateOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(duplicateOfId),
      isCardFundedUpi: Value(isCardFundedUpi),
      paymentMethod: Value(paymentMethod),
      category: Value(category),
      payee: Value(payee),
      note: Value(note),
      tagsJson: Value(tagsJson),
      effectiveAt: Value(effectiveAt),
      sourceRecordId: sourceRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRecordId),
      hasExplicitUserChoice: Value(hasExplicitUserChoice),
      locationLabel: locationLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLabel),
      referenceNumber: referenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNumber),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      accountId: serializer.fromJson<String>(json['accountId']),
      linkedAccountId: serializer.fromJson<String?>(json['linkedAccountId']),
      flow: serializer.fromJson<String>(json['flow']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      isDebit: serializer.fromJson<bool>(json['isDebit']),
      personalSharePaise: serializer.fromJson<int?>(json['personalSharePaise']),
      refundAdjustmentPaise: serializer.fromJson<int>(
        json['refundAdjustmentPaise'],
      ),
      effectivePersonalPaise: serializer.fromJson<int>(
        json['effectivePersonalPaise'],
      ),
      transferHoldActive: serializer.fromJson<bool>(json['transferHoldActive']),
      isDuplicate: serializer.fromJson<bool>(json['isDuplicate']),
      duplicateOfId: serializer.fromJson<String?>(json['duplicateOfId']),
      isCardFundedUpi: serializer.fromJson<bool>(json['isCardFundedUpi']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      category: serializer.fromJson<String>(json['category']),
      payee: serializer.fromJson<String>(json['payee']),
      note: serializer.fromJson<String>(json['note']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      effectiveAt: serializer.fromJson<DateTime>(json['effectiveAt']),
      sourceRecordId: serializer.fromJson<String?>(json['sourceRecordId']),
      hasExplicitUserChoice: serializer.fromJson<bool>(
        json['hasExplicitUserChoice'],
      ),
      locationLabel: serializer.fromJson<String?>(json['locationLabel']),
      referenceNumber: serializer.fromJson<String?>(json['referenceNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'accountId': serializer.toJson<String>(accountId),
      'linkedAccountId': serializer.toJson<String?>(linkedAccountId),
      'flow': serializer.toJson<String>(flow),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'isDebit': serializer.toJson<bool>(isDebit),
      'personalSharePaise': serializer.toJson<int?>(personalSharePaise),
      'refundAdjustmentPaise': serializer.toJson<int>(refundAdjustmentPaise),
      'effectivePersonalPaise': serializer.toJson<int>(effectivePersonalPaise),
      'transferHoldActive': serializer.toJson<bool>(transferHoldActive),
      'isDuplicate': serializer.toJson<bool>(isDuplicate),
      'duplicateOfId': serializer.toJson<String?>(duplicateOfId),
      'isCardFundedUpi': serializer.toJson<bool>(isCardFundedUpi),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'category': serializer.toJson<String>(category),
      'payee': serializer.toJson<String>(payee),
      'note': serializer.toJson<String>(note),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'effectiveAt': serializer.toJson<DateTime>(effectiveAt),
      'sourceRecordId': serializer.toJson<String?>(sourceRecordId),
      'hasExplicitUserChoice': serializer.toJson<bool>(hasExplicitUserChoice),
      'locationLabel': serializer.toJson<String?>(locationLabel),
      'referenceNumber': serializer.toJson<String?>(referenceNumber),
    };
  }

  TransactionRow copyWith({
    String? id,
    String? fingerprint,
    String? accountId,
    Value<String?> linkedAccountId = const Value.absent(),
    String? flow,
    int? amountPaise,
    bool? isDebit,
    Value<int?> personalSharePaise = const Value.absent(),
    int? refundAdjustmentPaise,
    int? effectivePersonalPaise,
    bool? transferHoldActive,
    bool? isDuplicate,
    Value<String?> duplicateOfId = const Value.absent(),
    bool? isCardFundedUpi,
    String? paymentMethod,
    String? category,
    String? payee,
    String? note,
    String? tagsJson,
    DateTime? effectiveAt,
    Value<String?> sourceRecordId = const Value.absent(),
    bool? hasExplicitUserChoice,
    Value<String?> locationLabel = const Value.absent(),
    Value<String?> referenceNumber = const Value.absent(),
  }) => TransactionRow(
    id: id ?? this.id,
    fingerprint: fingerprint ?? this.fingerprint,
    accountId: accountId ?? this.accountId,
    linkedAccountId: linkedAccountId.present
        ? linkedAccountId.value
        : this.linkedAccountId,
    flow: flow ?? this.flow,
    amountPaise: amountPaise ?? this.amountPaise,
    isDebit: isDebit ?? this.isDebit,
    personalSharePaise: personalSharePaise.present
        ? personalSharePaise.value
        : this.personalSharePaise,
    refundAdjustmentPaise: refundAdjustmentPaise ?? this.refundAdjustmentPaise,
    effectivePersonalPaise:
        effectivePersonalPaise ?? this.effectivePersonalPaise,
    transferHoldActive: transferHoldActive ?? this.transferHoldActive,
    isDuplicate: isDuplicate ?? this.isDuplicate,
    duplicateOfId: duplicateOfId.present
        ? duplicateOfId.value
        : this.duplicateOfId,
    isCardFundedUpi: isCardFundedUpi ?? this.isCardFundedUpi,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    category: category ?? this.category,
    payee: payee ?? this.payee,
    note: note ?? this.note,
    tagsJson: tagsJson ?? this.tagsJson,
    effectiveAt: effectiveAt ?? this.effectiveAt,
    sourceRecordId: sourceRecordId.present
        ? sourceRecordId.value
        : this.sourceRecordId,
    hasExplicitUserChoice: hasExplicitUserChoice ?? this.hasExplicitUserChoice,
    locationLabel: locationLabel.present
        ? locationLabel.value
        : this.locationLabel,
    referenceNumber: referenceNumber.present
        ? referenceNumber.value
        : this.referenceNumber,
  );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      linkedAccountId: data.linkedAccountId.present
          ? data.linkedAccountId.value
          : this.linkedAccountId,
      flow: data.flow.present ? data.flow.value : this.flow,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      isDebit: data.isDebit.present ? data.isDebit.value : this.isDebit,
      personalSharePaise: data.personalSharePaise.present
          ? data.personalSharePaise.value
          : this.personalSharePaise,
      refundAdjustmentPaise: data.refundAdjustmentPaise.present
          ? data.refundAdjustmentPaise.value
          : this.refundAdjustmentPaise,
      effectivePersonalPaise: data.effectivePersonalPaise.present
          ? data.effectivePersonalPaise.value
          : this.effectivePersonalPaise,
      transferHoldActive: data.transferHoldActive.present
          ? data.transferHoldActive.value
          : this.transferHoldActive,
      isDuplicate: data.isDuplicate.present
          ? data.isDuplicate.value
          : this.isDuplicate,
      duplicateOfId: data.duplicateOfId.present
          ? data.duplicateOfId.value
          : this.duplicateOfId,
      isCardFundedUpi: data.isCardFundedUpi.present
          ? data.isCardFundedUpi.value
          : this.isCardFundedUpi,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      category: data.category.present ? data.category.value : this.category,
      payee: data.payee.present ? data.payee.value : this.payee,
      note: data.note.present ? data.note.value : this.note,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      effectiveAt: data.effectiveAt.present
          ? data.effectiveAt.value
          : this.effectiveAt,
      sourceRecordId: data.sourceRecordId.present
          ? data.sourceRecordId.value
          : this.sourceRecordId,
      hasExplicitUserChoice: data.hasExplicitUserChoice.present
          ? data.hasExplicitUserChoice.value
          : this.hasExplicitUserChoice,
      locationLabel: data.locationLabel.present
          ? data.locationLabel.value
          : this.locationLabel,
      referenceNumber: data.referenceNumber.present
          ? data.referenceNumber.value
          : this.referenceNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('accountId: $accountId, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('flow: $flow, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('isDebit: $isDebit, ')
          ..write('personalSharePaise: $personalSharePaise, ')
          ..write('refundAdjustmentPaise: $refundAdjustmentPaise, ')
          ..write('effectivePersonalPaise: $effectivePersonalPaise, ')
          ..write('transferHoldActive: $transferHoldActive, ')
          ..write('isDuplicate: $isDuplicate, ')
          ..write('duplicateOfId: $duplicateOfId, ')
          ..write('isCardFundedUpi: $isCardFundedUpi, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('category: $category, ')
          ..write('payee: $payee, ')
          ..write('note: $note, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('effectiveAt: $effectiveAt, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('hasExplicitUserChoice: $hasExplicitUserChoice, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('referenceNumber: $referenceNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    fingerprint,
    accountId,
    linkedAccountId,
    flow,
    amountPaise,
    isDebit,
    personalSharePaise,
    refundAdjustmentPaise,
    effectivePersonalPaise,
    transferHoldActive,
    isDuplicate,
    duplicateOfId,
    isCardFundedUpi,
    paymentMethod,
    category,
    payee,
    note,
    tagsJson,
    effectiveAt,
    sourceRecordId,
    hasExplicitUserChoice,
    locationLabel,
    referenceNumber,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.fingerprint == this.fingerprint &&
          other.accountId == this.accountId &&
          other.linkedAccountId == this.linkedAccountId &&
          other.flow == this.flow &&
          other.amountPaise == this.amountPaise &&
          other.isDebit == this.isDebit &&
          other.personalSharePaise == this.personalSharePaise &&
          other.refundAdjustmentPaise == this.refundAdjustmentPaise &&
          other.effectivePersonalPaise == this.effectivePersonalPaise &&
          other.transferHoldActive == this.transferHoldActive &&
          other.isDuplicate == this.isDuplicate &&
          other.duplicateOfId == this.duplicateOfId &&
          other.isCardFundedUpi == this.isCardFundedUpi &&
          other.paymentMethod == this.paymentMethod &&
          other.category == this.category &&
          other.payee == this.payee &&
          other.note == this.note &&
          other.tagsJson == this.tagsJson &&
          other.effectiveAt == this.effectiveAt &&
          other.sourceRecordId == this.sourceRecordId &&
          other.hasExplicitUserChoice == this.hasExplicitUserChoice &&
          other.locationLabel == this.locationLabel &&
          other.referenceNumber == this.referenceNumber);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> fingerprint;
  final Value<String> accountId;
  final Value<String?> linkedAccountId;
  final Value<String> flow;
  final Value<int> amountPaise;
  final Value<bool> isDebit;
  final Value<int?> personalSharePaise;
  final Value<int> refundAdjustmentPaise;
  final Value<int> effectivePersonalPaise;
  final Value<bool> transferHoldActive;
  final Value<bool> isDuplicate;
  final Value<String?> duplicateOfId;
  final Value<bool> isCardFundedUpi;
  final Value<String> paymentMethod;
  final Value<String> category;
  final Value<String> payee;
  final Value<String> note;
  final Value<String> tagsJson;
  final Value<DateTime> effectiveAt;
  final Value<String?> sourceRecordId;
  final Value<bool> hasExplicitUserChoice;
  final Value<String?> locationLabel;
  final Value<String?> referenceNumber;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.accountId = const Value.absent(),
    this.linkedAccountId = const Value.absent(),
    this.flow = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.isDebit = const Value.absent(),
    this.personalSharePaise = const Value.absent(),
    this.refundAdjustmentPaise = const Value.absent(),
    this.effectivePersonalPaise = const Value.absent(),
    this.transferHoldActive = const Value.absent(),
    this.isDuplicate = const Value.absent(),
    this.duplicateOfId = const Value.absent(),
    this.isCardFundedUpi = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.category = const Value.absent(),
    this.payee = const Value.absent(),
    this.note = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.effectiveAt = const Value.absent(),
    this.sourceRecordId = const Value.absent(),
    this.hasExplicitUserChoice = const Value.absent(),
    this.locationLabel = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String fingerprint,
    required String accountId,
    this.linkedAccountId = const Value.absent(),
    required String flow,
    required int amountPaise,
    required bool isDebit,
    this.personalSharePaise = const Value.absent(),
    this.refundAdjustmentPaise = const Value.absent(),
    this.effectivePersonalPaise = const Value.absent(),
    this.transferHoldActive = const Value.absent(),
    this.isDuplicate = const Value.absent(),
    this.duplicateOfId = const Value.absent(),
    this.isCardFundedUpi = const Value.absent(),
    required String paymentMethod,
    required String category,
    required String payee,
    this.note = const Value.absent(),
    this.tagsJson = const Value.absent(),
    required DateTime effectiveAt,
    this.sourceRecordId = const Value.absent(),
    this.hasExplicitUserChoice = const Value.absent(),
    this.locationLabel = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fingerprint = Value(fingerprint),
       accountId = Value(accountId),
       flow = Value(flow),
       amountPaise = Value(amountPaise),
       isDebit = Value(isDebit),
       paymentMethod = Value(paymentMethod),
       category = Value(category),
       payee = Value(payee),
       effectiveAt = Value(effectiveAt);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? fingerprint,
    Expression<String>? accountId,
    Expression<String>? linkedAccountId,
    Expression<String>? flow,
    Expression<int>? amountPaise,
    Expression<bool>? isDebit,
    Expression<int>? personalSharePaise,
    Expression<int>? refundAdjustmentPaise,
    Expression<int>? effectivePersonalPaise,
    Expression<bool>? transferHoldActive,
    Expression<bool>? isDuplicate,
    Expression<String>? duplicateOfId,
    Expression<bool>? isCardFundedUpi,
    Expression<String>? paymentMethod,
    Expression<String>? category,
    Expression<String>? payee,
    Expression<String>? note,
    Expression<String>? tagsJson,
    Expression<DateTime>? effectiveAt,
    Expression<String>? sourceRecordId,
    Expression<bool>? hasExplicitUserChoice,
    Expression<String>? locationLabel,
    Expression<String>? referenceNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (accountId != null) 'account_id': accountId,
      if (linkedAccountId != null) 'linked_account_id': linkedAccountId,
      if (flow != null) 'flow': flow,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (isDebit != null) 'is_debit': isDebit,
      if (personalSharePaise != null)
        'personal_share_paise': personalSharePaise,
      if (refundAdjustmentPaise != null)
        'refund_adjustment_paise': refundAdjustmentPaise,
      if (effectivePersonalPaise != null)
        'effective_personal_paise': effectivePersonalPaise,
      if (transferHoldActive != null)
        'transfer_hold_active': transferHoldActive,
      if (isDuplicate != null) 'is_duplicate': isDuplicate,
      if (duplicateOfId != null) 'duplicate_of_id': duplicateOfId,
      if (isCardFundedUpi != null) 'is_card_funded_upi': isCardFundedUpi,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (category != null) 'category': category,
      if (payee != null) 'payee': payee,
      if (note != null) 'note': note,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (effectiveAt != null) 'effective_at': effectiveAt,
      if (sourceRecordId != null) 'source_record_id': sourceRecordId,
      if (hasExplicitUserChoice != null)
        'has_explicit_user_choice': hasExplicitUserChoice,
      if (locationLabel != null) 'location_label': locationLabel,
      if (referenceNumber != null) 'reference_number': referenceNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? fingerprint,
    Value<String>? accountId,
    Value<String?>? linkedAccountId,
    Value<String>? flow,
    Value<int>? amountPaise,
    Value<bool>? isDebit,
    Value<int?>? personalSharePaise,
    Value<int>? refundAdjustmentPaise,
    Value<int>? effectivePersonalPaise,
    Value<bool>? transferHoldActive,
    Value<bool>? isDuplicate,
    Value<String?>? duplicateOfId,
    Value<bool>? isCardFundedUpi,
    Value<String>? paymentMethod,
    Value<String>? category,
    Value<String>? payee,
    Value<String>? note,
    Value<String>? tagsJson,
    Value<DateTime>? effectiveAt,
    Value<String?>? sourceRecordId,
    Value<bool>? hasExplicitUserChoice,
    Value<String?>? locationLabel,
    Value<String?>? referenceNumber,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      fingerprint: fingerprint ?? this.fingerprint,
      accountId: accountId ?? this.accountId,
      linkedAccountId: linkedAccountId ?? this.linkedAccountId,
      flow: flow ?? this.flow,
      amountPaise: amountPaise ?? this.amountPaise,
      isDebit: isDebit ?? this.isDebit,
      personalSharePaise: personalSharePaise ?? this.personalSharePaise,
      refundAdjustmentPaise:
          refundAdjustmentPaise ?? this.refundAdjustmentPaise,
      effectivePersonalPaise:
          effectivePersonalPaise ?? this.effectivePersonalPaise,
      transferHoldActive: transferHoldActive ?? this.transferHoldActive,
      isDuplicate: isDuplicate ?? this.isDuplicate,
      duplicateOfId: duplicateOfId ?? this.duplicateOfId,
      isCardFundedUpi: isCardFundedUpi ?? this.isCardFundedUpi,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      category: category ?? this.category,
      payee: payee ?? this.payee,
      note: note ?? this.note,
      tagsJson: tagsJson ?? this.tagsJson,
      effectiveAt: effectiveAt ?? this.effectiveAt,
      sourceRecordId: sourceRecordId ?? this.sourceRecordId,
      hasExplicitUserChoice:
          hasExplicitUserChoice ?? this.hasExplicitUserChoice,
      locationLabel: locationLabel ?? this.locationLabel,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (linkedAccountId.present) {
      map['linked_account_id'] = Variable<String>(linkedAccountId.value);
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (isDebit.present) {
      map['is_debit'] = Variable<bool>(isDebit.value);
    }
    if (personalSharePaise.present) {
      map['personal_share_paise'] = Variable<int>(personalSharePaise.value);
    }
    if (refundAdjustmentPaise.present) {
      map['refund_adjustment_paise'] = Variable<int>(
        refundAdjustmentPaise.value,
      );
    }
    if (effectivePersonalPaise.present) {
      map['effective_personal_paise'] = Variable<int>(
        effectivePersonalPaise.value,
      );
    }
    if (transferHoldActive.present) {
      map['transfer_hold_active'] = Variable<bool>(transferHoldActive.value);
    }
    if (isDuplicate.present) {
      map['is_duplicate'] = Variable<bool>(isDuplicate.value);
    }
    if (duplicateOfId.present) {
      map['duplicate_of_id'] = Variable<String>(duplicateOfId.value);
    }
    if (isCardFundedUpi.present) {
      map['is_card_funded_upi'] = Variable<bool>(isCardFundedUpi.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (payee.present) {
      map['payee'] = Variable<String>(payee.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (effectiveAt.present) {
      map['effective_at'] = Variable<DateTime>(effectiveAt.value);
    }
    if (sourceRecordId.present) {
      map['source_record_id'] = Variable<String>(sourceRecordId.value);
    }
    if (hasExplicitUserChoice.present) {
      map['has_explicit_user_choice'] = Variable<bool>(
        hasExplicitUserChoice.value,
      );
    }
    if (locationLabel.present) {
      map['location_label'] = Variable<String>(locationLabel.value);
    }
    if (referenceNumber.present) {
      map['reference_number'] = Variable<String>(referenceNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('accountId: $accountId, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('flow: $flow, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('isDebit: $isDebit, ')
          ..write('personalSharePaise: $personalSharePaise, ')
          ..write('refundAdjustmentPaise: $refundAdjustmentPaise, ')
          ..write('effectivePersonalPaise: $effectivePersonalPaise, ')
          ..write('transferHoldActive: $transferHoldActive, ')
          ..write('isDuplicate: $isDuplicate, ')
          ..write('duplicateOfId: $duplicateOfId, ')
          ..write('isCardFundedUpi: $isCardFundedUpi, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('category: $category, ')
          ..write('payee: $payee, ')
          ..write('note: $note, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('effectiveAt: $effectiveAt, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('hasExplicitUserChoice: $hasExplicitUserChoice, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyJournalEntriesTable extends DailyJournalEntries
    with TableInfo<$DailyJournalEntriesTable, DailyJournalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyJournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldNameMeta = const VerificationMeta(
    'fieldName',
  );
  @override
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
    'field_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousValueMeta = const VerificationMeta(
    'previousValue',
  );
  @override
  late final GeneratedColumn<String> previousValue = GeneratedColumn<String>(
    'previous_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newValueMeta = const VerificationMeta(
    'newValue',
  );
  @override
  late final GeneratedColumn<String> newValue = GeneratedColumn<String>(
    'new_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transactionId,
    fieldName,
    previousValue,
    newValue,
    editedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyJournalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('field_name')) {
      context.handle(
        _fieldNameMeta,
        fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldNameMeta);
    }
    if (data.containsKey('previous_value')) {
      context.handle(
        _previousValueMeta,
        previousValue.isAcceptableOrUnknown(
          data['previous_value']!,
          _previousValueMeta,
        ),
      );
    }
    if (data.containsKey('new_value')) {
      context.handle(
        _newValueMeta,
        newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyJournalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyJournalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      fieldName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_name'],
      )!,
      previousValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_value'],
      ),
      newValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_value'],
      ),
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      )!,
    );
  }

  @override
  $DailyJournalEntriesTable createAlias(String alias) {
    return $DailyJournalEntriesTable(attachedDatabase, alias);
  }
}

class DailyJournalRow extends DataClass implements Insertable<DailyJournalRow> {
  final String id;
  final String transactionId;
  final String fieldName;
  final String? previousValue;
  final String? newValue;
  final DateTime editedAt;
  const DailyJournalRow({
    required this.id,
    required this.transactionId,
    required this.fieldName,
    this.previousValue,
    this.newValue,
    required this.editedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    map['field_name'] = Variable<String>(fieldName);
    if (!nullToAbsent || previousValue != null) {
      map['previous_value'] = Variable<String>(previousValue);
    }
    if (!nullToAbsent || newValue != null) {
      map['new_value'] = Variable<String>(newValue);
    }
    map['edited_at'] = Variable<DateTime>(editedAt);
    return map;
  }

  DailyJournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return DailyJournalEntriesCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      fieldName: Value(fieldName),
      previousValue: previousValue == null && nullToAbsent
          ? const Value.absent()
          : Value(previousValue),
      newValue: newValue == null && nullToAbsent
          ? const Value.absent()
          : Value(newValue),
      editedAt: Value(editedAt),
    );
  }

  factory DailyJournalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyJournalRow(
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      fieldName: serializer.fromJson<String>(json['fieldName']),
      previousValue: serializer.fromJson<String?>(json['previousValue']),
      newValue: serializer.fromJson<String?>(json['newValue']),
      editedAt: serializer.fromJson<DateTime>(json['editedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transactionId': serializer.toJson<String>(transactionId),
      'fieldName': serializer.toJson<String>(fieldName),
      'previousValue': serializer.toJson<String?>(previousValue),
      'newValue': serializer.toJson<String?>(newValue),
      'editedAt': serializer.toJson<DateTime>(editedAt),
    };
  }

  DailyJournalRow copyWith({
    String? id,
    String? transactionId,
    String? fieldName,
    Value<String?> previousValue = const Value.absent(),
    Value<String?> newValue = const Value.absent(),
    DateTime? editedAt,
  }) => DailyJournalRow(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    fieldName: fieldName ?? this.fieldName,
    previousValue: previousValue.present
        ? previousValue.value
        : this.previousValue,
    newValue: newValue.present ? newValue.value : this.newValue,
    editedAt: editedAt ?? this.editedAt,
  );
  DailyJournalRow copyWithCompanion(DailyJournalEntriesCompanion data) {
    return DailyJournalRow(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      previousValue: data.previousValue.present
          ? data.previousValue.value
          : this.previousValue,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyJournalRow(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('fieldName: $fieldName, ')
          ..write('previousValue: $previousValue, ')
          ..write('newValue: $newValue, ')
          ..write('editedAt: $editedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    transactionId,
    fieldName,
    previousValue,
    newValue,
    editedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyJournalRow &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.fieldName == this.fieldName &&
          other.previousValue == this.previousValue &&
          other.newValue == this.newValue &&
          other.editedAt == this.editedAt);
}

class DailyJournalEntriesCompanion extends UpdateCompanion<DailyJournalRow> {
  final Value<String> id;
  final Value<String> transactionId;
  final Value<String> fieldName;
  final Value<String?> previousValue;
  final Value<String?> newValue;
  final Value<DateTime> editedAt;
  final Value<int> rowid;
  const DailyJournalEntriesCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.previousValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyJournalEntriesCompanion.insert({
    required String id,
    required String transactionId,
    required String fieldName,
    this.previousValue = const Value.absent(),
    this.newValue = const Value.absent(),
    required DateTime editedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       transactionId = Value(transactionId),
       fieldName = Value(fieldName),
       editedAt = Value(editedAt);
  static Insertable<DailyJournalRow> custom({
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<String>? fieldName,
    Expression<String>? previousValue,
    Expression<String>? newValue,
    Expression<DateTime>? editedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (fieldName != null) 'field_name': fieldName,
      if (previousValue != null) 'previous_value': previousValue,
      if (newValue != null) 'new_value': newValue,
      if (editedAt != null) 'edited_at': editedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyJournalEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? transactionId,
    Value<String>? fieldName,
    Value<String?>? previousValue,
    Value<String?>? newValue,
    Value<DateTime>? editedAt,
    Value<int>? rowid,
  }) {
    return DailyJournalEntriesCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      fieldName: fieldName ?? this.fieldName,
      previousValue: previousValue ?? this.previousValue,
      newValue: newValue ?? this.newValue,
      editedAt: editedAt ?? this.editedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (previousValue.present) {
      map['previous_value'] = Variable<String>(previousValue.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<String>(newValue.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyJournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('fieldName: $fieldName, ')
          ..write('previousValue: $previousValue, ')
          ..write('newValue: $newValue, ')
          ..write('editedAt: $editedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayeeRulesTable extends PayeeRules
    with TableInfo<$PayeeRulesTable, PayeeRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayeeRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payeePatternMeta = const VerificationMeta(
    'payeePattern',
  );
  @override
  late final GeneratedColumn<String> payeePattern = GeneratedColumn<String>(
    'payee_pattern',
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
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    payeePattern,
    category,
    flow,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payee_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<PayeeRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payee_pattern')) {
      context.handle(
        _payeePatternMeta,
        payeePattern.isAcceptableOrUnknown(
          data['payee_pattern']!,
          _payeePatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payeePatternMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    } else if (isInserting) {
      context.missing(_flowMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayeeRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayeeRuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payeePattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee_pattern'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PayeeRulesTable createAlias(String alias) {
    return $PayeeRulesTable(attachedDatabase, alias);
  }
}

class PayeeRuleRow extends DataClass implements Insertable<PayeeRuleRow> {
  final String id;
  final String payeePattern;
  final String category;
  final String flow;
  final DateTime updatedAt;
  const PayeeRuleRow({
    required this.id,
    required this.payeePattern,
    required this.category,
    required this.flow,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payee_pattern'] = Variable<String>(payeePattern);
    map['category'] = Variable<String>(category);
    map['flow'] = Variable<String>(flow);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PayeeRulesCompanion toCompanion(bool nullToAbsent) {
    return PayeeRulesCompanion(
      id: Value(id),
      payeePattern: Value(payeePattern),
      category: Value(category),
      flow: Value(flow),
      updatedAt: Value(updatedAt),
    );
  }

  factory PayeeRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayeeRuleRow(
      id: serializer.fromJson<String>(json['id']),
      payeePattern: serializer.fromJson<String>(json['payeePattern']),
      category: serializer.fromJson<String>(json['category']),
      flow: serializer.fromJson<String>(json['flow']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payeePattern': serializer.toJson<String>(payeePattern),
      'category': serializer.toJson<String>(category),
      'flow': serializer.toJson<String>(flow),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PayeeRuleRow copyWith({
    String? id,
    String? payeePattern,
    String? category,
    String? flow,
    DateTime? updatedAt,
  }) => PayeeRuleRow(
    id: id ?? this.id,
    payeePattern: payeePattern ?? this.payeePattern,
    category: category ?? this.category,
    flow: flow ?? this.flow,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PayeeRuleRow copyWithCompanion(PayeeRulesCompanion data) {
    return PayeeRuleRow(
      id: data.id.present ? data.id.value : this.id,
      payeePattern: data.payeePattern.present
          ? data.payeePattern.value
          : this.payeePattern,
      category: data.category.present ? data.category.value : this.category,
      flow: data.flow.present ? data.flow.value : this.flow,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayeeRuleRow(')
          ..write('id: $id, ')
          ..write('payeePattern: $payeePattern, ')
          ..write('category: $category, ')
          ..write('flow: $flow, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payeePattern, category, flow, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayeeRuleRow &&
          other.id == this.id &&
          other.payeePattern == this.payeePattern &&
          other.category == this.category &&
          other.flow == this.flow &&
          other.updatedAt == this.updatedAt);
}

class PayeeRulesCompanion extends UpdateCompanion<PayeeRuleRow> {
  final Value<String> id;
  final Value<String> payeePattern;
  final Value<String> category;
  final Value<String> flow;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PayeeRulesCompanion({
    this.id = const Value.absent(),
    this.payeePattern = const Value.absent(),
    this.category = const Value.absent(),
    this.flow = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayeeRulesCompanion.insert({
    required String id,
    required String payeePattern,
    required String category,
    required String flow,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payeePattern = Value(payeePattern),
       category = Value(category),
       flow = Value(flow),
       updatedAt = Value(updatedAt);
  static Insertable<PayeeRuleRow> custom({
    Expression<String>? id,
    Expression<String>? payeePattern,
    Expression<String>? category,
    Expression<String>? flow,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payeePattern != null) 'payee_pattern': payeePattern,
      if (category != null) 'category': category,
      if (flow != null) 'flow': flow,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayeeRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? payeePattern,
    Value<String>? category,
    Value<String>? flow,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PayeeRulesCompanion(
      id: id ?? this.id,
      payeePattern: payeePattern ?? this.payeePattern,
      category: category ?? this.category,
      flow: flow ?? this.flow,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payeePattern.present) {
      map['payee_pattern'] = Variable<String>(payeePattern.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayeeRulesCompanion(')
          ..write('id: $id, ')
          ..write('payeePattern: $payeePattern, ')
          ..write('category: $category, ')
          ..write('flow: $flow, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardStatementsTable extends CardStatements
    with TableInfo<$CardStatementsTable, CardStatementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardStatementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardAccountIdMeta = const VerificationMeta(
    'cardAccountId',
  );
  @override
  late final GeneratedColumn<String> cardAccountId = GeneratedColumn<String>(
    'card_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleStartMeta = const VerificationMeta(
    'cycleStart',
  );
  @override
  late final GeneratedColumn<DateTime> cycleStart = GeneratedColumn<DateTime>(
    'cycle_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleCloseMeta = const VerificationMeta(
    'cycleClose',
  );
  @override
  late final GeneratedColumn<DateTime> cycleClose = GeneratedColumn<DateTime>(
    'cycle_close',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statementBalancePaiseMeta =
      const VerificationMeta('statementBalancePaise');
  @override
  late final GeneratedColumn<int> statementBalancePaise = GeneratedColumn<int>(
    'statement_balance_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minimumDuePaiseMeta = const VerificationMeta(
    'minimumDuePaise',
  );
  @override
  late final GeneratedColumn<int> minimumDuePaise = GeneratedColumn<int>(
    'minimum_due_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aprBpsMeta = const VerificationMeta('aprBps');
  @override
  late final GeneratedColumn<int> aprBps = GeneratedColumn<int>(
    'apr_bps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEmiOfferMeta = const VerificationMeta(
    'isEmiOffer',
  );
  @override
  late final GeneratedColumn<bool> isEmiOffer = GeneratedColumn<bool>(
    'is_emi_offer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_emi_offer" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardAccountId,
    cycleStart,
    cycleClose,
    dueDate,
    statementBalancePaise,
    minimumDuePaise,
    aprBps,
    isEmiOffer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_statements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardStatementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('card_account_id')) {
      context.handle(
        _cardAccountIdMeta,
        cardAccountId.isAcceptableOrUnknown(
          data['card_account_id']!,
          _cardAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cardAccountIdMeta);
    }
    if (data.containsKey('cycle_start')) {
      context.handle(
        _cycleStartMeta,
        cycleStart.isAcceptableOrUnknown(data['cycle_start']!, _cycleStartMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleStartMeta);
    }
    if (data.containsKey('cycle_close')) {
      context.handle(
        _cycleCloseMeta,
        cycleClose.isAcceptableOrUnknown(data['cycle_close']!, _cycleCloseMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleCloseMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('statement_balance_paise')) {
      context.handle(
        _statementBalancePaiseMeta,
        statementBalancePaise.isAcceptableOrUnknown(
          data['statement_balance_paise']!,
          _statementBalancePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementBalancePaiseMeta);
    }
    if (data.containsKey('minimum_due_paise')) {
      context.handle(
        _minimumDuePaiseMeta,
        minimumDuePaise.isAcceptableOrUnknown(
          data['minimum_due_paise']!,
          _minimumDuePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minimumDuePaiseMeta);
    }
    if (data.containsKey('apr_bps')) {
      context.handle(
        _aprBpsMeta,
        aprBps.isAcceptableOrUnknown(data['apr_bps']!, _aprBpsMeta),
      );
    }
    if (data.containsKey('is_emi_offer')) {
      context.handle(
        _isEmiOfferMeta,
        isEmiOffer.isAcceptableOrUnknown(
          data['is_emi_offer']!,
          _isEmiOfferMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardStatementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardStatementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cardAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_account_id'],
      )!,
      cycleStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cycle_start'],
      )!,
      cycleClose: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cycle_close'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      )!,
      statementBalancePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_balance_paise'],
      )!,
      minimumDuePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_due_paise'],
      )!,
      aprBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}apr_bps'],
      ),
      isEmiOffer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_emi_offer'],
      )!,
    );
  }

  @override
  $CardStatementsTable createAlias(String alias) {
    return $CardStatementsTable(attachedDatabase, alias);
  }
}

class CardStatementRow extends DataClass
    implements Insertable<CardStatementRow> {
  final String id;
  final String cardAccountId;
  final DateTime cycleStart;
  final DateTime cycleClose;
  final DateTime dueDate;
  final int statementBalancePaise;
  final int minimumDuePaise;
  final int? aprBps;
  final bool isEmiOffer;
  const CardStatementRow({
    required this.id,
    required this.cardAccountId,
    required this.cycleStart,
    required this.cycleClose,
    required this.dueDate,
    required this.statementBalancePaise,
    required this.minimumDuePaise,
    this.aprBps,
    required this.isEmiOffer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['card_account_id'] = Variable<String>(cardAccountId);
    map['cycle_start'] = Variable<DateTime>(cycleStart);
    map['cycle_close'] = Variable<DateTime>(cycleClose);
    map['due_date'] = Variable<DateTime>(dueDate);
    map['statement_balance_paise'] = Variable<int>(statementBalancePaise);
    map['minimum_due_paise'] = Variable<int>(minimumDuePaise);
    if (!nullToAbsent || aprBps != null) {
      map['apr_bps'] = Variable<int>(aprBps);
    }
    map['is_emi_offer'] = Variable<bool>(isEmiOffer);
    return map;
  }

  CardStatementsCompanion toCompanion(bool nullToAbsent) {
    return CardStatementsCompanion(
      id: Value(id),
      cardAccountId: Value(cardAccountId),
      cycleStart: Value(cycleStart),
      cycleClose: Value(cycleClose),
      dueDate: Value(dueDate),
      statementBalancePaise: Value(statementBalancePaise),
      minimumDuePaise: Value(minimumDuePaise),
      aprBps: aprBps == null && nullToAbsent
          ? const Value.absent()
          : Value(aprBps),
      isEmiOffer: Value(isEmiOffer),
    );
  }

  factory CardStatementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardStatementRow(
      id: serializer.fromJson<String>(json['id']),
      cardAccountId: serializer.fromJson<String>(json['cardAccountId']),
      cycleStart: serializer.fromJson<DateTime>(json['cycleStart']),
      cycleClose: serializer.fromJson<DateTime>(json['cycleClose']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      statementBalancePaise: serializer.fromJson<int>(
        json['statementBalancePaise'],
      ),
      minimumDuePaise: serializer.fromJson<int>(json['minimumDuePaise']),
      aprBps: serializer.fromJson<int?>(json['aprBps']),
      isEmiOffer: serializer.fromJson<bool>(json['isEmiOffer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardAccountId': serializer.toJson<String>(cardAccountId),
      'cycleStart': serializer.toJson<DateTime>(cycleStart),
      'cycleClose': serializer.toJson<DateTime>(cycleClose),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'statementBalancePaise': serializer.toJson<int>(statementBalancePaise),
      'minimumDuePaise': serializer.toJson<int>(minimumDuePaise),
      'aprBps': serializer.toJson<int?>(aprBps),
      'isEmiOffer': serializer.toJson<bool>(isEmiOffer),
    };
  }

  CardStatementRow copyWith({
    String? id,
    String? cardAccountId,
    DateTime? cycleStart,
    DateTime? cycleClose,
    DateTime? dueDate,
    int? statementBalancePaise,
    int? minimumDuePaise,
    Value<int?> aprBps = const Value.absent(),
    bool? isEmiOffer,
  }) => CardStatementRow(
    id: id ?? this.id,
    cardAccountId: cardAccountId ?? this.cardAccountId,
    cycleStart: cycleStart ?? this.cycleStart,
    cycleClose: cycleClose ?? this.cycleClose,
    dueDate: dueDate ?? this.dueDate,
    statementBalancePaise: statementBalancePaise ?? this.statementBalancePaise,
    minimumDuePaise: minimumDuePaise ?? this.minimumDuePaise,
    aprBps: aprBps.present ? aprBps.value : this.aprBps,
    isEmiOffer: isEmiOffer ?? this.isEmiOffer,
  );
  CardStatementRow copyWithCompanion(CardStatementsCompanion data) {
    return CardStatementRow(
      id: data.id.present ? data.id.value : this.id,
      cardAccountId: data.cardAccountId.present
          ? data.cardAccountId.value
          : this.cardAccountId,
      cycleStart: data.cycleStart.present
          ? data.cycleStart.value
          : this.cycleStart,
      cycleClose: data.cycleClose.present
          ? data.cycleClose.value
          : this.cycleClose,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      statementBalancePaise: data.statementBalancePaise.present
          ? data.statementBalancePaise.value
          : this.statementBalancePaise,
      minimumDuePaise: data.minimumDuePaise.present
          ? data.minimumDuePaise.value
          : this.minimumDuePaise,
      aprBps: data.aprBps.present ? data.aprBps.value : this.aprBps,
      isEmiOffer: data.isEmiOffer.present
          ? data.isEmiOffer.value
          : this.isEmiOffer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardStatementRow(')
          ..write('id: $id, ')
          ..write('cardAccountId: $cardAccountId, ')
          ..write('cycleStart: $cycleStart, ')
          ..write('cycleClose: $cycleClose, ')
          ..write('dueDate: $dueDate, ')
          ..write('statementBalancePaise: $statementBalancePaise, ')
          ..write('minimumDuePaise: $minimumDuePaise, ')
          ..write('aprBps: $aprBps, ')
          ..write('isEmiOffer: $isEmiOffer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardAccountId,
    cycleStart,
    cycleClose,
    dueDate,
    statementBalancePaise,
    minimumDuePaise,
    aprBps,
    isEmiOffer,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardStatementRow &&
          other.id == this.id &&
          other.cardAccountId == this.cardAccountId &&
          other.cycleStart == this.cycleStart &&
          other.cycleClose == this.cycleClose &&
          other.dueDate == this.dueDate &&
          other.statementBalancePaise == this.statementBalancePaise &&
          other.minimumDuePaise == this.minimumDuePaise &&
          other.aprBps == this.aprBps &&
          other.isEmiOffer == this.isEmiOffer);
}

class CardStatementsCompanion extends UpdateCompanion<CardStatementRow> {
  final Value<String> id;
  final Value<String> cardAccountId;
  final Value<DateTime> cycleStart;
  final Value<DateTime> cycleClose;
  final Value<DateTime> dueDate;
  final Value<int> statementBalancePaise;
  final Value<int> minimumDuePaise;
  final Value<int?> aprBps;
  final Value<bool> isEmiOffer;
  final Value<int> rowid;
  const CardStatementsCompanion({
    this.id = const Value.absent(),
    this.cardAccountId = const Value.absent(),
    this.cycleStart = const Value.absent(),
    this.cycleClose = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.statementBalancePaise = const Value.absent(),
    this.minimumDuePaise = const Value.absent(),
    this.aprBps = const Value.absent(),
    this.isEmiOffer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardStatementsCompanion.insert({
    required String id,
    required String cardAccountId,
    required DateTime cycleStart,
    required DateTime cycleClose,
    required DateTime dueDate,
    required int statementBalancePaise,
    required int minimumDuePaise,
    this.aprBps = const Value.absent(),
    this.isEmiOffer = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cardAccountId = Value(cardAccountId),
       cycleStart = Value(cycleStart),
       cycleClose = Value(cycleClose),
       dueDate = Value(dueDate),
       statementBalancePaise = Value(statementBalancePaise),
       minimumDuePaise = Value(minimumDuePaise);
  static Insertable<CardStatementRow> custom({
    Expression<String>? id,
    Expression<String>? cardAccountId,
    Expression<DateTime>? cycleStart,
    Expression<DateTime>? cycleClose,
    Expression<DateTime>? dueDate,
    Expression<int>? statementBalancePaise,
    Expression<int>? minimumDuePaise,
    Expression<int>? aprBps,
    Expression<bool>? isEmiOffer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardAccountId != null) 'card_account_id': cardAccountId,
      if (cycleStart != null) 'cycle_start': cycleStart,
      if (cycleClose != null) 'cycle_close': cycleClose,
      if (dueDate != null) 'due_date': dueDate,
      if (statementBalancePaise != null)
        'statement_balance_paise': statementBalancePaise,
      if (minimumDuePaise != null) 'minimum_due_paise': minimumDuePaise,
      if (aprBps != null) 'apr_bps': aprBps,
      if (isEmiOffer != null) 'is_emi_offer': isEmiOffer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardStatementsCompanion copyWith({
    Value<String>? id,
    Value<String>? cardAccountId,
    Value<DateTime>? cycleStart,
    Value<DateTime>? cycleClose,
    Value<DateTime>? dueDate,
    Value<int>? statementBalancePaise,
    Value<int>? minimumDuePaise,
    Value<int?>? aprBps,
    Value<bool>? isEmiOffer,
    Value<int>? rowid,
  }) {
    return CardStatementsCompanion(
      id: id ?? this.id,
      cardAccountId: cardAccountId ?? this.cardAccountId,
      cycleStart: cycleStart ?? this.cycleStart,
      cycleClose: cycleClose ?? this.cycleClose,
      dueDate: dueDate ?? this.dueDate,
      statementBalancePaise:
          statementBalancePaise ?? this.statementBalancePaise,
      minimumDuePaise: minimumDuePaise ?? this.minimumDuePaise,
      aprBps: aprBps ?? this.aprBps,
      isEmiOffer: isEmiOffer ?? this.isEmiOffer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cardAccountId.present) {
      map['card_account_id'] = Variable<String>(cardAccountId.value);
    }
    if (cycleStart.present) {
      map['cycle_start'] = Variable<DateTime>(cycleStart.value);
    }
    if (cycleClose.present) {
      map['cycle_close'] = Variable<DateTime>(cycleClose.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (statementBalancePaise.present) {
      map['statement_balance_paise'] = Variable<int>(
        statementBalancePaise.value,
      );
    }
    if (minimumDuePaise.present) {
      map['minimum_due_paise'] = Variable<int>(minimumDuePaise.value);
    }
    if (aprBps.present) {
      map['apr_bps'] = Variable<int>(aprBps.value);
    }
    if (isEmiOffer.present) {
      map['is_emi_offer'] = Variable<bool>(isEmiOffer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardStatementsCompanion(')
          ..write('id: $id, ')
          ..write('cardAccountId: $cardAccountId, ')
          ..write('cycleStart: $cycleStart, ')
          ..write('cycleClose: $cycleClose, ')
          ..write('dueDate: $dueDate, ')
          ..write('statementBalancePaise: $statementBalancePaise, ')
          ..write('minimumDuePaise: $minimumDuePaise, ')
          ..write('aprBps: $aprBps, ')
          ..write('isEmiOffer: $isEmiOffer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommitmentsTable extends Commitments
    with TableInfo<$CommitmentsTable, CommitmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommitmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  );
  static const VerificationMeta _cardAccountIdMeta = const VerificationMeta(
    'cardAccountId',
  );
  @override
  late final GeneratedColumn<String> cardAccountId = GeneratedColumn<String>(
    'card_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isIncludedMeta = const VerificationMeta(
    'isIncluded',
  );
  @override
  late final GeneratedColumn<bool> isIncluded = GeneratedColumn<bool>(
    'is_included',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_included" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _matchedTransactionIdMeta =
      const VerificationMeta('matchedTransactionId');
  @override
  late final GeneratedColumn<String> matchedTransactionId =
      GeneratedColumn<String>(
        'matched_transaction_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isReminderOnlyMeta = const VerificationMeta(
    'isReminderOnly',
  );
  @override
  late final GeneratedColumn<bool> isReminderOnly = GeneratedColumn<bool>(
    'is_reminder_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_reminder_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isEstimateMeta = const VerificationMeta(
    'isEstimate',
  );
  @override
  late final GeneratedColumn<bool> isEstimate = GeneratedColumn<bool>(
    'is_estimate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_estimate" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isUncertainMatchMeta = const VerificationMeta(
    'isUncertainMatch',
  );
  @override
  late final GeneratedColumn<bool> isUncertainMatch = GeneratedColumn<bool>(
    'is_uncertain_match',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_uncertain_match" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ONCE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    amountPaise,
    dueAt,
    category,
    accountId,
    cardAccountId,
    isIncluded,
    matchedTransactionId,
    isReminderOnly,
    isEstimate,
    isUncertainMatch,
    frequency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commitments';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommitmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('card_account_id')) {
      context.handle(
        _cardAccountIdMeta,
        cardAccountId.isAcceptableOrUnknown(
          data['card_account_id']!,
          _cardAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('is_included')) {
      context.handle(
        _isIncludedMeta,
        isIncluded.isAcceptableOrUnknown(data['is_included']!, _isIncludedMeta),
      );
    }
    if (data.containsKey('matched_transaction_id')) {
      context.handle(
        _matchedTransactionIdMeta,
        matchedTransactionId.isAcceptableOrUnknown(
          data['matched_transaction_id']!,
          _matchedTransactionIdMeta,
        ),
      );
    }
    if (data.containsKey('is_reminder_only')) {
      context.handle(
        _isReminderOnlyMeta,
        isReminderOnly.isAcceptableOrUnknown(
          data['is_reminder_only']!,
          _isReminderOnlyMeta,
        ),
      );
    }
    if (data.containsKey('is_estimate')) {
      context.handle(
        _isEstimateMeta,
        isEstimate.isAcceptableOrUnknown(data['is_estimate']!, _isEstimateMeta),
      );
    }
    if (data.containsKey('is_uncertain_match')) {
      context.handle(
        _isUncertainMatchMeta,
        isUncertainMatch.isAcceptableOrUnknown(
          data['is_uncertain_match']!,
          _isUncertainMatchMeta,
        ),
      );
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommitmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommitmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      cardAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_account_id'],
      ),
      isIncluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_included'],
      )!,
      matchedTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_transaction_id'],
      ),
      isReminderOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_reminder_only'],
      )!,
      isEstimate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_estimate'],
      )!,
      isUncertainMatch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_uncertain_match'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
    );
  }

  @override
  $CommitmentsTable createAlias(String alias) {
    return $CommitmentsTable(attachedDatabase, alias);
  }
}

class CommitmentRow extends DataClass implements Insertable<CommitmentRow> {
  final String id;
  final String title;
  final int amountPaise;
  final DateTime dueAt;
  final String category;
  final String? accountId;
  final String? cardAccountId;
  final bool isIncluded;
  final String? matchedTransactionId;
  final bool isReminderOnly;
  final bool isEstimate;
  final bool isUncertainMatch;
  final String frequency;
  const CommitmentRow({
    required this.id,
    required this.title,
    required this.amountPaise,
    required this.dueAt,
    required this.category,
    this.accountId,
    this.cardAccountId,
    required this.isIncluded,
    this.matchedTransactionId,
    required this.isReminderOnly,
    required this.isEstimate,
    required this.isUncertainMatch,
    required this.frequency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['due_at'] = Variable<DateTime>(dueAt);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || cardAccountId != null) {
      map['card_account_id'] = Variable<String>(cardAccountId);
    }
    map['is_included'] = Variable<bool>(isIncluded);
    if (!nullToAbsent || matchedTransactionId != null) {
      map['matched_transaction_id'] = Variable<String>(matchedTransactionId);
    }
    map['is_reminder_only'] = Variable<bool>(isReminderOnly);
    map['is_estimate'] = Variable<bool>(isEstimate);
    map['is_uncertain_match'] = Variable<bool>(isUncertainMatch);
    map['frequency'] = Variable<String>(frequency);
    return map;
  }

  CommitmentsCompanion toCompanion(bool nullToAbsent) {
    return CommitmentsCompanion(
      id: Value(id),
      title: Value(title),
      amountPaise: Value(amountPaise),
      dueAt: Value(dueAt),
      category: Value(category),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      cardAccountId: cardAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardAccountId),
      isIncluded: Value(isIncluded),
      matchedTransactionId: matchedTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedTransactionId),
      isReminderOnly: Value(isReminderOnly),
      isEstimate: Value(isEstimate),
      isUncertainMatch: Value(isUncertainMatch),
      frequency: Value(frequency),
    );
  }

  factory CommitmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommitmentRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      category: serializer.fromJson<String>(json['category']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      cardAccountId: serializer.fromJson<String?>(json['cardAccountId']),
      isIncluded: serializer.fromJson<bool>(json['isIncluded']),
      matchedTransactionId: serializer.fromJson<String?>(
        json['matchedTransactionId'],
      ),
      isReminderOnly: serializer.fromJson<bool>(json['isReminderOnly']),
      isEstimate: serializer.fromJson<bool>(json['isEstimate']),
      isUncertainMatch: serializer.fromJson<bool>(json['isUncertainMatch']),
      frequency: serializer.fromJson<String>(json['frequency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'category': serializer.toJson<String>(category),
      'accountId': serializer.toJson<String?>(accountId),
      'cardAccountId': serializer.toJson<String?>(cardAccountId),
      'isIncluded': serializer.toJson<bool>(isIncluded),
      'matchedTransactionId': serializer.toJson<String?>(matchedTransactionId),
      'isReminderOnly': serializer.toJson<bool>(isReminderOnly),
      'isEstimate': serializer.toJson<bool>(isEstimate),
      'isUncertainMatch': serializer.toJson<bool>(isUncertainMatch),
      'frequency': serializer.toJson<String>(frequency),
    };
  }

  CommitmentRow copyWith({
    String? id,
    String? title,
    int? amountPaise,
    DateTime? dueAt,
    String? category,
    Value<String?> accountId = const Value.absent(),
    Value<String?> cardAccountId = const Value.absent(),
    bool? isIncluded,
    Value<String?> matchedTransactionId = const Value.absent(),
    bool? isReminderOnly,
    bool? isEstimate,
    bool? isUncertainMatch,
    String? frequency,
  }) => CommitmentRow(
    id: id ?? this.id,
    title: title ?? this.title,
    amountPaise: amountPaise ?? this.amountPaise,
    dueAt: dueAt ?? this.dueAt,
    category: category ?? this.category,
    accountId: accountId.present ? accountId.value : this.accountId,
    cardAccountId: cardAccountId.present
        ? cardAccountId.value
        : this.cardAccountId,
    isIncluded: isIncluded ?? this.isIncluded,
    matchedTransactionId: matchedTransactionId.present
        ? matchedTransactionId.value
        : this.matchedTransactionId,
    isReminderOnly: isReminderOnly ?? this.isReminderOnly,
    isEstimate: isEstimate ?? this.isEstimate,
    isUncertainMatch: isUncertainMatch ?? this.isUncertainMatch,
    frequency: frequency ?? this.frequency,
  );
  CommitmentRow copyWithCompanion(CommitmentsCompanion data) {
    return CommitmentRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      category: data.category.present ? data.category.value : this.category,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      cardAccountId: data.cardAccountId.present
          ? data.cardAccountId.value
          : this.cardAccountId,
      isIncluded: data.isIncluded.present
          ? data.isIncluded.value
          : this.isIncluded,
      matchedTransactionId: data.matchedTransactionId.present
          ? data.matchedTransactionId.value
          : this.matchedTransactionId,
      isReminderOnly: data.isReminderOnly.present
          ? data.isReminderOnly.value
          : this.isReminderOnly,
      isEstimate: data.isEstimate.present
          ? data.isEstimate.value
          : this.isEstimate,
      isUncertainMatch: data.isUncertainMatch.present
          ? data.isUncertainMatch.value
          : this.isUncertainMatch,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('dueAt: $dueAt, ')
          ..write('category: $category, ')
          ..write('accountId: $accountId, ')
          ..write('cardAccountId: $cardAccountId, ')
          ..write('isIncluded: $isIncluded, ')
          ..write('matchedTransactionId: $matchedTransactionId, ')
          ..write('isReminderOnly: $isReminderOnly, ')
          ..write('isEstimate: $isEstimate, ')
          ..write('isUncertainMatch: $isUncertainMatch, ')
          ..write('frequency: $frequency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    amountPaise,
    dueAt,
    category,
    accountId,
    cardAccountId,
    isIncluded,
    matchedTransactionId,
    isReminderOnly,
    isEstimate,
    isUncertainMatch,
    frequency,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommitmentRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.amountPaise == this.amountPaise &&
          other.dueAt == this.dueAt &&
          other.category == this.category &&
          other.accountId == this.accountId &&
          other.cardAccountId == this.cardAccountId &&
          other.isIncluded == this.isIncluded &&
          other.matchedTransactionId == this.matchedTransactionId &&
          other.isReminderOnly == this.isReminderOnly &&
          other.isEstimate == this.isEstimate &&
          other.isUncertainMatch == this.isUncertainMatch &&
          other.frequency == this.frequency);
}

class CommitmentsCompanion extends UpdateCompanion<CommitmentRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> amountPaise;
  final Value<DateTime> dueAt;
  final Value<String> category;
  final Value<String?> accountId;
  final Value<String?> cardAccountId;
  final Value<bool> isIncluded;
  final Value<String?> matchedTransactionId;
  final Value<bool> isReminderOnly;
  final Value<bool> isEstimate;
  final Value<bool> isUncertainMatch;
  final Value<String> frequency;
  final Value<int> rowid;
  const CommitmentsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.category = const Value.absent(),
    this.accountId = const Value.absent(),
    this.cardAccountId = const Value.absent(),
    this.isIncluded = const Value.absent(),
    this.matchedTransactionId = const Value.absent(),
    this.isReminderOnly = const Value.absent(),
    this.isEstimate = const Value.absent(),
    this.isUncertainMatch = const Value.absent(),
    this.frequency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommitmentsCompanion.insert({
    required String id,
    required String title,
    required int amountPaise,
    required DateTime dueAt,
    required String category,
    this.accountId = const Value.absent(),
    this.cardAccountId = const Value.absent(),
    this.isIncluded = const Value.absent(),
    this.matchedTransactionId = const Value.absent(),
    this.isReminderOnly = const Value.absent(),
    this.isEstimate = const Value.absent(),
    this.isUncertainMatch = const Value.absent(),
    this.frequency = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       amountPaise = Value(amountPaise),
       dueAt = Value(dueAt),
       category = Value(category);
  static Insertable<CommitmentRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? amountPaise,
    Expression<DateTime>? dueAt,
    Expression<String>? category,
    Expression<String>? accountId,
    Expression<String>? cardAccountId,
    Expression<bool>? isIncluded,
    Expression<String>? matchedTransactionId,
    Expression<bool>? isReminderOnly,
    Expression<bool>? isEstimate,
    Expression<bool>? isUncertainMatch,
    Expression<String>? frequency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (dueAt != null) 'due_at': dueAt,
      if (category != null) 'category': category,
      if (accountId != null) 'account_id': accountId,
      if (cardAccountId != null) 'card_account_id': cardAccountId,
      if (isIncluded != null) 'is_included': isIncluded,
      if (matchedTransactionId != null)
        'matched_transaction_id': matchedTransactionId,
      if (isReminderOnly != null) 'is_reminder_only': isReminderOnly,
      if (isEstimate != null) 'is_estimate': isEstimate,
      if (isUncertainMatch != null) 'is_uncertain_match': isUncertainMatch,
      if (frequency != null) 'frequency': frequency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommitmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? amountPaise,
    Value<DateTime>? dueAt,
    Value<String>? category,
    Value<String?>? accountId,
    Value<String?>? cardAccountId,
    Value<bool>? isIncluded,
    Value<String?>? matchedTransactionId,
    Value<bool>? isReminderOnly,
    Value<bool>? isEstimate,
    Value<bool>? isUncertainMatch,
    Value<String>? frequency,
    Value<int>? rowid,
  }) {
    return CommitmentsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      amountPaise: amountPaise ?? this.amountPaise,
      dueAt: dueAt ?? this.dueAt,
      category: category ?? this.category,
      accountId: accountId ?? this.accountId,
      cardAccountId: cardAccountId ?? this.cardAccountId,
      isIncluded: isIncluded ?? this.isIncluded,
      matchedTransactionId: matchedTransactionId ?? this.matchedTransactionId,
      isReminderOnly: isReminderOnly ?? this.isReminderOnly,
      isEstimate: isEstimate ?? this.isEstimate,
      isUncertainMatch: isUncertainMatch ?? this.isUncertainMatch,
      frequency: frequency ?? this.frequency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (cardAccountId.present) {
      map['card_account_id'] = Variable<String>(cardAccountId.value);
    }
    if (isIncluded.present) {
      map['is_included'] = Variable<bool>(isIncluded.value);
    }
    if (matchedTransactionId.present) {
      map['matched_transaction_id'] = Variable<String>(
        matchedTransactionId.value,
      );
    }
    if (isReminderOnly.present) {
      map['is_reminder_only'] = Variable<bool>(isReminderOnly.value);
    }
    if (isEstimate.present) {
      map['is_estimate'] = Variable<bool>(isEstimate.value);
    }
    if (isUncertainMatch.present) {
      map['is_uncertain_match'] = Variable<bool>(isUncertainMatch.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('dueAt: $dueAt, ')
          ..write('category: $category, ')
          ..write('accountId: $accountId, ')
          ..write('cardAccountId: $cardAccountId, ')
          ..write('isIncluded: $isIncluded, ')
          ..write('matchedTransactionId: $matchedTransactionId, ')
          ..write('isReminderOnly: $isReminderOnly, ')
          ..write('isEstimate: $isEstimate, ')
          ..write('isUncertainMatch: $isUncertainMatch, ')
          ..write('frequency: $frequency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripsTable extends Trips with TableInfo<$TripsTable, TripRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _participantsJsonMeta = const VerificationMeta(
    'participantsJson',
  );
  @override
  late final GeneratedColumn<String> participantsJson = GeneratedColumn<String>(
    'participants_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSettledMeta = const VerificationMeta(
    'isSettled',
  );
  @override
  late final GeneratedColumn<bool> isSettled = GeneratedColumn<bool>(
    'is_settled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_settled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    participantsJson,
    createdAt,
    isSettled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('participants_json')) {
      context.handle(
        _participantsJsonMeta,
        participantsJson.isAcceptableOrUnknown(
          data['participants_json']!,
          _participantsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_participantsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_settled')) {
      context.handle(
        _isSettledMeta,
        isSettled.isAcceptableOrUnknown(data['is_settled']!, _isSettledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      participantsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}participants_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isSettled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_settled'],
      )!,
    );
  }

  @override
  $TripsTable createAlias(String alias) {
    return $TripsTable(attachedDatabase, alias);
  }
}

class TripRow extends DataClass implements Insertable<TripRow> {
  final String id;
  final String name;
  final String participantsJson;
  final DateTime createdAt;
  final bool isSettled;
  const TripRow({
    required this.id,
    required this.name,
    required this.participantsJson,
    required this.createdAt,
    required this.isSettled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['participants_json'] = Variable<String>(participantsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_settled'] = Variable<bool>(isSettled);
    return map;
  }

  TripsCompanion toCompanion(bool nullToAbsent) {
    return TripsCompanion(
      id: Value(id),
      name: Value(name),
      participantsJson: Value(participantsJson),
      createdAt: Value(createdAt),
      isSettled: Value(isSettled),
    );
  }

  factory TripRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      participantsJson: serializer.fromJson<String>(json['participantsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isSettled: serializer.fromJson<bool>(json['isSettled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'participantsJson': serializer.toJson<String>(participantsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isSettled': serializer.toJson<bool>(isSettled),
    };
  }

  TripRow copyWith({
    String? id,
    String? name,
    String? participantsJson,
    DateTime? createdAt,
    bool? isSettled,
  }) => TripRow(
    id: id ?? this.id,
    name: name ?? this.name,
    participantsJson: participantsJson ?? this.participantsJson,
    createdAt: createdAt ?? this.createdAt,
    isSettled: isSettled ?? this.isSettled,
  );
  TripRow copyWithCompanion(TripsCompanion data) {
    return TripRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      participantsJson: data.participantsJson.present
          ? data.participantsJson.value
          : this.participantsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isSettled: data.isSettled.present ? data.isSettled.value : this.isSettled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('participantsJson: $participantsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSettled: $isSettled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, participantsJson, createdAt, isSettled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.participantsJson == this.participantsJson &&
          other.createdAt == this.createdAt &&
          other.isSettled == this.isSettled);
}

class TripsCompanion extends UpdateCompanion<TripRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> participantsJson;
  final Value<DateTime> createdAt;
  final Value<bool> isSettled;
  final Value<int> rowid;
  const TripsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.participantsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripsCompanion.insert({
    required String id,
    required String name,
    required String participantsJson,
    required DateTime createdAt,
    this.isSettled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       participantsJson = Value(participantsJson),
       createdAt = Value(createdAt);
  static Insertable<TripRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? participantsJson,
    Expression<DateTime>? createdAt,
    Expression<bool>? isSettled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (participantsJson != null) 'participants_json': participantsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (isSettled != null) 'is_settled': isSettled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? participantsJson,
    Value<DateTime>? createdAt,
    Value<bool>? isSettled,
    Value<int>? rowid,
  }) {
    return TripsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      participantsJson: participantsJson ?? this.participantsJson,
      createdAt: createdAt ?? this.createdAt,
      isSettled: isSettled ?? this.isSettled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (participantsJson.present) {
      map['participants_json'] = Variable<String>(participantsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isSettled.present) {
      map['is_settled'] = Variable<bool>(isSettled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('participantsJson: $participantsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSettled: $isSettled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripExpensesTable extends TripExpenses
    with TableInfo<$TripExpensesTable, TripExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPaiseMeta = const VerificationMeta(
    'totalPaise',
  );
  @override
  late final GeneratedColumn<int> totalPaise = GeneratedColumn<int>(
    'total_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personalSharePaiseMeta =
      const VerificationMeta('personalSharePaise');
  @override
  late final GeneratedColumn<int> personalSharePaise = GeneratedColumn<int>(
    'personal_share_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidByMeta = const VerificationMeta('paidBy');
  @override
  late final GeneratedColumn<String> paidBy = GeneratedColumn<String>(
    'paid_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharesJsonMeta = const VerificationMeta(
    'sharesJson',
  );
  @override
  late final GeneratedColumn<String> sharesJson = GeneratedColumn<String>(
    'shares_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSettlementMeta = const VerificationMeta(
    'isSettlement',
  );
  @override
  late final GeneratedColumn<bool> isSettlement = GeneratedColumn<bool>(
    'is_settlement',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_settlement" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    title,
    totalPaise,
    personalSharePaise,
    paidBy,
    sharesJson,
    createdAt,
    isSettlement,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('total_paise')) {
      context.handle(
        _totalPaiseMeta,
        totalPaise.isAcceptableOrUnknown(data['total_paise']!, _totalPaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPaiseMeta);
    }
    if (data.containsKey('personal_share_paise')) {
      context.handle(
        _personalSharePaiseMeta,
        personalSharePaise.isAcceptableOrUnknown(
          data['personal_share_paise']!,
          _personalSharePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personalSharePaiseMeta);
    }
    if (data.containsKey('paid_by')) {
      context.handle(
        _paidByMeta,
        paidBy.isAcceptableOrUnknown(data['paid_by']!, _paidByMeta),
      );
    } else if (isInserting) {
      context.missing(_paidByMeta);
    }
    if (data.containsKey('shares_json')) {
      context.handle(
        _sharesJsonMeta,
        sharesJson.isAcceptableOrUnknown(data['shares_json']!, _sharesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_sharesJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_settlement')) {
      context.handle(
        _isSettlementMeta,
        isSettlement.isAcceptableOrUnknown(
          data['is_settlement']!,
          _isSettlementMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripExpenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      totalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_paise'],
      )!,
      personalSharePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}personal_share_paise'],
      )!,
      paidBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_by'],
      )!,
      sharesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shares_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isSettlement: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_settlement'],
      )!,
    );
  }

  @override
  $TripExpensesTable createAlias(String alias) {
    return $TripExpensesTable(attachedDatabase, alias);
  }
}

class TripExpenseRow extends DataClass implements Insertable<TripExpenseRow> {
  final String id;
  final String tripId;
  final String title;
  final int totalPaise;
  final int personalSharePaise;
  final String paidBy;
  final String sharesJson;
  final DateTime createdAt;
  final bool isSettlement;
  const TripExpenseRow({
    required this.id,
    required this.tripId,
    required this.title,
    required this.totalPaise,
    required this.personalSharePaise,
    required this.paidBy,
    required this.sharesJson,
    required this.createdAt,
    required this.isSettlement,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['title'] = Variable<String>(title);
    map['total_paise'] = Variable<int>(totalPaise);
    map['personal_share_paise'] = Variable<int>(personalSharePaise);
    map['paid_by'] = Variable<String>(paidBy);
    map['shares_json'] = Variable<String>(sharesJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_settlement'] = Variable<bool>(isSettlement);
    return map;
  }

  TripExpensesCompanion toCompanion(bool nullToAbsent) {
    return TripExpensesCompanion(
      id: Value(id),
      tripId: Value(tripId),
      title: Value(title),
      totalPaise: Value(totalPaise),
      personalSharePaise: Value(personalSharePaise),
      paidBy: Value(paidBy),
      sharesJson: Value(sharesJson),
      createdAt: Value(createdAt),
      isSettlement: Value(isSettlement),
    );
  }

  factory TripExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      title: serializer.fromJson<String>(json['title']),
      totalPaise: serializer.fromJson<int>(json['totalPaise']),
      personalSharePaise: serializer.fromJson<int>(json['personalSharePaise']),
      paidBy: serializer.fromJson<String>(json['paidBy']),
      sharesJson: serializer.fromJson<String>(json['sharesJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isSettlement: serializer.fromJson<bool>(json['isSettlement']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String>(tripId),
      'title': serializer.toJson<String>(title),
      'totalPaise': serializer.toJson<int>(totalPaise),
      'personalSharePaise': serializer.toJson<int>(personalSharePaise),
      'paidBy': serializer.toJson<String>(paidBy),
      'sharesJson': serializer.toJson<String>(sharesJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isSettlement': serializer.toJson<bool>(isSettlement),
    };
  }

  TripExpenseRow copyWith({
    String? id,
    String? tripId,
    String? title,
    int? totalPaise,
    int? personalSharePaise,
    String? paidBy,
    String? sharesJson,
    DateTime? createdAt,
    bool? isSettlement,
  }) => TripExpenseRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    title: title ?? this.title,
    totalPaise: totalPaise ?? this.totalPaise,
    personalSharePaise: personalSharePaise ?? this.personalSharePaise,
    paidBy: paidBy ?? this.paidBy,
    sharesJson: sharesJson ?? this.sharesJson,
    createdAt: createdAt ?? this.createdAt,
    isSettlement: isSettlement ?? this.isSettlement,
  );
  TripExpenseRow copyWithCompanion(TripExpensesCompanion data) {
    return TripExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      title: data.title.present ? data.title.value : this.title,
      totalPaise: data.totalPaise.present
          ? data.totalPaise.value
          : this.totalPaise,
      personalSharePaise: data.personalSharePaise.present
          ? data.personalSharePaise.value
          : this.personalSharePaise,
      paidBy: data.paidBy.present ? data.paidBy.value : this.paidBy,
      sharesJson: data.sharesJson.present
          ? data.sharesJson.value
          : this.sharesJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isSettlement: data.isSettlement.present
          ? data.isSettlement.value
          : this.isSettlement,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripExpenseRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('title: $title, ')
          ..write('totalPaise: $totalPaise, ')
          ..write('personalSharePaise: $personalSharePaise, ')
          ..write('paidBy: $paidBy, ')
          ..write('sharesJson: $sharesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSettlement: $isSettlement')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    title,
    totalPaise,
    personalSharePaise,
    paidBy,
    sharesJson,
    createdAt,
    isSettlement,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripExpenseRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.title == this.title &&
          other.totalPaise == this.totalPaise &&
          other.personalSharePaise == this.personalSharePaise &&
          other.paidBy == this.paidBy &&
          other.sharesJson == this.sharesJson &&
          other.createdAt == this.createdAt &&
          other.isSettlement == this.isSettlement);
}

class TripExpensesCompanion extends UpdateCompanion<TripExpenseRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> title;
  final Value<int> totalPaise;
  final Value<int> personalSharePaise;
  final Value<String> paidBy;
  final Value<String> sharesJson;
  final Value<DateTime> createdAt;
  final Value<bool> isSettlement;
  final Value<int> rowid;
  const TripExpensesCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.title = const Value.absent(),
    this.totalPaise = const Value.absent(),
    this.personalSharePaise = const Value.absent(),
    this.paidBy = const Value.absent(),
    this.sharesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isSettlement = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripExpensesCompanion.insert({
    required String id,
    required String tripId,
    required String title,
    required int totalPaise,
    required int personalSharePaise,
    required String paidBy,
    required String sharesJson,
    required DateTime createdAt,
    this.isSettlement = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       title = Value(title),
       totalPaise = Value(totalPaise),
       personalSharePaise = Value(personalSharePaise),
       paidBy = Value(paidBy),
       sharesJson = Value(sharesJson),
       createdAt = Value(createdAt);
  static Insertable<TripExpenseRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? title,
    Expression<int>? totalPaise,
    Expression<int>? personalSharePaise,
    Expression<String>? paidBy,
    Expression<String>? sharesJson,
    Expression<DateTime>? createdAt,
    Expression<bool>? isSettlement,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (title != null) 'title': title,
      if (totalPaise != null) 'total_paise': totalPaise,
      if (personalSharePaise != null)
        'personal_share_paise': personalSharePaise,
      if (paidBy != null) 'paid_by': paidBy,
      if (sharesJson != null) 'shares_json': sharesJson,
      if (createdAt != null) 'created_at': createdAt,
      if (isSettlement != null) 'is_settlement': isSettlement,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? title,
    Value<int>? totalPaise,
    Value<int>? personalSharePaise,
    Value<String>? paidBy,
    Value<String>? sharesJson,
    Value<DateTime>? createdAt,
    Value<bool>? isSettlement,
    Value<int>? rowid,
  }) {
    return TripExpensesCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      title: title ?? this.title,
      totalPaise: totalPaise ?? this.totalPaise,
      personalSharePaise: personalSharePaise ?? this.personalSharePaise,
      paidBy: paidBy ?? this.paidBy,
      sharesJson: sharesJson ?? this.sharesJson,
      createdAt: createdAt ?? this.createdAt,
      isSettlement: isSettlement ?? this.isSettlement,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (totalPaise.present) {
      map['total_paise'] = Variable<int>(totalPaise.value);
    }
    if (personalSharePaise.present) {
      map['personal_share_paise'] = Variable<int>(personalSharePaise.value);
    }
    if (paidBy.present) {
      map['paid_by'] = Variable<String>(paidBy.value);
    }
    if (sharesJson.present) {
      map['shares_json'] = Variable<String>(sharesJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isSettlement.present) {
      map['is_settlement'] = Variable<bool>(isSettlement.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripExpensesCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('title: $title, ')
          ..write('totalPaise: $totalPaise, ')
          ..write('personalSharePaise: $personalSharePaise, ')
          ..write('paidBy: $paidBy, ')
          ..write('sharesJson: $sharesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSettlement: $isSettlement, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaitingListItemsTable extends WaitingListItems
    with TableInfo<$WaitingListItemsTable, WaitingListItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaitingListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePaiseMeta = const VerificationMeta(
    'pricePaise',
  );
  @override
  late final GeneratedColumn<int> pricePaise = GeneratedColumn<int>(
    'price_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('WAITING'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remindAtMeta = const VerificationMeta(
    'remindAt',
  );
  @override
  late final GeneratedColumn<DateTime> remindAt = GeneratedColumn<DateTime>(
    'remind_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    pricePaise,
    reason,
    status,
    createdAt,
    remindAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'waiting_list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaitingListItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('price_paise')) {
      context.handle(
        _pricePaiseMeta,
        pricePaise.isAcceptableOrUnknown(data['price_paise']!, _pricePaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_pricePaiseMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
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
    if (data.containsKey('remind_at')) {
      context.handle(
        _remindAtMeta,
        remindAt.isAcceptableOrUnknown(data['remind_at']!, _remindAtMeta),
      );
    } else if (isInserting) {
      context.missing(_remindAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaitingListItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaitingListItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      pricePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_paise'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      remindAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}remind_at'],
      )!,
    );
  }

  @override
  $WaitingListItemsTable createAlias(String alias) {
    return $WaitingListItemsTable(attachedDatabase, alias);
  }
}

class WaitingListItemRow extends DataClass
    implements Insertable<WaitingListItemRow> {
  final String id;
  final String title;
  final int pricePaise;
  final String reason;
  final String status;
  final DateTime createdAt;
  final DateTime remindAt;
  const WaitingListItemRow({
    required this.id,
    required this.title,
    required this.pricePaise,
    required this.reason,
    required this.status,
    required this.createdAt,
    required this.remindAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['price_paise'] = Variable<int>(pricePaise);
    map['reason'] = Variable<String>(reason);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['remind_at'] = Variable<DateTime>(remindAt);
    return map;
  }

  WaitingListItemsCompanion toCompanion(bool nullToAbsent) {
    return WaitingListItemsCompanion(
      id: Value(id),
      title: Value(title),
      pricePaise: Value(pricePaise),
      reason: Value(reason),
      status: Value(status),
      createdAt: Value(createdAt),
      remindAt: Value(remindAt),
    );
  }

  factory WaitingListItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaitingListItemRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      pricePaise: serializer.fromJson<int>(json['pricePaise']),
      reason: serializer.fromJson<String>(json['reason']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      remindAt: serializer.fromJson<DateTime>(json['remindAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'pricePaise': serializer.toJson<int>(pricePaise),
      'reason': serializer.toJson<String>(reason),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'remindAt': serializer.toJson<DateTime>(remindAt),
    };
  }

  WaitingListItemRow copyWith({
    String? id,
    String? title,
    int? pricePaise,
    String? reason,
    String? status,
    DateTime? createdAt,
    DateTime? remindAt,
  }) => WaitingListItemRow(
    id: id ?? this.id,
    title: title ?? this.title,
    pricePaise: pricePaise ?? this.pricePaise,
    reason: reason ?? this.reason,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    remindAt: remindAt ?? this.remindAt,
  );
  WaitingListItemRow copyWithCompanion(WaitingListItemsCompanion data) {
    return WaitingListItemRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      pricePaise: data.pricePaise.present
          ? data.pricePaise.value
          : this.pricePaise,
      reason: data.reason.present ? data.reason.value : this.reason,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      remindAt: data.remindAt.present ? data.remindAt.value : this.remindAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaitingListItemRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('pricePaise: $pricePaise, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('remindAt: $remindAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, pricePaise, reason, status, createdAt, remindAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaitingListItemRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.pricePaise == this.pricePaise &&
          other.reason == this.reason &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.remindAt == this.remindAt);
}

class WaitingListItemsCompanion extends UpdateCompanion<WaitingListItemRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> pricePaise;
  final Value<String> reason;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> remindAt;
  final Value<int> rowid;
  const WaitingListItemsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.pricePaise = const Value.absent(),
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.remindAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaitingListItemsCompanion.insert({
    required String id,
    required String title,
    required int pricePaise,
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    required DateTime remindAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       pricePaise = Value(pricePaise),
       createdAt = Value(createdAt),
       remindAt = Value(remindAt);
  static Insertable<WaitingListItemRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? pricePaise,
    Expression<String>? reason,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? remindAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (pricePaise != null) 'price_paise': pricePaise,
      if (reason != null) 'reason': reason,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (remindAt != null) 'remind_at': remindAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaitingListItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? pricePaise,
    Value<String>? reason,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? remindAt,
    Value<int>? rowid,
  }) {
    return WaitingListItemsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      pricePaise: pricePaise ?? this.pricePaise,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      remindAt: remindAt ?? this.remindAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (pricePaise.present) {
      map['price_paise'] = Variable<int>(pricePaise.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (remindAt.present) {
      map['remind_at'] = Variable<DateTime>(remindAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaitingListItemsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('pricePaise: $pricePaise, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('remindAt: $remindAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavingsGoalsTable extends SavingsGoals
    with TableInfo<$SavingsGoalsTable, SavingsGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetPaiseMeta = const VerificationMeta(
    'targetPaise',
  );
  @override
  late final GeneratedColumn<int> targetPaise = GeneratedColumn<int>(
    'target_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedPaiseMeta = const VerificationMeta(
    'savedPaise',
  );
  @override
  late final GeneratedColumn<int> savedPaise = GeneratedColumn<int>(
    'saved_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    targetPaise,
    savedPaise,
    targetDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsGoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('target_paise')) {
      context.handle(
        _targetPaiseMeta,
        targetPaise.isAcceptableOrUnknown(
          data['target_paise']!,
          _targetPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetPaiseMeta);
    }
    if (data.containsKey('saved_paise')) {
      context.handle(
        _savedPaiseMeta,
        savedPaise.isAcceptableOrUnknown(data['saved_paise']!, _savedPaiseMeta),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsGoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      targetPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_paise'],
      )!,
      savedPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_paise'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      ),
    );
  }

  @override
  $SavingsGoalsTable createAlias(String alias) {
    return $SavingsGoalsTable(attachedDatabase, alias);
  }
}

class SavingsGoalRow extends DataClass implements Insertable<SavingsGoalRow> {
  final String id;
  final String title;
  final int targetPaise;
  final int savedPaise;
  final DateTime? targetDate;
  const SavingsGoalRow({
    required this.id,
    required this.title,
    required this.targetPaise,
    required this.savedPaise,
    this.targetDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['target_paise'] = Variable<int>(targetPaise);
    map['saved_paise'] = Variable<int>(savedPaise);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<DateTime>(targetDate);
    }
    return map;
  }

  SavingsGoalsCompanion toCompanion(bool nullToAbsent) {
    return SavingsGoalsCompanion(
      id: Value(id),
      title: Value(title),
      targetPaise: Value(targetPaise),
      savedPaise: Value(savedPaise),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
    );
  }

  factory SavingsGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsGoalRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      targetPaise: serializer.fromJson<int>(json['targetPaise']),
      savedPaise: serializer.fromJson<int>(json['savedPaise']),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'targetPaise': serializer.toJson<int>(targetPaise),
      'savedPaise': serializer.toJson<int>(savedPaise),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
    };
  }

  SavingsGoalRow copyWith({
    String? id,
    String? title,
    int? targetPaise,
    int? savedPaise,
    Value<DateTime?> targetDate = const Value.absent(),
  }) => SavingsGoalRow(
    id: id ?? this.id,
    title: title ?? this.title,
    targetPaise: targetPaise ?? this.targetPaise,
    savedPaise: savedPaise ?? this.savedPaise,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
  );
  SavingsGoalRow copyWithCompanion(SavingsGoalsCompanion data) {
    return SavingsGoalRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      targetPaise: data.targetPaise.present
          ? data.targetPaise.value
          : this.targetPaise,
      savedPaise: data.savedPaise.present
          ? data.savedPaise.value
          : this.savedPaise,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('targetPaise: $targetPaise, ')
          ..write('savedPaise: $savedPaise, ')
          ..write('targetDate: $targetDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, targetPaise, savedPaise, targetDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsGoalRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.targetPaise == this.targetPaise &&
          other.savedPaise == this.savedPaise &&
          other.targetDate == this.targetDate);
}

class SavingsGoalsCompanion extends UpdateCompanion<SavingsGoalRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> targetPaise;
  final Value<int> savedPaise;
  final Value<DateTime?> targetDate;
  final Value<int> rowid;
  const SavingsGoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.targetPaise = const Value.absent(),
    this.savedPaise = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavingsGoalsCompanion.insert({
    required String id,
    required String title,
    required int targetPaise,
    this.savedPaise = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       targetPaise = Value(targetPaise);
  static Insertable<SavingsGoalRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? targetPaise,
    Expression<int>? savedPaise,
    Expression<DateTime>? targetDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (targetPaise != null) 'target_paise': targetPaise,
      if (savedPaise != null) 'saved_paise': savedPaise,
      if (targetDate != null) 'target_date': targetDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavingsGoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? targetPaise,
    Value<int>? savedPaise,
    Value<DateTime?>? targetDate,
    Value<int>? rowid,
  }) {
    return SavingsGoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      targetPaise: targetPaise ?? this.targetPaise,
      savedPaise: savedPaise ?? this.savedPaise,
      targetDate: targetDate ?? this.targetDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (targetPaise.present) {
      map['target_paise'] = Variable<int>(targetPaise.value);
    }
    if (savedPaise.present) {
      map['saved_paise'] = Variable<int>(savedPaise.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('targetPaise: $targetPaise, ')
          ..write('savedPaise: $savedPaise, ')
          ..write('targetDate: $targetDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WidgetPlacementsTable extends WidgetPlacements
    with TableInfo<$WidgetPlacementsTable, WidgetPlacementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WidgetPlacementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _widgetIdMeta = const VerificationMeta(
    'widgetId',
  );
  @override
  late final GeneratedColumn<int> widgetId = GeneratedColumn<int>(
    'widget_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cardAccountIdMeta = const VerificationMeta(
    'cardAccountId',
  );
  @override
  late final GeneratedColumn<String> cardAccountId = GeneratedColumn<String>(
    'card_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyLimitPaiseMeta = const VerificationMeta(
    'monthlyLimitPaise',
  );
  @override
  late final GeneratedColumn<int> monthlyLimitPaise = GeneratedColumn<int>(
    'monthly_limit_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statementDayOverrideMeta =
      const VerificationMeta('statementDayOverride');
  @override
  late final GeneratedColumn<int> statementDayOverride = GeneratedColumn<int>(
    'statement_day_override',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lowBalanceThresholdPaiseMeta =
      const VerificationMeta('lowBalanceThresholdPaise');
  @override
  late final GeneratedColumn<int> lowBalanceThresholdPaise =
      GeneratedColumn<int>(
        'low_balance_threshold_paise',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(600000),
      );
  static const VerificationMeta _widgetModeMeta = const VerificationMeta(
    'widgetMode',
  );
  @override
  late final GeneratedColumn<String> widgetMode = GeneratedColumn<String>(
    'widget_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('summary'),
  );
  static const VerificationMeta _ownerTokenMeta = const VerificationMeta(
    'ownerToken',
  );
  @override
  late final GeneratedColumn<String> ownerToken = GeneratedColumn<String>(
    'owner_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    widgetId,
    cardAccountId,
    monthlyLimitPaise,
    statementDayOverride,
    lowBalanceThresholdPaise,
    widgetMode,
    ownerToken,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'widget_placements';
  @override
  VerificationContext validateIntegrity(
    Insertable<WidgetPlacementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('widget_id')) {
      context.handle(
        _widgetIdMeta,
        widgetId.isAcceptableOrUnknown(data['widget_id']!, _widgetIdMeta),
      );
    }
    if (data.containsKey('card_account_id')) {
      context.handle(
        _cardAccountIdMeta,
        cardAccountId.isAcceptableOrUnknown(
          data['card_account_id']!,
          _cardAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('monthly_limit_paise')) {
      context.handle(
        _monthlyLimitPaiseMeta,
        monthlyLimitPaise.isAcceptableOrUnknown(
          data['monthly_limit_paise']!,
          _monthlyLimitPaiseMeta,
        ),
      );
    }
    if (data.containsKey('statement_day_override')) {
      context.handle(
        _statementDayOverrideMeta,
        statementDayOverride.isAcceptableOrUnknown(
          data['statement_day_override']!,
          _statementDayOverrideMeta,
        ),
      );
    }
    if (data.containsKey('low_balance_threshold_paise')) {
      context.handle(
        _lowBalanceThresholdPaiseMeta,
        lowBalanceThresholdPaise.isAcceptableOrUnknown(
          data['low_balance_threshold_paise']!,
          _lowBalanceThresholdPaiseMeta,
        ),
      );
    }
    if (data.containsKey('widget_mode')) {
      context.handle(
        _widgetModeMeta,
        widgetMode.isAcceptableOrUnknown(data['widget_mode']!, _widgetModeMeta),
      );
    }
    if (data.containsKey('owner_token')) {
      context.handle(
        _ownerTokenMeta,
        ownerToken.isAcceptableOrUnknown(data['owner_token']!, _ownerTokenMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerTokenMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {widgetId};
  @override
  WidgetPlacementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WidgetPlacementRow(
      widgetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}widget_id'],
      )!,
      cardAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_account_id'],
      ),
      monthlyLimitPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_limit_paise'],
      ),
      statementDayOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_day_override'],
      ),
      lowBalanceThresholdPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_balance_threshold_paise'],
      )!,
      widgetMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}widget_mode'],
      )!,
      ownerToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_token'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WidgetPlacementsTable createAlias(String alias) {
    return $WidgetPlacementsTable(attachedDatabase, alias);
  }
}

class WidgetPlacementRow extends DataClass
    implements Insertable<WidgetPlacementRow> {
  final int widgetId;
  final String? cardAccountId;
  final int? monthlyLimitPaise;
  final int? statementDayOverride;
  final int lowBalanceThresholdPaise;
  final String widgetMode;
  final String ownerToken;
  final DateTime updatedAt;
  const WidgetPlacementRow({
    required this.widgetId,
    this.cardAccountId,
    this.monthlyLimitPaise,
    this.statementDayOverride,
    required this.lowBalanceThresholdPaise,
    required this.widgetMode,
    required this.ownerToken,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['widget_id'] = Variable<int>(widgetId);
    if (!nullToAbsent || cardAccountId != null) {
      map['card_account_id'] = Variable<String>(cardAccountId);
    }
    if (!nullToAbsent || monthlyLimitPaise != null) {
      map['monthly_limit_paise'] = Variable<int>(monthlyLimitPaise);
    }
    if (!nullToAbsent || statementDayOverride != null) {
      map['statement_day_override'] = Variable<int>(statementDayOverride);
    }
    map['low_balance_threshold_paise'] = Variable<int>(
      lowBalanceThresholdPaise,
    );
    map['widget_mode'] = Variable<String>(widgetMode);
    map['owner_token'] = Variable<String>(ownerToken);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WidgetPlacementsCompanion toCompanion(bool nullToAbsent) {
    return WidgetPlacementsCompanion(
      widgetId: Value(widgetId),
      cardAccountId: cardAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardAccountId),
      monthlyLimitPaise: monthlyLimitPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyLimitPaise),
      statementDayOverride: statementDayOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(statementDayOverride),
      lowBalanceThresholdPaise: Value(lowBalanceThresholdPaise),
      widgetMode: Value(widgetMode),
      ownerToken: Value(ownerToken),
      updatedAt: Value(updatedAt),
    );
  }

  factory WidgetPlacementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WidgetPlacementRow(
      widgetId: serializer.fromJson<int>(json['widgetId']),
      cardAccountId: serializer.fromJson<String?>(json['cardAccountId']),
      monthlyLimitPaise: serializer.fromJson<int?>(json['monthlyLimitPaise']),
      statementDayOverride: serializer.fromJson<int?>(
        json['statementDayOverride'],
      ),
      lowBalanceThresholdPaise: serializer.fromJson<int>(
        json['lowBalanceThresholdPaise'],
      ),
      widgetMode: serializer.fromJson<String>(json['widgetMode']),
      ownerToken: serializer.fromJson<String>(json['ownerToken']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'widgetId': serializer.toJson<int>(widgetId),
      'cardAccountId': serializer.toJson<String?>(cardAccountId),
      'monthlyLimitPaise': serializer.toJson<int?>(monthlyLimitPaise),
      'statementDayOverride': serializer.toJson<int?>(statementDayOverride),
      'lowBalanceThresholdPaise': serializer.toJson<int>(
        lowBalanceThresholdPaise,
      ),
      'widgetMode': serializer.toJson<String>(widgetMode),
      'ownerToken': serializer.toJson<String>(ownerToken),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WidgetPlacementRow copyWith({
    int? widgetId,
    Value<String?> cardAccountId = const Value.absent(),
    Value<int?> monthlyLimitPaise = const Value.absent(),
    Value<int?> statementDayOverride = const Value.absent(),
    int? lowBalanceThresholdPaise,
    String? widgetMode,
    String? ownerToken,
    DateTime? updatedAt,
  }) => WidgetPlacementRow(
    widgetId: widgetId ?? this.widgetId,
    cardAccountId: cardAccountId.present
        ? cardAccountId.value
        : this.cardAccountId,
    monthlyLimitPaise: monthlyLimitPaise.present
        ? monthlyLimitPaise.value
        : this.monthlyLimitPaise,
    statementDayOverride: statementDayOverride.present
        ? statementDayOverride.value
        : this.statementDayOverride,
    lowBalanceThresholdPaise:
        lowBalanceThresholdPaise ?? this.lowBalanceThresholdPaise,
    widgetMode: widgetMode ?? this.widgetMode,
    ownerToken: ownerToken ?? this.ownerToken,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WidgetPlacementRow copyWithCompanion(WidgetPlacementsCompanion data) {
    return WidgetPlacementRow(
      widgetId: data.widgetId.present ? data.widgetId.value : this.widgetId,
      cardAccountId: data.cardAccountId.present
          ? data.cardAccountId.value
          : this.cardAccountId,
      monthlyLimitPaise: data.monthlyLimitPaise.present
          ? data.monthlyLimitPaise.value
          : this.monthlyLimitPaise,
      statementDayOverride: data.statementDayOverride.present
          ? data.statementDayOverride.value
          : this.statementDayOverride,
      lowBalanceThresholdPaise: data.lowBalanceThresholdPaise.present
          ? data.lowBalanceThresholdPaise.value
          : this.lowBalanceThresholdPaise,
      widgetMode: data.widgetMode.present
          ? data.widgetMode.value
          : this.widgetMode,
      ownerToken: data.ownerToken.present
          ? data.ownerToken.value
          : this.ownerToken,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WidgetPlacementRow(')
          ..write('widgetId: $widgetId, ')
          ..write('cardAccountId: $cardAccountId, ')
          ..write('monthlyLimitPaise: $monthlyLimitPaise, ')
          ..write('statementDayOverride: $statementDayOverride, ')
          ..write('lowBalanceThresholdPaise: $lowBalanceThresholdPaise, ')
          ..write('widgetMode: $widgetMode, ')
          ..write('ownerToken: $ownerToken, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    widgetId,
    cardAccountId,
    monthlyLimitPaise,
    statementDayOverride,
    lowBalanceThresholdPaise,
    widgetMode,
    ownerToken,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WidgetPlacementRow &&
          other.widgetId == this.widgetId &&
          other.cardAccountId == this.cardAccountId &&
          other.monthlyLimitPaise == this.monthlyLimitPaise &&
          other.statementDayOverride == this.statementDayOverride &&
          other.lowBalanceThresholdPaise == this.lowBalanceThresholdPaise &&
          other.widgetMode == this.widgetMode &&
          other.ownerToken == this.ownerToken &&
          other.updatedAt == this.updatedAt);
}

class WidgetPlacementsCompanion extends UpdateCompanion<WidgetPlacementRow> {
  final Value<int> widgetId;
  final Value<String?> cardAccountId;
  final Value<int?> monthlyLimitPaise;
  final Value<int?> statementDayOverride;
  final Value<int> lowBalanceThresholdPaise;
  final Value<String> widgetMode;
  final Value<String> ownerToken;
  final Value<DateTime> updatedAt;
  const WidgetPlacementsCompanion({
    this.widgetId = const Value.absent(),
    this.cardAccountId = const Value.absent(),
    this.monthlyLimitPaise = const Value.absent(),
    this.statementDayOverride = const Value.absent(),
    this.lowBalanceThresholdPaise = const Value.absent(),
    this.widgetMode = const Value.absent(),
    this.ownerToken = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WidgetPlacementsCompanion.insert({
    this.widgetId = const Value.absent(),
    this.cardAccountId = const Value.absent(),
    this.monthlyLimitPaise = const Value.absent(),
    this.statementDayOverride = const Value.absent(),
    this.lowBalanceThresholdPaise = const Value.absent(),
    this.widgetMode = const Value.absent(),
    required String ownerToken,
    required DateTime updatedAt,
  }) : ownerToken = Value(ownerToken),
       updatedAt = Value(updatedAt);
  static Insertable<WidgetPlacementRow> custom({
    Expression<int>? widgetId,
    Expression<String>? cardAccountId,
    Expression<int>? monthlyLimitPaise,
    Expression<int>? statementDayOverride,
    Expression<int>? lowBalanceThresholdPaise,
    Expression<String>? widgetMode,
    Expression<String>? ownerToken,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (widgetId != null) 'widget_id': widgetId,
      if (cardAccountId != null) 'card_account_id': cardAccountId,
      if (monthlyLimitPaise != null) 'monthly_limit_paise': monthlyLimitPaise,
      if (statementDayOverride != null)
        'statement_day_override': statementDayOverride,
      if (lowBalanceThresholdPaise != null)
        'low_balance_threshold_paise': lowBalanceThresholdPaise,
      if (widgetMode != null) 'widget_mode': widgetMode,
      if (ownerToken != null) 'owner_token': ownerToken,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WidgetPlacementsCompanion copyWith({
    Value<int>? widgetId,
    Value<String?>? cardAccountId,
    Value<int?>? monthlyLimitPaise,
    Value<int?>? statementDayOverride,
    Value<int>? lowBalanceThresholdPaise,
    Value<String>? widgetMode,
    Value<String>? ownerToken,
    Value<DateTime>? updatedAt,
  }) {
    return WidgetPlacementsCompanion(
      widgetId: widgetId ?? this.widgetId,
      cardAccountId: cardAccountId ?? this.cardAccountId,
      monthlyLimitPaise: monthlyLimitPaise ?? this.monthlyLimitPaise,
      statementDayOverride: statementDayOverride ?? this.statementDayOverride,
      lowBalanceThresholdPaise:
          lowBalanceThresholdPaise ?? this.lowBalanceThresholdPaise,
      widgetMode: widgetMode ?? this.widgetMode,
      ownerToken: ownerToken ?? this.ownerToken,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (widgetId.present) {
      map['widget_id'] = Variable<int>(widgetId.value);
    }
    if (cardAccountId.present) {
      map['card_account_id'] = Variable<String>(cardAccountId.value);
    }
    if (monthlyLimitPaise.present) {
      map['monthly_limit_paise'] = Variable<int>(monthlyLimitPaise.value);
    }
    if (statementDayOverride.present) {
      map['statement_day_override'] = Variable<int>(statementDayOverride.value);
    }
    if (lowBalanceThresholdPaise.present) {
      map['low_balance_threshold_paise'] = Variable<int>(
        lowBalanceThresholdPaise.value,
      );
    }
    if (widgetMode.present) {
      map['widget_mode'] = Variable<String>(widgetMode.value);
    }
    if (ownerToken.present) {
      map['owner_token'] = Variable<String>(ownerToken.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WidgetPlacementsCompanion(')
          ..write('widgetId: $widgetId, ')
          ..write('cardAccountId: $cardAccountId, ')
          ..write('monthlyLimitPaise: $monthlyLimitPaise, ')
          ..write('statementDayOverride: $statementDayOverride, ')
          ..write('lowBalanceThresholdPaise: $lowBalanceThresholdPaise, ')
          ..write('widgetMode: $widgetMode, ')
          ..write('ownerToken: $ownerToken, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SavedSummariesTable extends SavedSummaries
    with TableInfo<$SavedSummariesTable, SavedSummaryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedSummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generatedAtMeta = const VerificationMeta(
    'generatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> generatedAt = GeneratedColumn<DateTime>(
    'generated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    revision,
    payloadJson,
    generatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedSummaryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('generated_at')) {
      context.handle(
        _generatedAtMeta,
        generatedAt.isAcceptableOrUnknown(
          data['generated_at']!,
          _generatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedSummaryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedSummaryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      generatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}generated_at'],
      )!,
    );
  }

  @override
  $SavedSummariesTable createAlias(String alias) {
    return $SavedSummariesTable(attachedDatabase, alias);
  }
}

class SavedSummaryRow extends DataClass implements Insertable<SavedSummaryRow> {
  final String id;
  final int revision;
  final String payloadJson;
  final DateTime generatedAt;
  const SavedSummaryRow({
    required this.id,
    required this.revision,
    required this.payloadJson,
    required this.generatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['revision'] = Variable<int>(revision);
    map['payload_json'] = Variable<String>(payloadJson);
    map['generated_at'] = Variable<DateTime>(generatedAt);
    return map;
  }

  SavedSummariesCompanion toCompanion(bool nullToAbsent) {
    return SavedSummariesCompanion(
      id: Value(id),
      revision: Value(revision),
      payloadJson: Value(payloadJson),
      generatedAt: Value(generatedAt),
    );
  }

  factory SavedSummaryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedSummaryRow(
      id: serializer.fromJson<String>(json['id']),
      revision: serializer.fromJson<int>(json['revision']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      generatedAt: serializer.fromJson<DateTime>(json['generatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'revision': serializer.toJson<int>(revision),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'generatedAt': serializer.toJson<DateTime>(generatedAt),
    };
  }

  SavedSummaryRow copyWith({
    String? id,
    int? revision,
    String? payloadJson,
    DateTime? generatedAt,
  }) => SavedSummaryRow(
    id: id ?? this.id,
    revision: revision ?? this.revision,
    payloadJson: payloadJson ?? this.payloadJson,
    generatedAt: generatedAt ?? this.generatedAt,
  );
  SavedSummaryRow copyWithCompanion(SavedSummariesCompanion data) {
    return SavedSummaryRow(
      id: data.id.present ? data.id.value : this.id,
      revision: data.revision.present ? data.revision.value : this.revision,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      generatedAt: data.generatedAt.present
          ? data.generatedAt.value
          : this.generatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedSummaryRow(')
          ..write('id: $id, ')
          ..write('revision: $revision, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('generatedAt: $generatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, revision, payloadJson, generatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedSummaryRow &&
          other.id == this.id &&
          other.revision == this.revision &&
          other.payloadJson == this.payloadJson &&
          other.generatedAt == this.generatedAt);
}

class SavedSummariesCompanion extends UpdateCompanion<SavedSummaryRow> {
  final Value<String> id;
  final Value<int> revision;
  final Value<String> payloadJson;
  final Value<DateTime> generatedAt;
  final Value<int> rowid;
  const SavedSummariesCompanion({
    this.id = const Value.absent(),
    this.revision = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.generatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedSummariesCompanion.insert({
    required String id,
    required int revision,
    required String payloadJson,
    required DateTime generatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       revision = Value(revision),
       payloadJson = Value(payloadJson),
       generatedAt = Value(generatedAt);
  static Insertable<SavedSummaryRow> custom({
    Expression<String>? id,
    Expression<int>? revision,
    Expression<String>? payloadJson,
    Expression<DateTime>? generatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (revision != null) 'revision': revision,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (generatedAt != null) 'generated_at': generatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedSummariesCompanion copyWith({
    Value<String>? id,
    Value<int>? revision,
    Value<String>? payloadJson,
    Value<DateTime>? generatedAt,
    Value<int>? rowid,
  }) {
    return SavedSummariesCompanion(
      id: id ?? this.id,
      revision: revision ?? this.revision,
      payloadJson: payloadJson ?? this.payloadJson,
      generatedAt: generatedAt ?? this.generatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<DateTime>(generatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedSummariesCompanion(')
          ..write('id: $id, ')
          ..write('revision: $revision, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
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
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreferenceRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreferenceRow extends DataClass
    implements Insertable<AppPreferenceRow> {
  final String key;
  final String value;
  const AppPreferenceRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory AppPreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreferenceRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppPreferenceRow copyWith({String? key, String? value}) =>
      AppPreferenceRow(key: key ?? this.key, value: value ?? this.value);
  AppPreferenceRow copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreferenceRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferenceRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreferenceRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreferenceRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppPreferenceRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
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
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VendorsTable extends Vendors with TableInfo<$VendorsTable, VendorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VendorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _aliasKeyMeta = const VerificationMeta(
    'aliasKey',
  );
  @override
  late final GeneratedColumn<String> aliasKey = GeneratedColumn<String>(
    'alias_key',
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
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('SPEND'),
  );
  static const VerificationMeta _isMonthlyCommitmentMeta =
      const VerificationMeta('isMonthlyCommitment');
  @override
  late final GeneratedColumn<bool> isMonthlyCommitment = GeneratedColumn<bool>(
    'is_monthly_commitment',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_monthly_commitment" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _defaultDueDayMeta = const VerificationMeta(
    'defaultDueDay',
  );
  @override
  late final GeneratedColumn<int> defaultDueDay = GeneratedColumn<int>(
    'default_due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    aliasKey,
    name,
    category,
    origin,
    flow,
    isMonthlyCommitment,
    defaultDueDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vendors';
  @override
  VerificationContext validateIntegrity(
    Insertable<VendorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('alias_key')) {
      context.handle(
        _aliasKeyMeta,
        aliasKey.isAcceptableOrUnknown(data['alias_key']!, _aliasKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    }
    if (data.containsKey('is_monthly_commitment')) {
      context.handle(
        _isMonthlyCommitmentMeta,
        isMonthlyCommitment.isAcceptableOrUnknown(
          data['is_monthly_commitment']!,
          _isMonthlyCommitmentMeta,
        ),
      );
    }
    if (data.containsKey('default_due_day')) {
      context.handle(
        _defaultDueDayMeta,
        defaultDueDay.isAcceptableOrUnknown(
          data['default_due_day']!,
          _defaultDueDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {aliasKey};
  @override
  VendorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VendorRow(
      aliasKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias_key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      )!,
      isMonthlyCommitment: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_monthly_commitment'],
      )!,
      defaultDueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_due_day'],
      ),
    );
  }

  @override
  $VendorsTable createAlias(String alias) {
    return $VendorsTable(attachedDatabase, alias);
  }
}

class VendorRow extends DataClass implements Insertable<VendorRow> {
  final String aliasKey;
  final String name;
  final String category;
  final String origin;
  final String flow;
  final bool isMonthlyCommitment;
  final int? defaultDueDay;
  const VendorRow({
    required this.aliasKey,
    required this.name,
    required this.category,
    required this.origin,
    required this.flow,
    required this.isMonthlyCommitment,
    this.defaultDueDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['alias_key'] = Variable<String>(aliasKey);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['origin'] = Variable<String>(origin);
    map['flow'] = Variable<String>(flow);
    map['is_monthly_commitment'] = Variable<bool>(isMonthlyCommitment);
    if (!nullToAbsent || defaultDueDay != null) {
      map['default_due_day'] = Variable<int>(defaultDueDay);
    }
    return map;
  }

  VendorsCompanion toCompanion(bool nullToAbsent) {
    return VendorsCompanion(
      aliasKey: Value(aliasKey),
      name: Value(name),
      category: Value(category),
      origin: Value(origin),
      flow: Value(flow),
      isMonthlyCommitment: Value(isMonthlyCommitment),
      defaultDueDay: defaultDueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultDueDay),
    );
  }

  factory VendorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VendorRow(
      aliasKey: serializer.fromJson<String>(json['aliasKey']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      origin: serializer.fromJson<String>(json['origin']),
      flow: serializer.fromJson<String>(json['flow']),
      isMonthlyCommitment: serializer.fromJson<bool>(
        json['isMonthlyCommitment'],
      ),
      defaultDueDay: serializer.fromJson<int?>(json['defaultDueDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'aliasKey': serializer.toJson<String>(aliasKey),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'origin': serializer.toJson<String>(origin),
      'flow': serializer.toJson<String>(flow),
      'isMonthlyCommitment': serializer.toJson<bool>(isMonthlyCommitment),
      'defaultDueDay': serializer.toJson<int?>(defaultDueDay),
    };
  }

  VendorRow copyWith({
    String? aliasKey,
    String? name,
    String? category,
    String? origin,
    String? flow,
    bool? isMonthlyCommitment,
    Value<int?> defaultDueDay = const Value.absent(),
  }) => VendorRow(
    aliasKey: aliasKey ?? this.aliasKey,
    name: name ?? this.name,
    category: category ?? this.category,
    origin: origin ?? this.origin,
    flow: flow ?? this.flow,
    isMonthlyCommitment: isMonthlyCommitment ?? this.isMonthlyCommitment,
    defaultDueDay: defaultDueDay.present
        ? defaultDueDay.value
        : this.defaultDueDay,
  );
  VendorRow copyWithCompanion(VendorsCompanion data) {
    return VendorRow(
      aliasKey: data.aliasKey.present ? data.aliasKey.value : this.aliasKey,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      origin: data.origin.present ? data.origin.value : this.origin,
      flow: data.flow.present ? data.flow.value : this.flow,
      isMonthlyCommitment: data.isMonthlyCommitment.present
          ? data.isMonthlyCommitment.value
          : this.isMonthlyCommitment,
      defaultDueDay: data.defaultDueDay.present
          ? data.defaultDueDay.value
          : this.defaultDueDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VendorRow(')
          ..write('aliasKey: $aliasKey, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('origin: $origin, ')
          ..write('flow: $flow, ')
          ..write('isMonthlyCommitment: $isMonthlyCommitment, ')
          ..write('defaultDueDay: $defaultDueDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    aliasKey,
    name,
    category,
    origin,
    flow,
    isMonthlyCommitment,
    defaultDueDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VendorRow &&
          other.aliasKey == this.aliasKey &&
          other.name == this.name &&
          other.category == this.category &&
          other.origin == this.origin &&
          other.flow == this.flow &&
          other.isMonthlyCommitment == this.isMonthlyCommitment &&
          other.defaultDueDay == this.defaultDueDay);
}

class VendorsCompanion extends UpdateCompanion<VendorRow> {
  final Value<String> aliasKey;
  final Value<String> name;
  final Value<String> category;
  final Value<String> origin;
  final Value<String> flow;
  final Value<bool> isMonthlyCommitment;
  final Value<int?> defaultDueDay;
  final Value<int> rowid;
  const VendorsCompanion({
    this.aliasKey = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.origin = const Value.absent(),
    this.flow = const Value.absent(),
    this.isMonthlyCommitment = const Value.absent(),
    this.defaultDueDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VendorsCompanion.insert({
    required String aliasKey,
    required String name,
    required String category,
    required String origin,
    this.flow = const Value.absent(),
    this.isMonthlyCommitment = const Value.absent(),
    this.defaultDueDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : aliasKey = Value(aliasKey),
       name = Value(name),
       category = Value(category),
       origin = Value(origin);
  static Insertable<VendorRow> custom({
    Expression<String>? aliasKey,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? origin,
    Expression<String>? flow,
    Expression<bool>? isMonthlyCommitment,
    Expression<int>? defaultDueDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (aliasKey != null) 'alias_key': aliasKey,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (origin != null) 'origin': origin,
      if (flow != null) 'flow': flow,
      if (isMonthlyCommitment != null)
        'is_monthly_commitment': isMonthlyCommitment,
      if (defaultDueDay != null) 'default_due_day': defaultDueDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VendorsCompanion copyWith({
    Value<String>? aliasKey,
    Value<String>? name,
    Value<String>? category,
    Value<String>? origin,
    Value<String>? flow,
    Value<bool>? isMonthlyCommitment,
    Value<int?>? defaultDueDay,
    Value<int>? rowid,
  }) {
    return VendorsCompanion(
      aliasKey: aliasKey ?? this.aliasKey,
      name: name ?? this.name,
      category: category ?? this.category,
      origin: origin ?? this.origin,
      flow: flow ?? this.flow,
      isMonthlyCommitment: isMonthlyCommitment ?? this.isMonthlyCommitment,
      defaultDueDay: defaultDueDay ?? this.defaultDueDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (aliasKey.present) {
      map['alias_key'] = Variable<String>(aliasKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (isMonthlyCommitment.present) {
      map['is_monthly_commitment'] = Variable<bool>(isMonthlyCommitment.value);
    }
    if (defaultDueDay.present) {
      map['default_due_day'] = Variable<int>(defaultDueDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VendorsCompanion(')
          ..write('aliasKey: $aliasKey, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('origin: $origin, ')
          ..write('flow: $flow, ')
          ..write('isMonthlyCommitment: $isMonthlyCommitment, ')
          ..write('defaultDueDay: $defaultDueDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$WorkbenchDatabase extends GeneratedDatabase {
  _$WorkbenchDatabase(QueryExecutor e) : super(e);
  $WorkbenchDatabaseManager get managers => $WorkbenchDatabaseManager(this);
  late final $SourceArchivesTable sourceArchives = $SourceArchivesTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $BalanceObservationsTable balanceObservations =
      $BalanceObservationsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $DailyJournalEntriesTable dailyJournalEntries =
      $DailyJournalEntriesTable(this);
  late final $PayeeRulesTable payeeRules = $PayeeRulesTable(this);
  late final $CardStatementsTable cardStatements = $CardStatementsTable(this);
  late final $CommitmentsTable commitments = $CommitmentsTable(this);
  late final $TripsTable trips = $TripsTable(this);
  late final $TripExpensesTable tripExpenses = $TripExpensesTable(this);
  late final $WaitingListItemsTable waitingListItems = $WaitingListItemsTable(
    this,
  );
  late final $SavingsGoalsTable savingsGoals = $SavingsGoalsTable(this);
  late final $WidgetPlacementsTable widgetPlacements = $WidgetPlacementsTable(
    this,
  );
  late final $SavedSummariesTable savedSummaries = $SavedSummariesTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final $VendorsTable vendors = $VendorsTable(this);
  late final Index idxTxnEffectiveAt = Index(
    'idx_txn_effective_at',
    'CREATE INDEX idx_txn_effective_at ON transactions (effective_at)',
  );
  late final Index idxTxnTopSpends = Index(
    'idx_txn_top_spends',
    'CREATE INDEX idx_txn_top_spends ON transactions (flow, is_duplicate, transfer_hold_active, effective_at, effective_personal_paise)',
  );
  late final Index idxTxnAccount = Index(
    'idx_txn_account',
    'CREATE INDEX idx_txn_account ON transactions (account_id, effective_at)',
  );
  late final Index idxTxnFingerprint = Index(
    'idx_txn_fingerprint',
    'CREATE INDEX idx_txn_fingerprint ON transactions (fingerprint)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sourceArchives,
    accounts,
    balanceObservations,
    transactions,
    dailyJournalEntries,
    payeeRules,
    cardStatements,
    commitments,
    trips,
    tripExpenses,
    waitingListItems,
    savingsGoals,
    widgetPlacements,
    savedSummaries,
    appPreferences,
    vendors,
    idxTxnEffectiveAt,
    idxTxnTopSpends,
    idxTxnAccount,
    idxTxnFingerprint,
  ];
}

typedef $$SourceArchivesTableCreateCompanionBuilder =
    SourceArchivesCompanion Function({
      required String id,
      required String sourceType,
      required String sender,
      required String body,
      required DateTime receivedAt,
      required String fingerprint,
      Value<bool> isDeleted,
      Value<int> rowid,
    });
typedef $$SourceArchivesTableUpdateCompanionBuilder =
    SourceArchivesCompanion Function({
      Value<String> id,
      Value<String> sourceType,
      Value<String> sender,
      Value<String> body,
      Value<DateTime> receivedAt,
      Value<String> fingerprint,
      Value<bool> isDeleted,
      Value<int> rowid,
    });

class $$SourceArchivesTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $SourceArchivesTable> {
  $$SourceArchivesTableFilterComposer({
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

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SourceArchivesTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $SourceArchivesTable> {
  $$SourceArchivesTableOrderingComposer({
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

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourceArchivesTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $SourceArchivesTable> {
  $$SourceArchivesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);
}

class $$SourceArchivesTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $SourceArchivesTable,
          SourceArchiveRow,
          $$SourceArchivesTableFilterComposer,
          $$SourceArchivesTableOrderingComposer,
          $$SourceArchivesTableAnnotationComposer,
          $$SourceArchivesTableCreateCompanionBuilder,
          $$SourceArchivesTableUpdateCompanionBuilder,
          (
            SourceArchiveRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $SourceArchivesTable,
              SourceArchiveRow
            >,
          ),
          SourceArchiveRow,
          PrefetchHooks Function()
        > {
  $$SourceArchivesTableTableManager(
    _$WorkbenchDatabase db,
    $SourceArchivesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourceArchivesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourceArchivesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourceArchivesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceArchivesCompanion(
                id: id,
                sourceType: sourceType,
                sender: sender,
                body: body,
                receivedAt: receivedAt,
                fingerprint: fingerprint,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceType,
                required String sender,
                required String body,
                required DateTime receivedAt,
                required String fingerprint,
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceArchivesCompanion.insert(
                id: id,
                sourceType: sourceType,
                sender: sender,
                body: body,
                receivedAt: receivedAt,
                fingerprint: fingerprint,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourceArchivesTable, SourceArchiveRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $SourceArchivesTable,
                    SourceArchiveRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SourceArchivesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $SourceArchivesTable,
      SourceArchiveRow,
      $$SourceArchivesTableFilterComposer,
      $$SourceArchivesTableOrderingComposer,
      $$SourceArchivesTableAnnotationComposer,
      $$SourceArchivesTableCreateCompanionBuilder,
      $$SourceArchivesTableUpdateCompanionBuilder,
      (
        SourceArchiveRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $SourceArchivesTable,
          SourceArchiveRow
        >,
      ),
      SourceArchiveRow,
      PrefetchHooks Function()
    >;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String name,
  required String institution,
  required String last4,
  required String kind,
  Value<int?> manualBalancePaise,
  Value<DateTime?> manualBalanceUpdatedAt,
  Value<int?> creditLimitPaise,
  Value<int> statementCloseDay,
  Value<int?> dueDay,
  Value<int?> aprBps,
  Value<bool> isIncluded,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> institution,
  Value<String> last4,
  Value<String> kind,
  Value<int?> manualBalancePaise,
  Value<DateTime?> manualBalanceUpdatedAt,
  Value<int?> creditLimitPaise,
  Value<int> statementCloseDay,
  Value<int?> dueDay,
  Value<int?> aprBps,
  Value<bool> isIncluded,
  Value<int> rowid,
});

class $$AccountsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $AccountsTable> {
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get last4 => $composableBuilder(
    column: $table.last4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get manualBalancePaise => $composableBuilder(
    column: $table.manualBalancePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get manualBalanceUpdatedAt => $composableBuilder(
    column: $table.manualBalanceUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimitPaise => $composableBuilder(
    column: $table.creditLimitPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statementCloseDay => $composableBuilder(
    column: $table.statementCloseDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aprBps => $composableBuilder(
    column: $table.aprBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isIncluded => $composableBuilder(
    column: $table.isIncluded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $AccountsTable> {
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get last4 => $composableBuilder(
    column: $table.last4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get manualBalancePaise => $composableBuilder(
    column: $table.manualBalancePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get manualBalanceUpdatedAt => $composableBuilder(
    column: $table.manualBalanceUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimitPaise => $composableBuilder(
    column: $table.creditLimitPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statementCloseDay => $composableBuilder(
    column: $table.statementCloseDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aprBps => $composableBuilder(
    column: $table.aprBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isIncluded => $composableBuilder(
    column: $table.isIncluded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get last4 =>
      $composableBuilder(column: $table.last4, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get manualBalancePaise => $composableBuilder(
    column: $table.manualBalancePaise,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get manualBalanceUpdatedAt => $composableBuilder(
    column: $table.manualBalanceUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditLimitPaise => $composableBuilder(
    column: $table.creditLimitPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statementCloseDay => $composableBuilder(
    column: $table.statementCloseDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get aprBps =>
      $composableBuilder(column: $table.aprBps, builder: (column) => column);

  GeneratedColumn<bool> get isIncluded => $composableBuilder(
    column: $table.isIncluded,
    builder: (column) => column,
  );
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $AccountsTable,
          AccountRow,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (
            AccountRow,
            BaseReferences<_$WorkbenchDatabase, $AccountsTable, AccountRow>,
          ),
          AccountRow,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$WorkbenchDatabase db, $AccountsTable table)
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
                Value<String> name = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<String> last4 = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> manualBalancePaise = const Value.absent(),
                Value<DateTime?> manualBalanceUpdatedAt = const Value.absent(),
                Value<int?> creditLimitPaise = const Value.absent(),
                Value<int> statementCloseDay = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> aprBps = const Value.absent(),
                Value<bool> isIncluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                name: name,
                institution: institution,
                last4: last4,
                kind: kind,
                manualBalancePaise: manualBalancePaise,
                manualBalanceUpdatedAt: manualBalanceUpdatedAt,
                creditLimitPaise: creditLimitPaise,
                statementCloseDay: statementCloseDay,
                dueDay: dueDay,
                aprBps: aprBps,
                isIncluded: isIncluded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String institution,
                required String last4,
                required String kind,
                Value<int?> manualBalancePaise = const Value.absent(),
                Value<DateTime?> manualBalanceUpdatedAt = const Value.absent(),
                Value<int?> creditLimitPaise = const Value.absent(),
                Value<int> statementCloseDay = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> aprBps = const Value.absent(),
                Value<bool> isIncluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                name: name,
                institution: institution,
                last4: last4,
                kind: kind,
                manualBalancePaise: manualBalancePaise,
                manualBalanceUpdatedAt: manualBalanceUpdatedAt,
                creditLimitPaise: creditLimitPaise,
                statementCloseDay: statementCloseDay,
                dueDay: dueDay,
                aprBps: aprBps,
                isIncluded: isIncluded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, AccountRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $AccountsTable,
                    AccountRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $AccountsTable,
      AccountRow,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (
        AccountRow,
        BaseReferences<_$WorkbenchDatabase, $AccountsTable, AccountRow>,
      ),
      AccountRow,
      PrefetchHooks Function()
    >;
typedef $$BalanceObservationsTableCreateCompanionBuilder =
    BalanceObservationsCompanion Function({
      required String id,
      required String accountId,
      required DateTime observedAt,
      required int balancePaise,
      Value<int?> availableCreditPaise,
      Value<int?> reportedOutstandingPaise,
      Value<String?> sourceId,
      Value<bool> isValid,
      Value<int> rowid,
    });
typedef $$BalanceObservationsTableUpdateCompanionBuilder =
    BalanceObservationsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<DateTime> observedAt,
      Value<int> balancePaise,
      Value<int?> availableCreditPaise,
      Value<int?> reportedOutstandingPaise,
      Value<String?> sourceId,
      Value<bool> isValid,
      Value<int> rowid,
    });

class $$BalanceObservationsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $BalanceObservationsTable> {
  $$BalanceObservationsTableFilterComposer({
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

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balancePaise => $composableBuilder(
    column: $table.balancePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get availableCreditPaise => $composableBuilder(
    column: $table.availableCreditPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reportedOutstandingPaise => $composableBuilder(
    column: $table.reportedOutstandingPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isValid => $composableBuilder(
    column: $table.isValid,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BalanceObservationsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $BalanceObservationsTable> {
  $$BalanceObservationsTableOrderingComposer({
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

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balancePaise => $composableBuilder(
    column: $table.balancePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableCreditPaise => $composableBuilder(
    column: $table.availableCreditPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reportedOutstandingPaise => $composableBuilder(
    column: $table.reportedOutstandingPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isValid => $composableBuilder(
    column: $table.isValid,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BalanceObservationsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $BalanceObservationsTable> {
  $$BalanceObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get balancePaise => $composableBuilder(
    column: $table.balancePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get availableCreditPaise => $composableBuilder(
    column: $table.availableCreditPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reportedOutstandingPaise => $composableBuilder(
    column: $table.reportedOutstandingPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<bool> get isValid =>
      $composableBuilder(column: $table.isValid, builder: (column) => column);
}

class $$BalanceObservationsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $BalanceObservationsTable,
          BalanceObservationRow,
          $$BalanceObservationsTableFilterComposer,
          $$BalanceObservationsTableOrderingComposer,
          $$BalanceObservationsTableAnnotationComposer,
          $$BalanceObservationsTableCreateCompanionBuilder,
          $$BalanceObservationsTableUpdateCompanionBuilder,
          (
            BalanceObservationRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $BalanceObservationsTable,
              BalanceObservationRow
            >,
          ),
          BalanceObservationRow,
          PrefetchHooks Function()
        > {
  $$BalanceObservationsTableTableManager(
    _$WorkbenchDatabase db,
    $BalanceObservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BalanceObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BalanceObservationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BalanceObservationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<DateTime> observedAt = const Value.absent(),
                Value<int> balancePaise = const Value.absent(),
                Value<int?> availableCreditPaise = const Value.absent(),
                Value<int?> reportedOutstandingPaise = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<bool> isValid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BalanceObservationsCompanion(
                id: id,
                accountId: accountId,
                observedAt: observedAt,
                balancePaise: balancePaise,
                availableCreditPaise: availableCreditPaise,
                reportedOutstandingPaise: reportedOutstandingPaise,
                sourceId: sourceId,
                isValid: isValid,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required DateTime observedAt,
                required int balancePaise,
                Value<int?> availableCreditPaise = const Value.absent(),
                Value<int?> reportedOutstandingPaise = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<bool> isValid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BalanceObservationsCompanion.insert(
                id: id,
                accountId: accountId,
                observedAt: observedAt,
                balancePaise: balancePaise,
                availableCreditPaise: availableCreditPaise,
                reportedOutstandingPaise: reportedOutstandingPaise,
                sourceId: sourceId,
                isValid: isValid,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BalanceObservationsTable, BalanceObservationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $BalanceObservationsTable,
                    BalanceObservationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BalanceObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $BalanceObservationsTable,
      BalanceObservationRow,
      $$BalanceObservationsTableFilterComposer,
      $$BalanceObservationsTableOrderingComposer,
      $$BalanceObservationsTableAnnotationComposer,
      $$BalanceObservationsTableCreateCompanionBuilder,
      $$BalanceObservationsTableUpdateCompanionBuilder,
      (
        BalanceObservationRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $BalanceObservationsTable,
          BalanceObservationRow
        >,
      ),
      BalanceObservationRow,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String fingerprint,
      required String accountId,
      Value<String?> linkedAccountId,
      required String flow,
      required int amountPaise,
      required bool isDebit,
      Value<int?> personalSharePaise,
      Value<int> refundAdjustmentPaise,
      Value<int> effectivePersonalPaise,
      Value<bool> transferHoldActive,
      Value<bool> isDuplicate,
      Value<String?> duplicateOfId,
      Value<bool> isCardFundedUpi,
      required String paymentMethod,
      required String category,
      required String payee,
      Value<String> note,
      Value<String> tagsJson,
      required DateTime effectiveAt,
      Value<String?> sourceRecordId,
      Value<bool> hasExplicitUserChoice,
      Value<String?> locationLabel,
      Value<String?> referenceNumber,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> fingerprint,
      Value<String> accountId,
      Value<String?> linkedAccountId,
      Value<String> flow,
      Value<int> amountPaise,
      Value<bool> isDebit,
      Value<int?> personalSharePaise,
      Value<int> refundAdjustmentPaise,
      Value<int> effectivePersonalPaise,
      Value<bool> transferHoldActive,
      Value<bool> isDuplicate,
      Value<String?> duplicateOfId,
      Value<bool> isCardFundedUpi,
      Value<String> paymentMethod,
      Value<String> category,
      Value<String> payee,
      Value<String> note,
      Value<String> tagsJson,
      Value<DateTime> effectiveAt,
      Value<String?> sourceRecordId,
      Value<bool> hasExplicitUserChoice,
      Value<String?> locationLabel,
      Value<String?> referenceNumber,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedAccountId => $composableBuilder(
    column: $table.linkedAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDebit => $composableBuilder(
    column: $table.isDebit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personalSharePaise => $composableBuilder(
    column: $table.personalSharePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refundAdjustmentPaise => $composableBuilder(
    column: $table.refundAdjustmentPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effectivePersonalPaise => $composableBuilder(
    column: $table.effectivePersonalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get transferHoldActive => $composableBuilder(
    column: $table.transferHoldActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDuplicate => $composableBuilder(
    column: $table.isDuplicate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCardFundedUpi => $composableBuilder(
    column: $table.isCardFundedUpi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get effectiveAt => $composableBuilder(
    column: $table.effectiveAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasExplicitUserChoice => $composableBuilder(
    column: $table.hasExplicitUserChoice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedAccountId => $composableBuilder(
    column: $table.linkedAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDebit => $composableBuilder(
    column: $table.isDebit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personalSharePaise => $composableBuilder(
    column: $table.personalSharePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refundAdjustmentPaise => $composableBuilder(
    column: $table.refundAdjustmentPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effectivePersonalPaise => $composableBuilder(
    column: $table.effectivePersonalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get transferHoldActive => $composableBuilder(
    column: $table.transferHoldActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDuplicate => $composableBuilder(
    column: $table.isDuplicate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCardFundedUpi => $composableBuilder(
    column: $table.isCardFundedUpi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get effectiveAt => $composableBuilder(
    column: $table.effectiveAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasExplicitUserChoice => $composableBuilder(
    column: $table.hasExplicitUserChoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get linkedAccountId => $composableBuilder(
    column: $table.linkedAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDebit =>
      $composableBuilder(column: $table.isDebit, builder: (column) => column);

  GeneratedColumn<int> get personalSharePaise => $composableBuilder(
    column: $table.personalSharePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refundAdjustmentPaise => $composableBuilder(
    column: $table.refundAdjustmentPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get effectivePersonalPaise => $composableBuilder(
    column: $table.effectivePersonalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get transferHoldActive => $composableBuilder(
    column: $table.transferHoldActive,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDuplicate => $composableBuilder(
    column: $table.isDuplicate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get duplicateOfId => $composableBuilder(
    column: $table.duplicateOfId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCardFundedUpi => $composableBuilder(
    column: $table.isCardFundedUpi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get payee =>
      $composableBuilder(column: $table.payee, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get effectiveAt => $composableBuilder(
    column: $table.effectiveAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasExplicitUserChoice => $composableBuilder(
    column: $table.hasExplicitUserChoice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => column,
  );
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $TransactionsTable,
          TransactionRow,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            TransactionRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $TransactionsTable,
              TransactionRow
            >,
          ),
          TransactionRow,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(
    _$WorkbenchDatabase db,
    $TransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> linkedAccountId = const Value.absent(),
                Value<String> flow = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<bool> isDebit = const Value.absent(),
                Value<int?> personalSharePaise = const Value.absent(),
                Value<int> refundAdjustmentPaise = const Value.absent(),
                Value<int> effectivePersonalPaise = const Value.absent(),
                Value<bool> transferHoldActive = const Value.absent(),
                Value<bool> isDuplicate = const Value.absent(),
                Value<String?> duplicateOfId = const Value.absent(),
                Value<bool> isCardFundedUpi = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> payee = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<DateTime> effectiveAt = const Value.absent(),
                Value<String?> sourceRecordId = const Value.absent(),
                Value<bool> hasExplicitUserChoice = const Value.absent(),
                Value<String?> locationLabel = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                fingerprint: fingerprint,
                accountId: accountId,
                linkedAccountId: linkedAccountId,
                flow: flow,
                amountPaise: amountPaise,
                isDebit: isDebit,
                personalSharePaise: personalSharePaise,
                refundAdjustmentPaise: refundAdjustmentPaise,
                effectivePersonalPaise: effectivePersonalPaise,
                transferHoldActive: transferHoldActive,
                isDuplicate: isDuplicate,
                duplicateOfId: duplicateOfId,
                isCardFundedUpi: isCardFundedUpi,
                paymentMethod: paymentMethod,
                category: category,
                payee: payee,
                note: note,
                tagsJson: tagsJson,
                effectiveAt: effectiveAt,
                sourceRecordId: sourceRecordId,
                hasExplicitUserChoice: hasExplicitUserChoice,
                locationLabel: locationLabel,
                referenceNumber: referenceNumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fingerprint,
                required String accountId,
                Value<String?> linkedAccountId = const Value.absent(),
                required String flow,
                required int amountPaise,
                required bool isDebit,
                Value<int?> personalSharePaise = const Value.absent(),
                Value<int> refundAdjustmentPaise = const Value.absent(),
                Value<int> effectivePersonalPaise = const Value.absent(),
                Value<bool> transferHoldActive = const Value.absent(),
                Value<bool> isDuplicate = const Value.absent(),
                Value<String?> duplicateOfId = const Value.absent(),
                Value<bool> isCardFundedUpi = const Value.absent(),
                required String paymentMethod,
                required String category,
                required String payee,
                Value<String> note = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                required DateTime effectiveAt,
                Value<String?> sourceRecordId = const Value.absent(),
                Value<bool> hasExplicitUserChoice = const Value.absent(),
                Value<String?> locationLabel = const Value.absent(),
                Value<String?> referenceNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                fingerprint: fingerprint,
                accountId: accountId,
                linkedAccountId: linkedAccountId,
                flow: flow,
                amountPaise: amountPaise,
                isDebit: isDebit,
                personalSharePaise: personalSharePaise,
                refundAdjustmentPaise: refundAdjustmentPaise,
                effectivePersonalPaise: effectivePersonalPaise,
                transferHoldActive: transferHoldActive,
                isDuplicate: isDuplicate,
                duplicateOfId: duplicateOfId,
                isCardFundedUpi: isCardFundedUpi,
                paymentMethod: paymentMethod,
                category: category,
                payee: payee,
                note: note,
                tagsJson: tagsJson,
                effectiveAt: effectiveAt,
                sourceRecordId: sourceRecordId,
                hasExplicitUserChoice: hasExplicitUserChoice,
                locationLabel: locationLabel,
                referenceNumber: referenceNumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, TransactionRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $TransactionsTable,
                    TransactionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $TransactionsTable,
      TransactionRow,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        TransactionRow,
        BaseReferences<_$WorkbenchDatabase, $TransactionsTable, TransactionRow>,
      ),
      TransactionRow,
      PrefetchHooks Function()
    >;
typedef $$DailyJournalEntriesTableCreateCompanionBuilder =
    DailyJournalEntriesCompanion Function({
      required String id,
      required String transactionId,
      required String fieldName,
      Value<String?> previousValue,
      Value<String?> newValue,
      required DateTime editedAt,
      Value<int> rowid,
    });
typedef $$DailyJournalEntriesTableUpdateCompanionBuilder =
    DailyJournalEntriesCompanion Function({
      Value<String> id,
      Value<String> transactionId,
      Value<String> fieldName,
      Value<String?> previousValue,
      Value<String?> newValue,
      Value<DateTime> editedAt,
      Value<int> rowid,
    });

class $$DailyJournalEntriesTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $DailyJournalEntriesTable> {
  $$DailyJournalEntriesTableFilterComposer({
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

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousValue => $composableBuilder(
    column: $table.previousValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyJournalEntriesTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $DailyJournalEntriesTable> {
  $$DailyJournalEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldName => $composableBuilder(
    column: $table.fieldName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousValue => $composableBuilder(
    column: $table.previousValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyJournalEntriesTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $DailyJournalEntriesTable> {
  $$DailyJournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumn<String> get previousValue => $composableBuilder(
    column: $table.previousValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get newValue =>
      $composableBuilder(column: $table.newValue, builder: (column) => column);

  GeneratedColumn<DateTime> get editedAt =>
      $composableBuilder(column: $table.editedAt, builder: (column) => column);
}

class $$DailyJournalEntriesTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $DailyJournalEntriesTable,
          DailyJournalRow,
          $$DailyJournalEntriesTableFilterComposer,
          $$DailyJournalEntriesTableOrderingComposer,
          $$DailyJournalEntriesTableAnnotationComposer,
          $$DailyJournalEntriesTableCreateCompanionBuilder,
          $$DailyJournalEntriesTableUpdateCompanionBuilder,
          (
            DailyJournalRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $DailyJournalEntriesTable,
              DailyJournalRow
            >,
          ),
          DailyJournalRow,
          PrefetchHooks Function()
        > {
  $$DailyJournalEntriesTableTableManager(
    _$WorkbenchDatabase db,
    $DailyJournalEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyJournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyJournalEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyJournalEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> fieldName = const Value.absent(),
                Value<String?> previousValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<DateTime> editedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyJournalEntriesCompanion(
                id: id,
                transactionId: transactionId,
                fieldName: fieldName,
                previousValue: previousValue,
                newValue: newValue,
                editedAt: editedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String transactionId,
                required String fieldName,
                Value<String?> previousValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                required DateTime editedAt,
                Value<int> rowid = const Value.absent(),
              }) => DailyJournalEntriesCompanion.insert(
                id: id,
                transactionId: transactionId,
                fieldName: fieldName,
                previousValue: previousValue,
                newValue: newValue,
                editedAt: editedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyJournalEntriesTable, DailyJournalRow>(
                    table,
                  ),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $DailyJournalEntriesTable,
                    DailyJournalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyJournalEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $DailyJournalEntriesTable,
      DailyJournalRow,
      $$DailyJournalEntriesTableFilterComposer,
      $$DailyJournalEntriesTableOrderingComposer,
      $$DailyJournalEntriesTableAnnotationComposer,
      $$DailyJournalEntriesTableCreateCompanionBuilder,
      $$DailyJournalEntriesTableUpdateCompanionBuilder,
      (
        DailyJournalRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $DailyJournalEntriesTable,
          DailyJournalRow
        >,
      ),
      DailyJournalRow,
      PrefetchHooks Function()
    >;
typedef $$PayeeRulesTableCreateCompanionBuilder = PayeeRulesCompanion Function({
  required String id,
  required String payeePattern,
  required String category,
  required String flow,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$PayeeRulesTableUpdateCompanionBuilder = PayeeRulesCompanion Function({
  Value<String> id,
  Value<String> payeePattern,
  Value<String> category,
  Value<String> flow,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$PayeeRulesTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $PayeeRulesTable> {
  $$PayeeRulesTableFilterComposer({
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

  ColumnFilters<String> get payeePattern => $composableBuilder(
    column: $table.payeePattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PayeeRulesTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $PayeeRulesTable> {
  $$PayeeRulesTableOrderingComposer({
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

  ColumnOrderings<String> get payeePattern => $composableBuilder(
    column: $table.payeePattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PayeeRulesTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $PayeeRulesTable> {
  $$PayeeRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payeePattern => $composableBuilder(
    column: $table.payeePattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PayeeRulesTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $PayeeRulesTable,
          PayeeRuleRow,
          $$PayeeRulesTableFilterComposer,
          $$PayeeRulesTableOrderingComposer,
          $$PayeeRulesTableAnnotationComposer,
          $$PayeeRulesTableCreateCompanionBuilder,
          $$PayeeRulesTableUpdateCompanionBuilder,
          (
            PayeeRuleRow,
            BaseReferences<_$WorkbenchDatabase, $PayeeRulesTable, PayeeRuleRow>,
          ),
          PayeeRuleRow,
          PrefetchHooks Function()
        > {
  $$PayeeRulesTableTableManager(_$WorkbenchDatabase db, $PayeeRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayeeRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayeeRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayeeRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payeePattern = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> flow = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PayeeRulesCompanion(
                id: id,
                payeePattern: payeePattern,
                category: category,
                flow: flow,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String payeePattern,
                required String category,
                required String flow,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PayeeRulesCompanion.insert(
                id: id,
                payeePattern: payeePattern,
                category: category,
                flow: flow,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PayeeRulesTable, PayeeRuleRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $PayeeRulesTable,
                    PayeeRuleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PayeeRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $PayeeRulesTable,
      PayeeRuleRow,
      $$PayeeRulesTableFilterComposer,
      $$PayeeRulesTableOrderingComposer,
      $$PayeeRulesTableAnnotationComposer,
      $$PayeeRulesTableCreateCompanionBuilder,
      $$PayeeRulesTableUpdateCompanionBuilder,
      (
        PayeeRuleRow,
        BaseReferences<_$WorkbenchDatabase, $PayeeRulesTable, PayeeRuleRow>,
      ),
      PayeeRuleRow,
      PrefetchHooks Function()
    >;
typedef $$CardStatementsTableCreateCompanionBuilder =
    CardStatementsCompanion Function({
      required String id,
      required String cardAccountId,
      required DateTime cycleStart,
      required DateTime cycleClose,
      required DateTime dueDate,
      required int statementBalancePaise,
      required int minimumDuePaise,
      Value<int?> aprBps,
      Value<bool> isEmiOffer,
      Value<int> rowid,
    });
typedef $$CardStatementsTableUpdateCompanionBuilder =
    CardStatementsCompanion Function({
      Value<String> id,
      Value<String> cardAccountId,
      Value<DateTime> cycleStart,
      Value<DateTime> cycleClose,
      Value<DateTime> dueDate,
      Value<int> statementBalancePaise,
      Value<int> minimumDuePaise,
      Value<int?> aprBps,
      Value<bool> isEmiOffer,
      Value<int> rowid,
    });

class $$CardStatementsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $CardStatementsTable> {
  $$CardStatementsTableFilterComposer({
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

  ColumnFilters<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cycleClose => $composableBuilder(
    column: $table.cycleClose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statementBalancePaise => $composableBuilder(
    column: $table.statementBalancePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumDuePaise => $composableBuilder(
    column: $table.minimumDuePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aprBps => $composableBuilder(
    column: $table.aprBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEmiOffer => $composableBuilder(
    column: $table.isEmiOffer,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardStatementsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $CardStatementsTable> {
  $$CardStatementsTableOrderingComposer({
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

  ColumnOrderings<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cycleClose => $composableBuilder(
    column: $table.cycleClose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statementBalancePaise => $composableBuilder(
    column: $table.statementBalancePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumDuePaise => $composableBuilder(
    column: $table.minimumDuePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aprBps => $composableBuilder(
    column: $table.aprBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEmiOffer => $composableBuilder(
    column: $table.isEmiOffer,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardStatementsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $CardStatementsTable> {
  $$CardStatementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cycleClose => $composableBuilder(
    column: $table.cycleClose,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get statementBalancePaise => $composableBuilder(
    column: $table.statementBalancePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minimumDuePaise => $composableBuilder(
    column: $table.minimumDuePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get aprBps =>
      $composableBuilder(column: $table.aprBps, builder: (column) => column);

  GeneratedColumn<bool> get isEmiOffer => $composableBuilder(
    column: $table.isEmiOffer,
    builder: (column) => column,
  );
}

class $$CardStatementsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $CardStatementsTable,
          CardStatementRow,
          $$CardStatementsTableFilterComposer,
          $$CardStatementsTableOrderingComposer,
          $$CardStatementsTableAnnotationComposer,
          $$CardStatementsTableCreateCompanionBuilder,
          $$CardStatementsTableUpdateCompanionBuilder,
          (
            CardStatementRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $CardStatementsTable,
              CardStatementRow
            >,
          ),
          CardStatementRow,
          PrefetchHooks Function()
        > {
  $$CardStatementsTableTableManager(
    _$WorkbenchDatabase db,
    $CardStatementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardStatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardStatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardStatementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cardAccountId = const Value.absent(),
                Value<DateTime> cycleStart = const Value.absent(),
                Value<DateTime> cycleClose = const Value.absent(),
                Value<DateTime> dueDate = const Value.absent(),
                Value<int> statementBalancePaise = const Value.absent(),
                Value<int> minimumDuePaise = const Value.absent(),
                Value<int?> aprBps = const Value.absent(),
                Value<bool> isEmiOffer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardStatementsCompanion(
                id: id,
                cardAccountId: cardAccountId,
                cycleStart: cycleStart,
                cycleClose: cycleClose,
                dueDate: dueDate,
                statementBalancePaise: statementBalancePaise,
                minimumDuePaise: minimumDuePaise,
                aprBps: aprBps,
                isEmiOffer: isEmiOffer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cardAccountId,
                required DateTime cycleStart,
                required DateTime cycleClose,
                required DateTime dueDate,
                required int statementBalancePaise,
                required int minimumDuePaise,
                Value<int?> aprBps = const Value.absent(),
                Value<bool> isEmiOffer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardStatementsCompanion.insert(
                id: id,
                cardAccountId: cardAccountId,
                cycleStart: cycleStart,
                cycleClose: cycleClose,
                dueDate: dueDate,
                statementBalancePaise: statementBalancePaise,
                minimumDuePaise: minimumDuePaise,
                aprBps: aprBps,
                isEmiOffer: isEmiOffer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardStatementsTable, CardStatementRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $CardStatementsTable,
                    CardStatementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardStatementsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $CardStatementsTable,
      CardStatementRow,
      $$CardStatementsTableFilterComposer,
      $$CardStatementsTableOrderingComposer,
      $$CardStatementsTableAnnotationComposer,
      $$CardStatementsTableCreateCompanionBuilder,
      $$CardStatementsTableUpdateCompanionBuilder,
      (
        CardStatementRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $CardStatementsTable,
          CardStatementRow
        >,
      ),
      CardStatementRow,
      PrefetchHooks Function()
    >;
typedef $$CommitmentsTableCreateCompanionBuilder =
    CommitmentsCompanion Function({
      required String id,
      required String title,
      required int amountPaise,
      required DateTime dueAt,
      required String category,
      Value<String?> accountId,
      Value<String?> cardAccountId,
      Value<bool> isIncluded,
      Value<String?> matchedTransactionId,
      Value<bool> isReminderOnly,
      Value<bool> isEstimate,
      Value<bool> isUncertainMatch,
      Value<String> frequency,
      Value<int> rowid,
    });
typedef $$CommitmentsTableUpdateCompanionBuilder =
    CommitmentsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> amountPaise,
      Value<DateTime> dueAt,
      Value<String> category,
      Value<String?> accountId,
      Value<String?> cardAccountId,
      Value<bool> isIncluded,
      Value<String?> matchedTransactionId,
      Value<bool> isReminderOnly,
      Value<bool> isEstimate,
      Value<bool> isUncertainMatch,
      Value<String> frequency,
      Value<int> rowid,
    });

class $$CommitmentsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $CommitmentsTable> {
  $$CommitmentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isIncluded => $composableBuilder(
    column: $table.isIncluded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchedTransactionId => $composableBuilder(
    column: $table.matchedTransactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReminderOnly => $composableBuilder(
    column: $table.isReminderOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEstimate => $composableBuilder(
    column: $table.isEstimate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUncertainMatch => $composableBuilder(
    column: $table.isUncertainMatch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommitmentsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $CommitmentsTable> {
  $$CommitmentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isIncluded => $composableBuilder(
    column: $table.isIncluded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchedTransactionId => $composableBuilder(
    column: $table.matchedTransactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReminderOnly => $composableBuilder(
    column: $table.isReminderOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEstimate => $composableBuilder(
    column: $table.isEstimate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUncertainMatch => $composableBuilder(
    column: $table.isUncertainMatch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommitmentsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $CommitmentsTable> {
  $$CommitmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isIncluded => $composableBuilder(
    column: $table.isIncluded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchedTransactionId => $composableBuilder(
    column: $table.matchedTransactionId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isReminderOnly => $composableBuilder(
    column: $table.isReminderOnly,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEstimate => $composableBuilder(
    column: $table.isEstimate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUncertainMatch => $composableBuilder(
    column: $table.isUncertainMatch,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);
}

class $$CommitmentsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $CommitmentsTable,
          CommitmentRow,
          $$CommitmentsTableFilterComposer,
          $$CommitmentsTableOrderingComposer,
          $$CommitmentsTableAnnotationComposer,
          $$CommitmentsTableCreateCompanionBuilder,
          $$CommitmentsTableUpdateCompanionBuilder,
          (
            CommitmentRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $CommitmentsTable,
              CommitmentRow
            >,
          ),
          CommitmentRow,
          PrefetchHooks Function()
        > {
  $$CommitmentsTableTableManager(
    _$WorkbenchDatabase db,
    $CommitmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommitmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommitmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommitmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String?> cardAccountId = const Value.absent(),
                Value<bool> isIncluded = const Value.absent(),
                Value<String?> matchedTransactionId = const Value.absent(),
                Value<bool> isReminderOnly = const Value.absent(),
                Value<bool> isEstimate = const Value.absent(),
                Value<bool> isUncertainMatch = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommitmentsCompanion(
                id: id,
                title: title,
                amountPaise: amountPaise,
                dueAt: dueAt,
                category: category,
                accountId: accountId,
                cardAccountId: cardAccountId,
                isIncluded: isIncluded,
                matchedTransactionId: matchedTransactionId,
                isReminderOnly: isReminderOnly,
                isEstimate: isEstimate,
                isUncertainMatch: isUncertainMatch,
                frequency: frequency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int amountPaise,
                required DateTime dueAt,
                required String category,
                Value<String?> accountId = const Value.absent(),
                Value<String?> cardAccountId = const Value.absent(),
                Value<bool> isIncluded = const Value.absent(),
                Value<String?> matchedTransactionId = const Value.absent(),
                Value<bool> isReminderOnly = const Value.absent(),
                Value<bool> isEstimate = const Value.absent(),
                Value<bool> isUncertainMatch = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommitmentsCompanion.insert(
                id: id,
                title: title,
                amountPaise: amountPaise,
                dueAt: dueAt,
                category: category,
                accountId: accountId,
                cardAccountId: cardAccountId,
                isIncluded: isIncluded,
                matchedTransactionId: matchedTransactionId,
                isReminderOnly: isReminderOnly,
                isEstimate: isEstimate,
                isUncertainMatch: isUncertainMatch,
                frequency: frequency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommitmentsTable, CommitmentRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $CommitmentsTable,
                    CommitmentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommitmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $CommitmentsTable,
      CommitmentRow,
      $$CommitmentsTableFilterComposer,
      $$CommitmentsTableOrderingComposer,
      $$CommitmentsTableAnnotationComposer,
      $$CommitmentsTableCreateCompanionBuilder,
      $$CommitmentsTableUpdateCompanionBuilder,
      (
        CommitmentRow,
        BaseReferences<_$WorkbenchDatabase, $CommitmentsTable, CommitmentRow>,
      ),
      CommitmentRow,
      PrefetchHooks Function()
    >;
typedef $$TripsTableCreateCompanionBuilder = TripsCompanion Function({
  required String id,
  required String name,
  required String participantsJson,
  required DateTime createdAt,
  Value<bool> isSettled,
  Value<int> rowid,
});
typedef $$TripsTableUpdateCompanionBuilder = TripsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> participantsJson,
  Value<DateTime> createdAt,
  Value<bool> isSettled,
  Value<int> rowid,
});

class $$TripsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $TripsTable> {
  $$TripsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get participantsJson => $composableBuilder(
    column: $table.participantsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSettled => $composableBuilder(
    column: $table.isSettled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $TripsTable> {
  $$TripsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get participantsJson => $composableBuilder(
    column: $table.participantsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSettled => $composableBuilder(
    column: $table.isSettled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $TripsTable> {
  $$TripsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get participantsJson => $composableBuilder(
    column: $table.participantsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isSettled =>
      $composableBuilder(column: $table.isSettled, builder: (column) => column);
}

class $$TripsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $TripsTable,
          TripRow,
          $$TripsTableFilterComposer,
          $$TripsTableOrderingComposer,
          $$TripsTableAnnotationComposer,
          $$TripsTableCreateCompanionBuilder,
          $$TripsTableUpdateCompanionBuilder,
          (TripRow, BaseReferences<_$WorkbenchDatabase, $TripsTable, TripRow>),
          TripRow,
          PrefetchHooks Function()
        > {
  $$TripsTableTableManager(_$WorkbenchDatabase db, $TripsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> participantsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isSettled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion(
                id: id,
                name: name,
                participantsJson: participantsJson,
                createdAt: createdAt,
                isSettled: isSettled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String participantsJson,
                required DateTime createdAt,
                Value<bool> isSettled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion.insert(
                id: id,
                name: name,
                participantsJson: participantsJson,
                createdAt: createdAt,
                isSettled: isSettled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripsTable, TripRow>(table),
                  BaseReferences<_$WorkbenchDatabase, $TripsTable, TripRow>(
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

typedef $$TripsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $TripsTable,
      TripRow,
      $$TripsTableFilterComposer,
      $$TripsTableOrderingComposer,
      $$TripsTableAnnotationComposer,
      $$TripsTableCreateCompanionBuilder,
      $$TripsTableUpdateCompanionBuilder,
      (TripRow, BaseReferences<_$WorkbenchDatabase, $TripsTable, TripRow>),
      TripRow,
      PrefetchHooks Function()
    >;
typedef $$TripExpensesTableCreateCompanionBuilder =
    TripExpensesCompanion Function({
      required String id,
      required String tripId,
      required String title,
      required int totalPaise,
      required int personalSharePaise,
      required String paidBy,
      required String sharesJson,
      required DateTime createdAt,
      Value<bool> isSettlement,
      Value<int> rowid,
    });
typedef $$TripExpensesTableUpdateCompanionBuilder =
    TripExpensesCompanion Function({
      Value<String> id,
      Value<String> tripId,
      Value<String> title,
      Value<int> totalPaise,
      Value<int> personalSharePaise,
      Value<String> paidBy,
      Value<String> sharesJson,
      Value<DateTime> createdAt,
      Value<bool> isSettlement,
      Value<int> rowid,
    });

class $$TripExpensesTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $TripExpensesTable> {
  $$TripExpensesTableFilterComposer({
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

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPaise => $composableBuilder(
    column: $table.totalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personalSharePaise => $composableBuilder(
    column: $table.personalSharePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidBy => $composableBuilder(
    column: $table.paidBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharesJson => $composableBuilder(
    column: $table.sharesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSettlement => $composableBuilder(
    column: $table.isSettlement,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripExpensesTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $TripExpensesTable> {
  $$TripExpensesTableOrderingComposer({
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

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPaise => $composableBuilder(
    column: $table.totalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personalSharePaise => $composableBuilder(
    column: $table.personalSharePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidBy => $composableBuilder(
    column: $table.paidBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharesJson => $composableBuilder(
    column: $table.sharesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSettlement => $composableBuilder(
    column: $table.isSettlement,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripExpensesTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $TripExpensesTable> {
  $$TripExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get totalPaise => $composableBuilder(
    column: $table.totalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get personalSharePaise => $composableBuilder(
    column: $table.personalSharePaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paidBy =>
      $composableBuilder(column: $table.paidBy, builder: (column) => column);

  GeneratedColumn<String> get sharesJson => $composableBuilder(
    column: $table.sharesJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isSettlement => $composableBuilder(
    column: $table.isSettlement,
    builder: (column) => column,
  );
}

class $$TripExpensesTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $TripExpensesTable,
          TripExpenseRow,
          $$TripExpensesTableFilterComposer,
          $$TripExpensesTableOrderingComposer,
          $$TripExpensesTableAnnotationComposer,
          $$TripExpensesTableCreateCompanionBuilder,
          $$TripExpensesTableUpdateCompanionBuilder,
          (
            TripExpenseRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $TripExpensesTable,
              TripExpenseRow
            >,
          ),
          TripExpenseRow,
          PrefetchHooks Function()
        > {
  $$TripExpensesTableTableManager(
    _$WorkbenchDatabase db,
    $TripExpensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> totalPaise = const Value.absent(),
                Value<int> personalSharePaise = const Value.absent(),
                Value<String> paidBy = const Value.absent(),
                Value<String> sharesJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isSettlement = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripExpensesCompanion(
                id: id,
                tripId: tripId,
                title: title,
                totalPaise: totalPaise,
                personalSharePaise: personalSharePaise,
                paidBy: paidBy,
                sharesJson: sharesJson,
                createdAt: createdAt,
                isSettlement: isSettlement,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tripId,
                required String title,
                required int totalPaise,
                required int personalSharePaise,
                required String paidBy,
                required String sharesJson,
                required DateTime createdAt,
                Value<bool> isSettlement = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripExpensesCompanion.insert(
                id: id,
                tripId: tripId,
                title: title,
                totalPaise: totalPaise,
                personalSharePaise: personalSharePaise,
                paidBy: paidBy,
                sharesJson: sharesJson,
                createdAt: createdAt,
                isSettlement: isSettlement,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripExpensesTable, TripExpenseRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $TripExpensesTable,
                    TripExpenseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $TripExpensesTable,
      TripExpenseRow,
      $$TripExpensesTableFilterComposer,
      $$TripExpensesTableOrderingComposer,
      $$TripExpensesTableAnnotationComposer,
      $$TripExpensesTableCreateCompanionBuilder,
      $$TripExpensesTableUpdateCompanionBuilder,
      (
        TripExpenseRow,
        BaseReferences<_$WorkbenchDatabase, $TripExpensesTable, TripExpenseRow>,
      ),
      TripExpenseRow,
      PrefetchHooks Function()
    >;
typedef $$WaitingListItemsTableCreateCompanionBuilder =
    WaitingListItemsCompanion Function({
      required String id,
      required String title,
      required int pricePaise,
      Value<String> reason,
      Value<String> status,
      required DateTime createdAt,
      required DateTime remindAt,
      Value<int> rowid,
    });
typedef $$WaitingListItemsTableUpdateCompanionBuilder =
    WaitingListItemsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> pricePaise,
      Value<String> reason,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime> remindAt,
      Value<int> rowid,
    });

class $$WaitingListItemsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $WaitingListItemsTable> {
  $$WaitingListItemsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get remindAt => $composableBuilder(
    column: $table.remindAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaitingListItemsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $WaitingListItemsTable> {
  $$WaitingListItemsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get remindAt => $composableBuilder(
    column: $table.remindAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaitingListItemsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $WaitingListItemsTable> {
  $$WaitingListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get remindAt =>
      $composableBuilder(column: $table.remindAt, builder: (column) => column);
}

class $$WaitingListItemsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $WaitingListItemsTable,
          WaitingListItemRow,
          $$WaitingListItemsTableFilterComposer,
          $$WaitingListItemsTableOrderingComposer,
          $$WaitingListItemsTableAnnotationComposer,
          $$WaitingListItemsTableCreateCompanionBuilder,
          $$WaitingListItemsTableUpdateCompanionBuilder,
          (
            WaitingListItemRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $WaitingListItemsTable,
              WaitingListItemRow
            >,
          ),
          WaitingListItemRow,
          PrefetchHooks Function()
        > {
  $$WaitingListItemsTableTableManager(
    _$WorkbenchDatabase db,
    $WaitingListItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaitingListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaitingListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaitingListItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> pricePaise = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> remindAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaitingListItemsCompanion(
                id: id,
                title: title,
                pricePaise: pricePaise,
                reason: reason,
                status: status,
                createdAt: createdAt,
                remindAt: remindAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int pricePaise,
                Value<String> reason = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                required DateTime remindAt,
                Value<int> rowid = const Value.absent(),
              }) => WaitingListItemsCompanion.insert(
                id: id,
                title: title,
                pricePaise: pricePaise,
                reason: reason,
                status: status,
                createdAt: createdAt,
                remindAt: remindAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaitingListItemsTable, WaitingListItemRow>(
                    table,
                  ),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $WaitingListItemsTable,
                    WaitingListItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaitingListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $WaitingListItemsTable,
      WaitingListItemRow,
      $$WaitingListItemsTableFilterComposer,
      $$WaitingListItemsTableOrderingComposer,
      $$WaitingListItemsTableAnnotationComposer,
      $$WaitingListItemsTableCreateCompanionBuilder,
      $$WaitingListItemsTableUpdateCompanionBuilder,
      (
        WaitingListItemRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $WaitingListItemsTable,
          WaitingListItemRow
        >,
      ),
      WaitingListItemRow,
      PrefetchHooks Function()
    >;
typedef $$SavingsGoalsTableCreateCompanionBuilder =
    SavingsGoalsCompanion Function({
      required String id,
      required String title,
      required int targetPaise,
      Value<int> savedPaise,
      Value<DateTime?> targetDate,
      Value<int> rowid,
    });
typedef $$SavingsGoalsTableUpdateCompanionBuilder =
    SavingsGoalsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> targetPaise,
      Value<int> savedPaise,
      Value<DateTime?> targetDate,
      Value<int> rowid,
    });

class $$SavingsGoalsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetPaise => $composableBuilder(
    column: $table.targetPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedPaise => $composableBuilder(
    column: $table.savedPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavingsGoalsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetPaise => $composableBuilder(
    column: $table.targetPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedPaise => $composableBuilder(
    column: $table.savedPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavingsGoalsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get targetPaise => $composableBuilder(
    column: $table.targetPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedPaise => $composableBuilder(
    column: $table.savedPaise,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );
}

class $$SavingsGoalsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $SavingsGoalsTable,
          SavingsGoalRow,
          $$SavingsGoalsTableFilterComposer,
          $$SavingsGoalsTableOrderingComposer,
          $$SavingsGoalsTableAnnotationComposer,
          $$SavingsGoalsTableCreateCompanionBuilder,
          $$SavingsGoalsTableUpdateCompanionBuilder,
          (
            SavingsGoalRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $SavingsGoalsTable,
              SavingsGoalRow
            >,
          ),
          SavingsGoalRow,
          PrefetchHooks Function()
        > {
  $$SavingsGoalsTableTableManager(
    _$WorkbenchDatabase db,
    $SavingsGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> targetPaise = const Value.absent(),
                Value<int> savedPaise = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavingsGoalsCompanion(
                id: id,
                title: title,
                targetPaise: targetPaise,
                savedPaise: savedPaise,
                targetDate: targetDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int targetPaise,
                Value<int> savedPaise = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavingsGoalsCompanion.insert(
                id: id,
                title: title,
                targetPaise: targetPaise,
                savedPaise: savedPaise,
                targetDate: targetDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingsGoalsTable, SavingsGoalRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $SavingsGoalsTable,
                    SavingsGoalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavingsGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $SavingsGoalsTable,
      SavingsGoalRow,
      $$SavingsGoalsTableFilterComposer,
      $$SavingsGoalsTableOrderingComposer,
      $$SavingsGoalsTableAnnotationComposer,
      $$SavingsGoalsTableCreateCompanionBuilder,
      $$SavingsGoalsTableUpdateCompanionBuilder,
      (
        SavingsGoalRow,
        BaseReferences<_$WorkbenchDatabase, $SavingsGoalsTable, SavingsGoalRow>,
      ),
      SavingsGoalRow,
      PrefetchHooks Function()
    >;
typedef $$WidgetPlacementsTableCreateCompanionBuilder =
    WidgetPlacementsCompanion Function({
      Value<int> widgetId,
      Value<String?> cardAccountId,
      Value<int?> monthlyLimitPaise,
      Value<int?> statementDayOverride,
      Value<int> lowBalanceThresholdPaise,
      Value<String> widgetMode,
      required String ownerToken,
      required DateTime updatedAt,
    });
typedef $$WidgetPlacementsTableUpdateCompanionBuilder =
    WidgetPlacementsCompanion Function({
      Value<int> widgetId,
      Value<String?> cardAccountId,
      Value<int?> monthlyLimitPaise,
      Value<int?> statementDayOverride,
      Value<int> lowBalanceThresholdPaise,
      Value<String> widgetMode,
      Value<String> ownerToken,
      Value<DateTime> updatedAt,
    });

class $$WidgetPlacementsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $WidgetPlacementsTable> {
  $$WidgetPlacementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get widgetId => $composableBuilder(
    column: $table.widgetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyLimitPaise => $composableBuilder(
    column: $table.monthlyLimitPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statementDayOverride => $composableBuilder(
    column: $table.statementDayOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowBalanceThresholdPaise => $composableBuilder(
    column: $table.lowBalanceThresholdPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get widgetMode => $composableBuilder(
    column: $table.widgetMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerToken => $composableBuilder(
    column: $table.ownerToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WidgetPlacementsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $WidgetPlacementsTable> {
  $$WidgetPlacementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get widgetId => $composableBuilder(
    column: $table.widgetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyLimitPaise => $composableBuilder(
    column: $table.monthlyLimitPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statementDayOverride => $composableBuilder(
    column: $table.statementDayOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowBalanceThresholdPaise => $composableBuilder(
    column: $table.lowBalanceThresholdPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get widgetMode => $composableBuilder(
    column: $table.widgetMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerToken => $composableBuilder(
    column: $table.ownerToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WidgetPlacementsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $WidgetPlacementsTable> {
  $$WidgetPlacementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get widgetId =>
      $composableBuilder(column: $table.widgetId, builder: (column) => column);

  GeneratedColumn<String> get cardAccountId => $composableBuilder(
    column: $table.cardAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyLimitPaise => $composableBuilder(
    column: $table.monthlyLimitPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statementDayOverride => $composableBuilder(
    column: $table.statementDayOverride,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lowBalanceThresholdPaise => $composableBuilder(
    column: $table.lowBalanceThresholdPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get widgetMode => $composableBuilder(
    column: $table.widgetMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerToken => $composableBuilder(
    column: $table.ownerToken,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WidgetPlacementsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $WidgetPlacementsTable,
          WidgetPlacementRow,
          $$WidgetPlacementsTableFilterComposer,
          $$WidgetPlacementsTableOrderingComposer,
          $$WidgetPlacementsTableAnnotationComposer,
          $$WidgetPlacementsTableCreateCompanionBuilder,
          $$WidgetPlacementsTableUpdateCompanionBuilder,
          (
            WidgetPlacementRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $WidgetPlacementsTable,
              WidgetPlacementRow
            >,
          ),
          WidgetPlacementRow,
          PrefetchHooks Function()
        > {
  $$WidgetPlacementsTableTableManager(
    _$WorkbenchDatabase db,
    $WidgetPlacementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WidgetPlacementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WidgetPlacementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WidgetPlacementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> widgetId = const Value.absent(),
                Value<String?> cardAccountId = const Value.absent(),
                Value<int?> monthlyLimitPaise = const Value.absent(),
                Value<int?> statementDayOverride = const Value.absent(),
                Value<int> lowBalanceThresholdPaise = const Value.absent(),
                Value<String> widgetMode = const Value.absent(),
                Value<String> ownerToken = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => WidgetPlacementsCompanion(
                widgetId: widgetId,
                cardAccountId: cardAccountId,
                monthlyLimitPaise: monthlyLimitPaise,
                statementDayOverride: statementDayOverride,
                lowBalanceThresholdPaise: lowBalanceThresholdPaise,
                widgetMode: widgetMode,
                ownerToken: ownerToken,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> widgetId = const Value.absent(),
                Value<String?> cardAccountId = const Value.absent(),
                Value<int?> monthlyLimitPaise = const Value.absent(),
                Value<int?> statementDayOverride = const Value.absent(),
                Value<int> lowBalanceThresholdPaise = const Value.absent(),
                Value<String> widgetMode = const Value.absent(),
                required String ownerToken,
                required DateTime updatedAt,
              }) => WidgetPlacementsCompanion.insert(
                widgetId: widgetId,
                cardAccountId: cardAccountId,
                monthlyLimitPaise: monthlyLimitPaise,
                statementDayOverride: statementDayOverride,
                lowBalanceThresholdPaise: lowBalanceThresholdPaise,
                widgetMode: widgetMode,
                ownerToken: ownerToken,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WidgetPlacementsTable, WidgetPlacementRow>(
                    table,
                  ),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $WidgetPlacementsTable,
                    WidgetPlacementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WidgetPlacementsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $WidgetPlacementsTable,
      WidgetPlacementRow,
      $$WidgetPlacementsTableFilterComposer,
      $$WidgetPlacementsTableOrderingComposer,
      $$WidgetPlacementsTableAnnotationComposer,
      $$WidgetPlacementsTableCreateCompanionBuilder,
      $$WidgetPlacementsTableUpdateCompanionBuilder,
      (
        WidgetPlacementRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $WidgetPlacementsTable,
          WidgetPlacementRow
        >,
      ),
      WidgetPlacementRow,
      PrefetchHooks Function()
    >;
typedef $$SavedSummariesTableCreateCompanionBuilder =
    SavedSummariesCompanion Function({
      required String id,
      required int revision,
      required String payloadJson,
      required DateTime generatedAt,
      Value<int> rowid,
    });
typedef $$SavedSummariesTableUpdateCompanionBuilder =
    SavedSummariesCompanion Function({
      Value<String> id,
      Value<int> revision,
      Value<String> payloadJson,
      Value<DateTime> generatedAt,
      Value<int> rowid,
    });

class $$SavedSummariesTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $SavedSummariesTable> {
  $$SavedSummariesTableFilterComposer({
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

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedSummariesTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $SavedSummariesTable> {
  $$SavedSummariesTableOrderingComposer({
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

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedSummariesTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $SavedSummariesTable> {
  $$SavedSummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => column,
  );
}

class $$SavedSummariesTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $SavedSummariesTable,
          SavedSummaryRow,
          $$SavedSummariesTableFilterComposer,
          $$SavedSummariesTableOrderingComposer,
          $$SavedSummariesTableAnnotationComposer,
          $$SavedSummariesTableCreateCompanionBuilder,
          $$SavedSummariesTableUpdateCompanionBuilder,
          (
            SavedSummaryRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $SavedSummariesTable,
              SavedSummaryRow
            >,
          ),
          SavedSummaryRow,
          PrefetchHooks Function()
        > {
  $$SavedSummariesTableTableManager(
    _$WorkbenchDatabase db,
    $SavedSummariesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedSummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedSummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedSummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> generatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedSummariesCompanion(
                id: id,
                revision: revision,
                payloadJson: payloadJson,
                generatedAt: generatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int revision,
                required String payloadJson,
                required DateTime generatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedSummariesCompanion.insert(
                id: id,
                revision: revision,
                payloadJson: payloadJson,
                generatedAt: generatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedSummariesTable, SavedSummaryRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $SavedSummariesTable,
                    SavedSummaryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedSummariesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $SavedSummariesTable,
      SavedSummaryRow,
      $$SavedSummariesTableFilterComposer,
      $$SavedSummariesTableOrderingComposer,
      $$SavedSummariesTableAnnotationComposer,
      $$SavedSummariesTableCreateCompanionBuilder,
      $$SavedSummariesTableUpdateCompanionBuilder,
      (
        SavedSummaryRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $SavedSummariesTable,
          SavedSummaryRow
        >,
      ),
      SavedSummaryRow,
      PrefetchHooks Function()
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $AppPreferencesTable,
          AppPreferenceRow,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreferenceRow,
            BaseReferences<
              _$WorkbenchDatabase,
              $AppPreferencesTable,
              AppPreferenceRow
            >,
          ),
          AppPreferenceRow,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$WorkbenchDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppPreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPreferencesTable, AppPreferenceRow>(table),
                  BaseReferences<
                    _$WorkbenchDatabase,
                    $AppPreferencesTable,
                    AppPreferenceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $AppPreferencesTable,
      AppPreferenceRow,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreferenceRow,
        BaseReferences<
          _$WorkbenchDatabase,
          $AppPreferencesTable,
          AppPreferenceRow
        >,
      ),
      AppPreferenceRow,
      PrefetchHooks Function()
    >;
typedef $$VendorsTableCreateCompanionBuilder = VendorsCompanion Function({
  required String aliasKey,
  required String name,
  required String category,
  required String origin,
  Value<String> flow,
  Value<bool> isMonthlyCommitment,
  Value<int?> defaultDueDay,
  Value<int> rowid,
});
typedef $$VendorsTableUpdateCompanionBuilder = VendorsCompanion Function({
  Value<String> aliasKey,
  Value<String> name,
  Value<String> category,
  Value<String> origin,
  Value<String> flow,
  Value<bool> isMonthlyCommitment,
  Value<int?> defaultDueDay,
  Value<int> rowid,
});

class $$VendorsTableFilterComposer
    extends Composer<_$WorkbenchDatabase, $VendorsTable> {
  $$VendorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get aliasKey => $composableBuilder(
    column: $table.aliasKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMonthlyCommitment => $composableBuilder(
    column: $table.isMonthlyCommitment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultDueDay => $composableBuilder(
    column: $table.defaultDueDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VendorsTableOrderingComposer
    extends Composer<_$WorkbenchDatabase, $VendorsTable> {
  $$VendorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get aliasKey => $composableBuilder(
    column: $table.aliasKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMonthlyCommitment => $composableBuilder(
    column: $table.isMonthlyCommitment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultDueDay => $composableBuilder(
    column: $table.defaultDueDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VendorsTableAnnotationComposer
    extends Composer<_$WorkbenchDatabase, $VendorsTable> {
  $$VendorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get aliasKey =>
      $composableBuilder(column: $table.aliasKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<bool> get isMonthlyCommitment => $composableBuilder(
    column: $table.isMonthlyCommitment,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultDueDay => $composableBuilder(
    column: $table.defaultDueDay,
    builder: (column) => column,
  );
}

class $$VendorsTableTableManager
    extends
        RootTableManager<
          _$WorkbenchDatabase,
          $VendorsTable,
          VendorRow,
          $$VendorsTableFilterComposer,
          $$VendorsTableOrderingComposer,
          $$VendorsTableAnnotationComposer,
          $$VendorsTableCreateCompanionBuilder,
          $$VendorsTableUpdateCompanionBuilder,
          (
            VendorRow,
            BaseReferences<_$WorkbenchDatabase, $VendorsTable, VendorRow>,
          ),
          VendorRow,
          PrefetchHooks Function()
        > {
  $$VendorsTableTableManager(_$WorkbenchDatabase db, $VendorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VendorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VendorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VendorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> aliasKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> flow = const Value.absent(),
                Value<bool> isMonthlyCommitment = const Value.absent(),
                Value<int?> defaultDueDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VendorsCompanion(
                aliasKey: aliasKey,
                name: name,
                category: category,
                origin: origin,
                flow: flow,
                isMonthlyCommitment: isMonthlyCommitment,
                defaultDueDay: defaultDueDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String aliasKey,
                required String name,
                required String category,
                required String origin,
                Value<String> flow = const Value.absent(),
                Value<bool> isMonthlyCommitment = const Value.absent(),
                Value<int?> defaultDueDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VendorsCompanion.insert(
                aliasKey: aliasKey,
                name: name,
                category: category,
                origin: origin,
                flow: flow,
                isMonthlyCommitment: isMonthlyCommitment,
                defaultDueDay: defaultDueDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VendorsTable, VendorRow>(table),
                  BaseReferences<_$WorkbenchDatabase, $VendorsTable, VendorRow>(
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

typedef $$VendorsTableProcessedTableManager =
    ProcessedTableManager<
      _$WorkbenchDatabase,
      $VendorsTable,
      VendorRow,
      $$VendorsTableFilterComposer,
      $$VendorsTableOrderingComposer,
      $$VendorsTableAnnotationComposer,
      $$VendorsTableCreateCompanionBuilder,
      $$VendorsTableUpdateCompanionBuilder,
      (
        VendorRow,
        BaseReferences<_$WorkbenchDatabase, $VendorsTable, VendorRow>,
      ),
      VendorRow,
      PrefetchHooks Function()
    >;

class $WorkbenchDatabaseManager {
  final _$WorkbenchDatabase _db;
  $WorkbenchDatabaseManager(this._db);
  $$SourceArchivesTableTableManager get sourceArchives =>
      $$SourceArchivesTableTableManager(_db, _db.sourceArchives);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$BalanceObservationsTableTableManager get balanceObservations =>
      $$BalanceObservationsTableTableManager(_db, _db.balanceObservations);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$DailyJournalEntriesTableTableManager get dailyJournalEntries =>
      $$DailyJournalEntriesTableTableManager(_db, _db.dailyJournalEntries);
  $$PayeeRulesTableTableManager get payeeRules =>
      $$PayeeRulesTableTableManager(_db, _db.payeeRules);
  $$CardStatementsTableTableManager get cardStatements =>
      $$CardStatementsTableTableManager(_db, _db.cardStatements);
  $$CommitmentsTableTableManager get commitments =>
      $$CommitmentsTableTableManager(_db, _db.commitments);
  $$TripsTableTableManager get trips =>
      $$TripsTableTableManager(_db, _db.trips);
  $$TripExpensesTableTableManager get tripExpenses =>
      $$TripExpensesTableTableManager(_db, _db.tripExpenses);
  $$WaitingListItemsTableTableManager get waitingListItems =>
      $$WaitingListItemsTableTableManager(_db, _db.waitingListItems);
  $$SavingsGoalsTableTableManager get savingsGoals =>
      $$SavingsGoalsTableTableManager(_db, _db.savingsGoals);
  $$WidgetPlacementsTableTableManager get widgetPlacements =>
      $$WidgetPlacementsTableTableManager(_db, _db.widgetPlacements);
  $$SavedSummariesTableTableManager get savedSummaries =>
      $$SavedSummariesTableTableManager(_db, _db.savedSummaries);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
  $$VendorsTableTableManager get vendors =>
      $$VendorsTableTableManager(_db, _db.vendors);
}
