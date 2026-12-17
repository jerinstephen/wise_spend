import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/time_utils.dart';
import '../../domain/engines/spending_ledger.dart';
import '../../domain/models/financial_models.dart';
import '../../domain/parsers/sms_transaction_parser.dart';

part 'workbench_database.g.dart';

@DataClassName('SourceArchiveRow')
class SourceArchives extends Table {
  TextColumn get id => text()();
  TextColumn get sourceType => text()();
  TextColumn get sender => text()();
  TextColumn get body => text()();
  DateTimeColumn get receivedAt => dateTime()();
  TextColumn get fingerprint => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AccountRow')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get institution => text()();
  TextColumn get last4 => text()();
  TextColumn get kind => text()();
  IntColumn get manualBalancePaise => integer().nullable()();
  DateTimeColumn get manualBalanceUpdatedAt => dateTime().nullable()();
  IntColumn get creditLimitPaise => integer().nullable()();
  IntColumn get statementCloseDay => integer().withDefault(const Constant(19))();
  IntColumn get dueDay => integer().nullable()();
  IntColumn get aprBps => integer().nullable()();
  BoolColumn get isIncluded => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BalanceObservationRow')
class BalanceObservations extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text()();
  DateTimeColumn get observedAt => dateTime()();
  IntColumn get balancePaise => integer()();
  IntColumn get availableCreditPaise => integer().nullable()();
  IntColumn get reportedOutstandingPaise => integer().nullable()();
  TextColumn get sourceId => text().nullable()();
  BoolColumn get isValid => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_txn_effective_at', columns: {#effectiveAt})
@TableIndex(
  name: 'idx_txn_top_spends',
  columns: {#flow, #isDuplicate, #transferHoldActive, #effectiveAt, #effectivePersonalPaise},
)
@TableIndex(name: 'idx_txn_account', columns: {#accountId, #effectiveAt})
@TableIndex(name: 'idx_txn_fingerprint', columns: {#fingerprint})
@DataClassName('TransactionRow')
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get fingerprint => text()();
  TextColumn get accountId => text()();
  TextColumn get linkedAccountId => text().nullable()();
  TextColumn get flow => text()();
  IntColumn get amountPaise => integer()();
  BoolColumn get isDebit => boolean()();
  IntColumn get personalSharePaise => integer().nullable()();
  IntColumn get refundAdjustmentPaise => integer().withDefault(const Constant(0))();
  IntColumn get effectivePersonalPaise => integer().withDefault(const Constant(0))();
  BoolColumn get transferHoldActive => boolean().withDefault(const Constant(false))();
  BoolColumn get isDuplicate => boolean().withDefault(const Constant(false))();
  TextColumn get duplicateOfId => text().nullable()();
  BoolColumn get isCardFundedUpi => boolean().withDefault(const Constant(false))();
  TextColumn get paymentMethod => text()();
  TextColumn get category => text()();
  TextColumn get payee => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get effectiveAt => dateTime()();
  TextColumn get sourceRecordId => text().nullable()();
  BoolColumn get hasExplicitUserChoice => boolean().withDefault(const Constant(false))();
  TextColumn get locationLabel => text().nullable()();
  TextColumn get referenceNumber => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DailyJournalRow')
class DailyJournalEntries extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text()();
  TextColumn get fieldName => text()();
  TextColumn get previousValue => text().nullable()();
  TextColumn get newValue => text().nullable()();
  DateTimeColumn get editedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PayeeRuleRow')
class PayeeRules extends Table {
  TextColumn get id => text()();
  TextColumn get payeePattern => text()();
  TextColumn get category => text()();
  TextColumn get flow => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CardStatementRow')
class CardStatements extends Table {
  TextColumn get id => text()();
  TextColumn get cardAccountId => text()();
  DateTimeColumn get cycleStart => dateTime()();
  DateTimeColumn get cycleClose => dateTime()();
  DateTimeColumn get dueDate => dateTime()();
  IntColumn get statementBalancePaise => integer()();
  IntColumn get minimumDuePaise => integer()();
  IntColumn get aprBps => integer().nullable()();
  BoolColumn get isEmiOffer => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CommitmentRow')
class Commitments extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get amountPaise => integer()();
  DateTimeColumn get dueAt => dateTime()();
  TextColumn get category => text()();
  TextColumn get accountId => text().nullable()();
  TextColumn get cardAccountId => text().nullable()();
  BoolColumn get isIncluded => boolean().withDefault(const Constant(true))();
  TextColumn get matchedTransactionId => text().nullable()();
  BoolColumn get isReminderOnly => boolean().withDefault(const Constant(false))();
  BoolColumn get isEstimate => boolean().withDefault(const Constant(false))();
  BoolColumn get isUncertainMatch => boolean().withDefault(const Constant(false))();
  TextColumn get frequency => text().withDefault(const Constant('ONCE'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TripRow')
class Trips extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get participantsJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isSettled => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TripExpenseRow')
class TripExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get tripId => text()();
  TextColumn get title => text()();
  IntColumn get totalPaise => integer()();
  IntColumn get personalSharePaise => integer()();
  TextColumn get paidBy => text()();
  TextColumn get sharesJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isSettlement => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WaitingListItemRow')
class WaitingListItems extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get pricePaise => integer()();
  TextColumn get reason => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('WAITING'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get remindAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SavingsGoalRow')
class SavingsGoals extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get targetPaise => integer()();
  IntColumn get savedPaise => integer().withDefault(const Constant(0))();
  DateTimeColumn get targetDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WidgetPlacementRow')
class WidgetPlacements extends Table {
  IntColumn get widgetId => integer()();
  TextColumn get cardAccountId => text().nullable()();
  IntColumn get monthlyLimitPaise => integer().nullable()();
  IntColumn get statementDayOverride => integer().nullable()();
  IntColumn get lowBalanceThresholdPaise => integer().withDefault(const Constant(600000))();
  TextColumn get widgetMode => text().withDefault(const Constant('summary'))();
  TextColumn get ownerToken => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {widgetId};
}

@DataClassName('SavedSummaryRow')
class SavedSummaries extends Table {
  TextColumn get id => text()();
  IntColumn get revision => integer()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get generatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppPreferenceRow')
class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('VendorRow')
class Vendors extends Table {
  TextColumn get aliasKey => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get origin => text()();
  TextColumn get flow => text().withDefault(const Constant('SPEND'))();
  BoolColumn get isMonthlyCommitment =>
      boolean().withDefault(const Constant(false))();
  IntColumn get defaultDueDay => integer().nullable()();

  @override
  Set<Column> get primaryKey => {aliasKey};
}

@DriftDatabase(
  tables: [
    SourceArchives,
    Accounts,
    BalanceObservations,
    Transactions,
    DailyJournalEntries,
    PayeeRules,
    CardStatements,
    Commitments,
    Trips,
    TripExpenses,
    WaitingListItems,
    SavingsGoals,
    WidgetPlacements,
    SavedSummaries,
    AppPreferences,
    Vendors,
  ],
)
class WorkbenchDatabase extends _$WorkbenchDatabase {
  WorkbenchDatabase([QueryExecutor? executor])
      : super(executor ?? _openAppPrivateDatabase());

  @override
  int get schemaVersion => 19;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Non-destructive incremental schema upgrade preserving records & journal edits.
          if (from < 12) {
            await _ensureColumn(
              m,
              transactions,
              transactions.effectivePersonalPaise,
            );
            await _ensureColumn(
              m,
              transactions,
              transactions.locationLabel,
            );
            await customStatement(
              'UPDATE transactions SET effective_personal_paise = MAX(0, COALESCE(personal_share_paise, amount_paise) - refund_adjustment_paise) WHERE effective_personal_paise = 0 AND amount_paise > 0',
            );
          }
          if (from < 13) {
            await _ensureColumn(
              m,
              transactions,
              transactions.referenceNumber,
            );
            await _ensureColumn(
              m,
              balanceObservations,
              balanceObservations.reportedOutstandingPaise,
            );
            final stmtExists = await customSelect(
              "SELECT name FROM sqlite_master WHERE type='table' AND name='card_statements'",
            ).getSingleOrNull();
            if (stmtExists != null) {
              await _ensureColumn(
                m,
                cardStatements,
                cardStatements.isEmiOffer,
              );
            }
          }
          if (from < 14) {
            await _ensureColumn(
              m,
              accounts,
              accounts.manualBalanceUpdatedAt,
            );
            await _ensureColumn(
              m,
              widgetPlacements,
              widgetPlacements.widgetMode,
            );
          }
          for (final table in allTables) {
            await customStatement(
              'SELECT 1', // ensure DB open
            );
            final exists = await customSelect(
              "SELECT name FROM sqlite_master WHERE type='table' AND name='${table.actualTableName}'",
            ).getSingleOrNull();
            if (exists == null) {
              await m.createTable(table);
            }
          }
          if (from < 15) {
            // Only correct future postings backed by an archived SMS.
            for (final (table, timestamp, source) in const [
              ('transactions', 'effective_at', 'source_record_id'),
              ('balance_observations', 'observed_at', 'source_id'),
            ]) {
              await customStatement('''
                UPDATE $table SET $timestamp = sms.received_at
                FROM source_archives AS sms
                WHERE sms.id = $table.$source AND sms.source_type = 'sms'
                  AND $table.$timestamp > sms.received_at
              ''');
            }
          }
          if (from < 17 && to >= 17) {
            await _repairHdfcCards();
          }
          if (from < 16 && to >= 16) {
            await _replayHdfcReports();
          }
          if (from < 18) {
            await _ensureColumn(m, commitments, commitments.frequency);
          }
          if (from < 19) {
            await _ensureColumn(m, vendors, vendors.flow);
            await _ensureColumn(m, vendors, vendors.isMonthlyCommitment);
            await _ensureColumn(m, vendors, vendors.defaultDueDay);
          }
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_txn_effective_at ON transactions (effective_at)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_txn_top_spends ON transactions (flow, is_duplicate, transfer_hold_active, effective_at, effective_personal_paise)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_txn_account ON transactions (account_id, effective_at)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_txn_fingerprint ON transactions (fingerprint)',
          );
        },
      );

  Future<void> _repairHdfcCards() async {
    final cards = [
      for (final a in await select(accounts).get())
        if (a.kind == AccountKind.creditCard.storageKey &&
            a.institution.toUpperCase().contains('HDFC') && a.last4 != '0000')
          AccountRecord(id: a.id, name: a.name, institution: a.institution,
              last4: a.last4, kind: AccountKind.creditCard,
              statementCloseDay: a.statementCloseDay),
    ];
    if (cards.isEmpty) return;
    final messages = await (select(sourceArchives)..where((s) =>
        s.sourceType.equals('sms') & s.isDeleted.equals(false) &
        s.body.like('%HDFC%card%'))).get();
    final existing = {for (final row in await select(transactions).get())
      if (row.sourceRecordId != null) row.sourceRecordId!: row};
    await batch((batch) {
      for (final sms in messages) {
        final row = existing[sms.id];
        if (row == null || !sms.id.startsWith('arch_')) continue;
        final body = sms.body.toLowerCase();
        final parsed = SmsTransactionParser.parseSms(
          id: sms.id.substring(5), sender: sms.sender, body: sms.body,
          receivedAt: sms.receivedAt.toUtc(), knownAccounts: cards,
        );
        final bill = parsed.discoveredStatement;
        final offer = bill != null && bill.isEmiOffer &&
            body.contains('can be paid in parts') &&
            cards.any((c) => c.id == bill.cardAccountId);
        if (offer) {
          batch.insert(cardStatements, CardStatementsCompanion(
            id: Value(bill.id), cardAccountId: Value(bill.cardAccountId),
            cycleStart: Value(bill.cycleStart), cycleClose: Value(bill.cycleClose),
            dueDate: Value(bill.dueDate), statementBalancePaise: Value(bill.statementBalancePaise),
            minimumDuePaise: Value(bill.minimumDuePaise), isEmiOffer: const Value(true),
          ), mode: InsertMode.insertOrIgnore);
        }
        if (offer || (body.contains('request for cashback') &&
            body.contains('under process'))) {
          if (!row.hasExplicitUserChoice) {
            batch.update(transactions, TransactionsCompanion(
              flow: Value(FlowType.excluded.storageKey),
              category: const Value('SMS notice'),
              effectivePersonalPaise: const Value(0),
            ), where: (t) => t.id.equals(row.id));
          }
          continue;
        }
        final txn = parsed.transaction;
        if (txn == null || !cards.any((c) => c.id == txn.accountId) ||
            (txn.flow != FlowType.repayment && !body.contains('spent')) ||
            (row.hasExplicitUserChoice && row.flow != txn.flow.storageKey)) {
          continue;
        }
        // Fix SMS attribution without replacing labels, shares, notes or links.
        batch.update(transactions, TransactionsCompanion(
          accountId: Value(txn.accountId),
          effectiveAt: Value(txn.effectiveAt),
          paymentMethod: Value(txn.paymentMethod.storageKey),
          flow: Value(txn.flow.storageKey),
          category: txn.flow == FlowType.repayment && !row.hasExplicitUserChoice
              ? Value(txn.category) : const Value.absent(),
        ), where: (t) => t.id.equals(row.id));
      }
    });
  }

  // Restore only SMS observations. Never replay ledger edits or add payments.
  Future<void> _replayHdfcReports() async {
    final reports = await (select(sourceArchives)
          ..where((s) => s.sourceType.equals('sms') & s.isDeleted.equals(false) &
              s.body.like('%available%bal%HDFC%as%on%'))
          ..orderBy([(s) => OrderingTerm.asc(s.receivedAt)]))
        .get();
    if (reports.isEmpty) return;
    final banks = [
      for (final a in await select(accounts).get())
        if (a.kind == AccountKind.bank.storageKey &&
            a.institution.toUpperCase().contains('HDFC'))
          AccountRecord(id: a.id, name: a.name, institution: a.institution,
              last4: a.last4, kind: AccountKind.bank),
    ];
    await batch((batch) {
      for (final sms in reports) {
        if (!sms.id.startsWith('arch_')) continue;
        final obs = SmsTransactionParser.parseSms(
          id: sms.id.substring(5),
          sender: sms.sender,
          body: sms.body,
          receivedAt: sms.receivedAt.toUtc(),
          knownAccounts: banks,
        ).balanceObservation;
        if (obs == null || !banks.any((a) => a.id == obs.accountId)) continue;
        batch.insert(balanceObservations, BalanceObservationsCompanion(
          id: Value(obs.id),
          sourceId: Value(sms.id),
          accountId: Value(obs.accountId),
          observedAt: Value(obs.observedAt),
          balancePaise: Value(obs.balancePaise),
        ), mode: InsertMode.insertOrIgnore);
      }
    });
  }

  Future<void> _ensureColumn(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final tableName = table.actualTableName;
    final tableExists = await customSelect(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName'",
    ).getSingleOrNull();
    if (tableExists == null) return;
    final existing = await customSelect('PRAGMA table_info($tableName)').get();
    final names = existing.map((row) => row.read<String>('name')).toSet();
    if (!names.contains(column.name)) {
      await m.addColumn(table, column);
    }
  }

  /// Indexed Drift query for Insights Top 10 Spends (matches SpendingLedger.top10Spends).
  Future<List<TopSpendRow>> queryTop10Spends({
    required int year,
    required int month,
    required tz.Location location,
  }) async {
    final start = WorkbenchTime.startOfMonth(location, year, month).toUtc();
    final end = WorkbenchTime.nextMonthStart(location, year, month).toUtc();

    final query = select(transactions)
      ..where(
        (t) =>
            t.flow.equals(FlowType.spend.storageKey) &
            t.isDuplicate.equals(false) &
            t.transferHoldActive.equals(false) &
            t.effectivePersonalPaise.isBiggerThanValue(0) &
            t.effectiveAt.isBiggerOrEqualValue(start) &
            t.effectiveAt.isSmallerThanValue(end),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.effectivePersonalPaise),
        (t) => OrderingTerm.desc(t.effectiveAt),
        (t) => OrderingTerm.asc(t.fingerprint),
      ])
      ..limit(10);

    final rows = await query.get();
    return rows.map((row) {
      final txn = transactionFromRow(row);
      final local = WorkbenchTime.toLocal(txn.effectiveAt, location);
      return TopSpendRow(
        transaction: txn,
        dayOfMonth: local.day,
        payee: txn.payee,
        personalAmountPaise: txn.effectivePersonalAmountPaise,
      );
    }).toList(growable: false);
  }

  /// Focused SQL-filtered activity query (Rule 11 compliant: SQL WHERE + ORDER BY + LIMIT/OFFSET).
  Future<List<FinancialTransaction>> queryActivity({
    DateTime? startInclusive,
    DateTime? endExclusive,
    String? searchQuery,
    FlowType? flow,
    String? category,
    String? accountId,
    int limit = 50,
    int offset = 0,
  }) async {
    final query = select(transactions)
      ..where((t) {
        Expression<bool> predicate = (t.flow.equals(FlowType.excluded.storageKey) &
            t.category.equals('SMS notice')).not();
        if (startInclusive != null) {
          predicate = predicate &
              t.effectiveAt.isBiggerOrEqualValue(startInclusive.toUtc());
        }
        if (endExclusive != null) {
          predicate =
              predicate & t.effectiveAt.isSmallerThanValue(endExclusive.toUtc());
        }
        if (flow != null) {
          predicate = predicate & t.flow.equals(flow.storageKey);
        }
        if (category != null && category.isNotEmpty) {
          predicate = predicate & t.category.equals(category);
        }
        if (accountId != null && accountId.isNotEmpty) {
          predicate = predicate & t.accountId.equals(accountId);
        }
        if (searchQuery != null && searchQuery.trim().isNotEmpty) {
          final pattern = '%${searchQuery.trim()}%';
          predicate = predicate &
              (t.payee.like(pattern) |
                  t.note.like(pattern) |
                  t.category.like(pattern));
        }
        return predicate;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.effectiveAt),
        (t) => OrderingTerm.asc(t.fingerprint),
      ])
      ..limit(limit, offset: offset);

    final rows = await query.get();
    return rows.map(transactionFromRow).toList(growable: false);
  }

  /// Focused SQL-filtered credit-card & card-funded UPI activity query (Rule 11 compliant).
  Future<List<FinancialTransaction>> queryCreditCardActivity({
    required List<String> visibleCardIds,
    String? cardAccountId,
    DateTime? startInclusive,
    DateTime? endExclusive,
    String? searchQuery,
    FlowType? flow,
    int limit = 50,
    int offset = 0,
  }) async {
    if (visibleCardIds.isEmpty) return const [];
    final query = select(transactions)
      ..where((t) {
        Expression<bool> predicate = _creditCardPredicate(
          t,
          visibleCardIds: visibleCardIds,
          cardAccountId: cardAccountId,
          startInclusive: startInclusive,
          endExclusive: endExclusive,
          searchQuery: searchQuery,
          flow: flow,
        );
        return predicate;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.effectiveAt),
        (t) => OrderingTerm.asc(t.fingerprint),
      ])
      ..limit(limit, offset: offset);

    final rows = await query.get();
    return rows.map(transactionFromRow).toList(growable: false);
  }

  /// SQL aggregation for total personal CC spending matching active filters.
  Future<int> queryCreditCardActivitySpendPaise({
    required List<String> visibleCardIds,
    String? cardAccountId,
    DateTime? startInclusive,
    DateTime? endExclusive,
    String? searchQuery,
  }) async {
    if (visibleCardIds.isEmpty) return 0;
    final sumExp = transactions.effectivePersonalPaise.sum();
    final query = selectOnly(transactions)
      ..addColumns([sumExp])
      ..where(
        _creditCardPredicate(
              transactions,
              visibleCardIds: visibleCardIds,
              cardAccountId: cardAccountId,
              startInclusive: startInclusive,
              endExclusive: endExclusive,
              searchQuery: searchQuery,
              flow: FlowType.spend,
            ) &
            transactions.isDuplicate.equals(false) &
            transactions.transferHoldActive.equals(false),
      );
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0;
  }

  Expression<bool> _creditCardPredicate(
    $TransactionsTable t, {
    required List<String> visibleCardIds,
    String? cardAccountId,
    DateTime? startInclusive,
    DateTime? endExclusive,
    String? searchQuery,
    FlowType? flow,
  }) {
    Expression<bool> scope = cardAccountId != null && cardAccountId.isNotEmpty
        ? (t.accountId.equals(cardAccountId) |
            t.linkedAccountId.equals(cardAccountId))
        : (t.accountId.isIn(visibleCardIds) |
            t.linkedAccountId.isIn(visibleCardIds) |
            (t.isCardFundedUpi.equals(true) & t.linkedAccountId.isNull()));

    Expression<bool> predicate = scope &
        (t.flow.equals(FlowType.excluded.storageKey) &
                t.category.equals('SMS notice'))
            .not();

    if (startInclusive != null) {
      predicate =
          predicate & t.effectiveAt.isBiggerOrEqualValue(startInclusive.toUtc());
    }
    if (endExclusive != null) {
      predicate =
          predicate & t.effectiveAt.isSmallerThanValue(endExclusive.toUtc());
    }
    if (flow != null) {
      predicate = predicate & t.flow.equals(flow.storageKey);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final pattern = '%${searchQuery.trim()}%';
      predicate = predicate &
          (t.payee.like(pattern) |
              t.note.like(pattern) |
              t.category.like(pattern));
    }
    return predicate;
  }

  /// Focused SQL search on offline Vendor catalog (Rule 11 compliant).
  Future<List<VendorEntry>> searchVendors({
    String query = '',
    bool monthlyOnly = false,
    int limit = 60,
    int offset = 0,
  }) async {
    final trimmed = query.trim();
    final q = select(vendors)
      ..where((v) {
        Expression<bool> pred = const Constant(true);
        if (monthlyOnly) {
          pred = pred & v.isMonthlyCommitment.equals(true);
        }
        if (trimmed.isNotEmpty) {
          final ptn = '%$trimmed%';
          pred = pred &
              (v.name.like(ptn) |
                  v.category.like(ptn) |
                  v.aliasKey.like(ptn));
        }
        return pred;
      })
      ..orderBy([
        (v) => OrderingTerm.desc(v.isMonthlyCommitment),
        (v) => OrderingTerm.asc(v.name),
      ])
      ..limit(limit, offset: offset);

    final rows = await q.get();
    return rows
        .map(
          (r) => VendorEntry(
            aliasKey: r.aliasKey,
            name: r.name,
            category: r.category,
            origin: r.origin,
            flow: FlowType.fromStorage(r.flow),
            isMonthlyCommitment: r.isMonthlyCommitment,
            defaultDueDay: r.defaultDueDay,
          ),
        )
        .toList(growable: false);
  }

  Future<int> countVendors() async {
    final exp = vendors.aliasKey.count();
    final row = await (selectOnly(vendors)..addColumns([exp])).getSingle();
    return row.read(exp) ?? 0;
  }

  /// Counts non-explicit transactions matching a payee pattern in SQL.
  Future<int> countMatchingPayee(String payeePattern) async {
    final trimmed = payeePattern.trim();
    if (trimmed.isEmpty) return 0;
    final countExp = transactions.id.count();
    final query = selectOnly(transactions)
      ..addColumns([countExp])
      ..where(
        transactions.payee.like('%$trimmed%') &
            transactions.hasExplicitUserChoice.equals(false),
      );
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  static FinancialTransaction transactionFromRow(TransactionRow row) {
    final decodedTags = (jsonDecode(row.tagsJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList(growable: false);
    return FinancialTransaction(
      id: row.id,
      fingerprint: row.fingerprint,
      accountId: row.accountId,
      linkedAccountId: row.linkedAccountId,
      flow: FlowType.fromStorage(row.flow),
      amountPaise: row.amountPaise,
      isDebit: row.isDebit,
      personalSharePaise: row.personalSharePaise,
      refundAdjustmentPaise: row.refundAdjustmentPaise,
      transferHoldActive: row.transferHoldActive,
      isDuplicate: row.isDuplicate,
      duplicateOfId: row.duplicateOfId,
      isCardFundedUpi: row.isCardFundedUpi,
      paymentMethod: PaymentMethod.fromStorage(row.paymentMethod),
      category: row.category,
      payee: row.payee,
      note: row.note,
      tags: decodedTags,
      effectiveAt: row.effectiveAt.toUtc(),
      sourceRecordId: row.sourceRecordId,
      hasExplicitUserChoice: row.hasExplicitUserChoice,
      locationLabel: row.locationLabel,
      referenceNumber: row.referenceNumber,
    );
  }

  static TransactionsCompanion transactionToCompanion(
    FinancialTransaction txn,
  ) {
    return TransactionsCompanion(
      id: Value(txn.id),
      fingerprint: Value(txn.fingerprint),
      accountId: Value(txn.accountId),
      linkedAccountId: Value(txn.linkedAccountId),
      flow: Value(txn.flow.storageKey),
      amountPaise: Value(txn.amountPaise),
      isDebit: Value(txn.isDebit),
      personalSharePaise: Value(txn.personalSharePaise),
      refundAdjustmentPaise: Value(txn.refundAdjustmentPaise),
      effectivePersonalPaise: Value(txn.effectivePersonalAmountPaise),
      transferHoldActive: Value(txn.transferHoldActive),
      isDuplicate: Value(txn.isDuplicate),
      duplicateOfId: Value(txn.duplicateOfId),
      isCardFundedUpi: Value(txn.isCardFundedUpi),
      paymentMethod: Value(txn.paymentMethod.storageKey),
      category: Value(txn.category),
      payee: Value(txn.payee),
      note: Value(txn.note),
      tagsJson: Value(jsonEncode(txn.tags)),
      effectiveAt: Value(txn.effectiveAt.toUtc()),
      sourceRecordId: Value(txn.sourceRecordId),
      hasExplicitUserChoice: Value(txn.hasExplicitUserChoice),
      locationLabel: Value(txn.locationLabel),
      referenceNumber: Value(txn.referenceNumber),
    );
  }
}

LazyDatabase _openAppPrivateDatabase() {
  return LazyDatabase(() async {
    // Stored in app-private Application Support directory (never backed up to cloud).
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'sms_workbench.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
