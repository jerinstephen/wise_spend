import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../../core/time_utils.dart';
import '../../domain/engines/ledger_isolate_resolver.dart';
import '../../domain/models/financial_models.dart';
import '../../domain/parsers/sms_transaction_parser.dart';
import '../database/workbench_database.dart';

class WorkbenchPreferences {
  const WorkbenchPreferences({
    this.weeklyLimitPaise = 500000,
    this.weeklyCategories = const {},
    this.monthlyLimitPaise = 2500000,
    this.defaultCloseDay = 19,
    this.themeName = 'system',
    this.amountsHidden = false,
    this.pinEnabled = false,
    this.biometricEnabled = false,
    this.proEntitlementActive = false,
    this.lastSyncAt,
    this.nextPaydayAt,
    this.categoryBudgetsPaise = const {},
    this.contactsOptIn = false,
    this.expenseLocationOptIn = false,
  });

  final int weeklyLimitPaise;
  final Set<String> weeklyCategories;
  final int monthlyLimitPaise;
  final int defaultCloseDay;
  final String themeName; // light, dark, amoled, system
  final bool amountsHidden;
  final bool pinEnabled;
  final bool biometricEnabled;
  final bool proEntitlementActive;
  final DateTime? lastSyncAt;
  final DateTime? nextPaydayAt;
  final Map<String, int> categoryBudgetsPaise;
  final bool contactsOptIn;
  final bool expenseLocationOptIn;
}

/// Coordinates Drift persistence, serialized journal mutations, saved summaries,
/// and background isolate ledger resolution.
class WorkbenchStore {
  WorkbenchStore({
    required this.db,
    Clock? activeClock,
  }) : _clock = activeClock ?? clock;

  final WorkbenchDatabase db;
  final Clock _clock;

  Future<void> _serialWriteChain = Future<void>.value();
  int _revision = 0;

  int get currentRevision => _revision;

  Future<T> _serializeWrite<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _serialWriteChain = _serialWriteChain.then((_) async {
      try {
        final result = await action();
        completer.complete(result);
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<WorkbenchPreferences> loadPreferences() async {
    final rows = await db.select(db.appPreferences).get();
    final map = {for (final r in rows) r.key: r.value};
    final weeklyCatsRaw = map['weeklyCategories'];
    final weeklyCats = weeklyCatsRaw == null || weeklyCatsRaw.isEmpty
        ? <String>{}
        : (jsonDecode(weeklyCatsRaw) as List<dynamic>)
            .map((e) => e.toString())
            .toSet();
    final budgetsRaw = map['categoryBudgetsJson'];
    final categoryBudgets = <String, int>{};
    if (budgetsRaw != null && budgetsRaw.isNotEmpty) {
      final decoded = jsonDecode(budgetsRaw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final v = (entry.value as num?)?.toInt();
        if (v != null && v > 0) categoryBudgets[entry.key] = v;
      }
    }
    return WorkbenchPreferences(
      weeklyLimitPaise:
          int.tryParse(map['weeklyLimitPaise'] ?? '') ?? 500000,
      weeklyCategories: weeklyCats,
      monthlyLimitPaise:
          int.tryParse(map['monthlyLimitPaise'] ?? '') ?? 2500000,
      defaultCloseDay: int.tryParse(map['defaultCloseDay'] ?? '') ?? 19,
      themeName: map['themeName'] ?? 'system',
      amountsHidden: map['amountsHidden'] == 'true',
      pinEnabled: map['pinEnabled'] == 'true',
      biometricEnabled: map['biometricEnabled'] == 'true',
      proEntitlementActive: map['proEntitlementActive'] == 'true',
      lastSyncAt: map['lastSyncAt'] != null
          ? DateTime.tryParse(map['lastSyncAt']!)
          : null,
      nextPaydayAt: map['nextPaydayAt'] != null
          ? DateTime.tryParse(map['nextPaydayAt']!)
          : null,
      categoryBudgetsPaise: categoryBudgets,
      contactsOptIn: map['contactsOptIn'] == 'true',
      expenseLocationOptIn: map['expenseLocationOptIn'] == 'true',
    );
  }

  Future<void> setPreference(String key, String value) {
    return _serializeWrite(() async {
      await db.into(db.appPreferences).insertOnConflictUpdate(
            AppPreferencesCompanion(
              key: Value(key),
              value: Value(value),
            ),
          );
      _revision++;
    });
  }

  Future<LedgerResolutionSnapshot> resolveLedger({
    required int insightsYear,
    required int insightsMonth,
    String timeZoneName = 'Asia/Kolkata',
    bool useIsolate = true,
  }) async {
    final prefs = await loadPreferences();
    final accountRows = await db.select(db.accounts).get();
    final obsRows = await db.select(db.balanceObservations).get();
    final txnRows = await db.select(db.transactions).get();
    final stmtRows = await db.select(db.cardStatements).get();
    final commRows = await db.select(db.commitments).get();
    final ruleRows = await db.select(db.payeeRules).get();

    final accounts = accountRows
        .map(
          (r) => AccountRecord(
            id: r.id,
            name: r.name,
            institution: r.institution,
            last4: r.last4,
            kind: AccountKind.fromStorage(r.kind),
            manualBalancePaise: r.manualBalancePaise,
            creditLimitPaise: r.creditLimitPaise,
            statementCloseDay: r.statementCloseDay,
            dueDay: r.dueDay,
            aprBps: r.aprBps,
            isIncluded: r.isIncluded,
          ),
        )
        .toList(growable: false);

    final observations = obsRows
        .map(
          (r) => BalanceObservation(
            id: r.id,
            accountId: r.accountId,
            observedAt: r.observedAt.toUtc(),
            balancePaise: r.balancePaise,
            availableCreditPaise: r.availableCreditPaise,
            sourceId: r.sourceId,
            isValid: r.isValid,
          ),
        )
        .toList(growable: false);

    final txns =
        txnRows.map(WorkbenchDatabase.transactionFromRow).toList(growable: false);

    final statements = stmtRows
        .map(
          (r) => CardStatement(
            id: r.id,
            cardAccountId: r.cardAccountId,
            cycleStart: r.cycleStart.toUtc(),
            cycleClose: r.cycleClose.toUtc(),
            dueDate: r.dueDate.toUtc(),
            statementBalancePaise: r.statementBalancePaise,
            minimumDuePaise: r.minimumDuePaise,
            aprBps: r.aprBps,
          ),
        )
        .toList(growable: false);

    final commitments = commRows
        .map(
          (r) => CommitmentItem(
            id: r.id,
            title: r.title,
            amountPaise: r.amountPaise,
            dueAt: r.dueAt.toUtc(),
            category: r.category,
            accountId: r.accountId,
            cardAccountId: r.cardAccountId,
            isIncluded: r.isIncluded,
            matchedTransactionId: r.matchedTransactionId,
            isReminderOnly: r.isReminderOnly,
            isEstimate: r.isEstimate,
            isUncertainMatch: r.isUncertainMatch,
          ),
        )
        .toList(growable: false);

    final rules = ruleRows
        .map(
          (r) => PayeeRule(
            id: r.id,
            payeePattern: r.payeePattern,
            category: r.category,
            flow: FlowType.fromStorage(r.flow),
            updatedAt: r.updatedAt.toUtc(),
          ),
        )
        .toList(growable: false);

    final req = LedgerResolutionRequest(
      accounts: accounts,
      observations: observations,
      transactions: txns,
      statements: statements,
      commitments: commitments,
      payeeRules: rules,
      asOfUtc: _clock.now().toUtc(),
      timeZoneName: timeZoneName,
      weeklyLimitPaise: prefs.weeklyLimitPaise,
      weeklyCategories: prefs.weeklyCategories,
      insightsYear: insightsYear,
      insightsMonth: insightsMonth,
      revision: _revision,
    );

    final snapshot = useIsolate
        ? await LedgerIsolateResolver.resolveInBackground(req)
        : LedgerIsolateResolver.resolveSync(req);

    // Persist a lightweight summary for fast startup (<150ms).
    await _saveSummaryCache(snapshot);
    return snapshot;
  }

  Future<void> _saveSummaryCache(LedgerResolutionSnapshot snapshot) async {
    final payload = jsonEncode({
      'monthlySpendPaise': snapshot.monthlySpendPaise,
      'todayCardPaise': snapshot.todayBreakdown.cardPaise,
      'todayUpiPaise': snapshot.todayBreakdown.upiPaise,
      'combinedBankBalancePaise':
          snapshot.bankBalanceResult.combinedBalancePaise,
      'afterCommitmentsPaise':
          snapshot.commitmentEvaluation.afterCommitmentsPaise,
      'remainingObligationsPaise':
          snapshot.commitmentEvaluation.remainingObligationsPaise,
    });
    await db.into(db.savedSummaries).insertOnConflictUpdate(
          SavedSummariesCompanion(
            id: const Value('latest_home_summary'),
            revision: Value(snapshot.revision),
            payloadJson: Value(payload),
            generatedAt: Value(_clock.now().toUtc()),
          ),
        );
  }

  Future<Map<String, dynamic>?> readFastStartupSummary() async {
    final row = await (db.select(db.savedSummaries)
          ..where((s) => s.id.equals('latest_home_summary')))
        .getSingleOrNull();
    if (row == null) return null;
    return jsonDecode(row.payloadJson) as Map<String, dynamic>;
  }

  Future<void> saveTransactionEdit({
    required FinancialTransaction updated,
    FinancialTransaction? previous,
  }) {
    return _serializeWrite(() async {
      await db.transaction(() async {
        await db.into(db.transactions).insertOnConflictUpdate(
              WorkbenchDatabase.transactionToCompanion(updated),
            );
        if (previous != null) {
          final now = _clock.now().toUtc();
          await db.into(db.dailyJournalEntries).insert(
                DailyJournalEntriesCompanion(
                  id: Value('jrnl_${updated.id}_${now.microsecondsSinceEpoch}'),
                  transactionId: Value(updated.id),
                  fieldName: const Value('EDIT_SNAPSHOT'),
                  previousValue: Value(
                    jsonEncode({
                      'category': previous.category,
                      'flow': previous.flow.storageKey,
                      'note': previous.note,
                      'personalSharePaise': previous.personalSharePaise,
                      'tags': previous.tags,
                    }),
                  ),
                  newValue: Value(
                    jsonEncode({
                      'category': updated.category,
                      'flow': updated.flow.storageKey,
                      'note': updated.note,
                      'personalSharePaise': updated.personalSharePaise,
                      'tags': updated.tags,
                    }),
                  ),
                  editedAt: Value(now),
                ),
              );
        }
      });
      _revision++;
    });
  }

  Future<int> applyPayeeRule({
    required String payeePattern,
    required String category,
    required FlowType flow,
  }) {
    return _serializeWrite(() async {
      var affected = 0;
      await db.transaction(() async {
        final now = _clock.now().toUtc();
        final id = 'rule_${payeePattern.toLowerCase().hashCode}';
        await db.into(db.payeeRules).insertOnConflictUpdate(
              PayeeRulesCompanion(
                id: Value(id),
                payeePattern: Value(payeePattern),
                category: Value(category),
                flow: Value(flow.storageKey),
                updatedAt: Value(now),
              ),
            );

        // Respect explicit user choices on other payments.
        final matchingRows = await (db.select(db.transactions)
              ..where(
                (t) =>
                    t.payee.like('%$payeePattern%') &
                    t.hasExplicitUserChoice.equals(false),
              ))
            .get();

        for (final row in matchingRows) {
          final txn = WorkbenchDatabase.transactionFromRow(row).copyWith(
            category: category,
            flow: flow,
          );
          await db.into(db.transactions).insertOnConflictUpdate(
                WorkbenchDatabase.transactionToCompanion(txn),
              );
          affected++;
        }
      });
      _revision++;
      return affected;
    });
  }

  Future<int> ingestParsedResults(List<ParsedSmsResult> results) {
    return _serializeWrite(() async {
      var insertedCount = 0;
      await db.transaction(() async {
        final existingFingerprints = (await (db.selectOnly(db.transactions)
                  ..addColumns([db.transactions.fingerprint]))
                .get())
            .map((r) => r.read(db.transactions.fingerprint)!)
            .toSet();

        final deletedFingerprints = (await (db.selectOnly(db.sourceArchives)
                  ..addColumns([db.sourceArchives.fingerprint])
                  ..where(db.sourceArchives.isDeleted.equals(true)))
                .get())
            .map((r) => r.read(db.sourceArchives.fingerprint)!)
            .toSet();

        for (final item in results) {
          if (deletedFingerprints.contains(item.archive.fingerprint)) {
            continue;
          }
          await db.into(db.sourceArchives).insertOnConflictUpdate(
                SourceArchivesCompanion(
                  id: Value(item.archive.id),
                  sourceType: Value(item.archive.sourceType),
                  sender: Value(item.archive.sender),
                  body: Value(item.archive.body),
                  receivedAt: Value(item.archive.receivedAt.toUtc()),
                  fingerprint: Value(item.archive.fingerprint),
                  isDeleted: Value(item.archive.isDeleted),
                ),
              );
          if (item.balanceObservation != null) {
            final obs = item.balanceObservation!;
            await db.into(db.balanceObservations).insertOnConflictUpdate(
                  BalanceObservationsCompanion(
                    id: Value(obs.id),
                    accountId: Value(obs.accountId),
                    observedAt: Value(obs.observedAt.toUtc()),
                    balancePaise: Value(obs.balancePaise),
                    availableCreditPaise: Value(obs.availableCreditPaise),
                    sourceId: Value(obs.sourceId),
                    isValid: Value(obs.isValid),
                  ),
                );
          }
          if (item.transaction != null) {
            final txn = item.transaction!;
            if (existingFingerprints.contains(txn.fingerprint)) {
              // Avoid duplicating previously imported transactions.
              continue;
            }
            existingFingerprints.add(txn.fingerprint);
            await db.into(db.transactions).insertOnConflictUpdate(
                  WorkbenchDatabase.transactionToCompanion(txn),
                );
            insertedCount++;
          }
        }
        await db.into(db.appPreferences).insertOnConflictUpdate(
              AppPreferencesCompanion(
                key: const Value('lastSyncAt'),
                value: Value(_clock.now().toUtc().toIso8601String()),
              ),
            );
      });
      _revision++;
      return insertedCount;
    });
  }

  Future<SourceArchiveRow?> findSourceArchive(String? sourceId) {
    if (sourceId == null) return Future.value(null);
    return (db.select(db.sourceArchives)..where((a) => a.id.equals(sourceId)))
        .getSingleOrNull();
  }

  Future<void> addManualTransaction(FinancialTransaction txn) {
    return _serializeWrite(() async {
      await db.into(db.transactions).insertOnConflictUpdate(
            WorkbenchDatabase.transactionToCompanion(txn),
          );
      _revision++;
    });
  }

  Future<void> addOrUpdateAccount(AccountRecord account) {
    return _serializeWrite(() async {
      await db.into(db.accounts).insertOnConflictUpdate(
            AccountsCompanion(
              id: Value(account.id),
              name: Value(account.name),
              institution: Value(account.institution),
              last4: Value(account.last4),
              kind: Value(account.kind.storageKey),
              manualBalancePaise: Value(account.manualBalancePaise),
              creditLimitPaise: Value(account.creditLimitPaise),
              statementCloseDay: Value(account.statementCloseDay),
              dueDay: Value(account.dueDay),
              aprBps: Value(account.aprBps),
              isIncluded: Value(account.isIncluded),
            ),
          );
      _revision++;
    });
  }

  Future<void> saveCommitment(CommitmentItem item) {
    return _serializeWrite(() async {
      await db.into(db.commitments).insertOnConflictUpdate(
            CommitmentsCompanion(
              id: Value(item.id),
              title: Value(item.title),
              amountPaise: Value(item.amountPaise),
              dueAt: Value(item.dueAt.toUtc()),
              category: Value(item.category),
              accountId: Value(item.accountId),
              cardAccountId: Value(item.cardAccountId),
              isIncluded: Value(item.isIncluded),
              matchedTransactionId: Value(item.matchedTransactionId),
              isReminderOnly: Value(item.isReminderOnly),
              isEstimate: Value(item.isEstimate),
              isUncertainMatch: Value(item.isUncertainMatch),
            ),
          );
      _revision++;
    });
  }

  Future<void> deleteCommitment(String id) {
    return _serializeWrite(() async {
      await (db.delete(db.commitments)..where((c) => c.id.equals(id))).go();
      _revision++;
    });
  }

  Future<void> addBalanceObservation(BalanceObservation obs) {
    return _serializeWrite(() async {
      await db.into(db.balanceObservations).insertOnConflictUpdate(
            BalanceObservationsCompanion(
              id: Value(obs.id),
              accountId: Value(obs.accountId),
              observedAt: Value(obs.observedAt.toUtc()),
              balancePaise: Value(obs.balancePaise),
              availableCreditPaise: Value(obs.availableCreditPaise),
              sourceId: Value(obs.sourceId),
              isValid: Value(obs.isValid),
            ),
          );
      _revision++;
    });
  }

  Future<void> saveCardStatement(CardStatement stmt) {
    return _serializeWrite(() async {
      await db.into(db.cardStatements).insertOnConflictUpdate(
            CardStatementsCompanion(
              id: Value(stmt.id),
              cardAccountId: Value(stmt.cardAccountId),
              cycleStart: Value(stmt.cycleStart.toUtc()),
              cycleClose: Value(stmt.cycleClose.toUtc()),
              dueDate: Value(stmt.dueDate.toUtc()),
              statementBalancePaise: Value(stmt.statementBalancePaise),
              minimumDuePaise: Value(stmt.minimumDuePaise),
              aprBps: Value(stmt.aprBps),
            ),
          );
      _revision++;
    });
  }

  Future<void> confirmTransferPair({
    required String debitTransactionId,
    required String creditTransactionId,
  }) {
    return _serializeWrite(() async {
      await db.transaction(() async {
        final debitRow = await (db.select(db.transactions)
              ..where((t) => t.id.equals(debitTransactionId)))
            .getSingleOrNull();
        final creditRow = await (db.select(db.transactions)
              ..where((t) => t.id.equals(creditTransactionId)))
            .getSingleOrNull();
        if (debitRow != null && creditRow != null) {
          final updatedDebit = WorkbenchDatabase.transactionFromRow(debitRow)
              .copyWith(
            flow: FlowType.transfer,
            category: 'Transfers',
            linkedAccountId: creditRow.accountId,
            hasExplicitUserChoice: true,
          );
          final updatedCredit = WorkbenchDatabase.transactionFromRow(creditRow)
              .copyWith(
            flow: FlowType.transfer,
            category: 'Transfers',
            linkedAccountId: debitRow.accountId,
            hasExplicitUserChoice: true,
          );
          await db.into(db.transactions).insertOnConflictUpdate(
                WorkbenchDatabase.transactionToCompanion(updatedDebit),
              );
          await db.into(db.transactions).insertOnConflictUpdate(
                WorkbenchDatabase.transactionToCompanion(updatedCredit),
              );
        }
      });
      _revision++;
    });
  }

  Future<List<AccountRecord>> getAccounts() async {
    final rows = await db.select(db.accounts).get();
    return rows
        .map(
          (r) => AccountRecord(
            id: r.id,
            name: r.name,
            institution: r.institution,
            last4: r.last4,
            kind: AccountKind.fromStorage(r.kind),
            manualBalancePaise: r.manualBalancePaise,
            creditLimitPaise: r.creditLimitPaise,
            statementCloseDay: r.statementCloseDay,
            dueDay: r.dueDay,
            aprBps: r.aprBps,
            isIncluded: r.isIncluded,
          ),
        )
        .toList(growable: false);
  }

  /// Validates widget placement ownership before saving settings (Spec.md Section 05).
  Future<void> saveWidgetPlacement({
    required int widgetId,
    required String ownerToken,
    String? cardAccountId,
    int? monthlyLimitPaise,
    int? statementDayOverride,
    int lowBalanceThresholdPaise = 600000,
  }) {
    return _serializeWrite(() async {
      final existing = await (db.select(db.widgetPlacements)
            ..where((w) => w.widgetId.equals(widgetId)))
          .getSingleOrNull();
      if (existing != null && existing.ownerToken != ownerToken) {
        throw StateError('Widget placement ownership check failed.');
      }
      await db.into(db.widgetPlacements).insertOnConflictUpdate(
            WidgetPlacementsCompanion(
              widgetId: Value(widgetId),
              cardAccountId: Value(cardAccountId),
              monthlyLimitPaise: Value(monthlyLimitPaise),
              statementDayOverride: Value(statementDayOverride),
              lowBalanceThresholdPaise: Value(lowBalanceThresholdPaise),
              ownerToken: Value(ownerToken),
              updatedAt: Value(_clock.now().toUtc()),
            ),
          );
    });
  }

  Future<List<WidgetPlacementRow>> getWidgetPlacements() {
    return db.select(db.widgetPlacements).get();
  }

  /// Seeds realistic synthetic Indian financial data when requested by the user.
  Future<void> seedSyntheticSampleData() {
    return _serializeWrite(() async {
      final loc = WorkbenchTime.istLocation();
      final now = WorkbenchTime.now(loc, _clock);
      final today9am = DateTime(now.year, now.month, now.day, 9, 0);

      await db.transaction(() async {
        await db.into(db.accounts).insertOnConflictUpdate(
              const AccountsCompanion(
                id: Value('acct_hdfc_bank'),
                name: Value('HDFC Savings'),
                institution: Value('HDFC'),
                last4: Value('4821'),
                kind: Value('BANK'),
                isIncluded: Value(true),
              ),
            );
        await db.into(db.accounts).insertOnConflictUpdate(
              const AccountsCompanion(
                id: Value('acct_icici_card'),
                name: Value('ICICI Coral'),
                institution: Value('ICICI'),
                last4: Value('9034'),
                kind: Value('CREDIT_CARD'),
                creditLimitPaise: Value(15000000), // ₹1,50,000
                statementCloseDay: Value(19),
                dueDay: Value(7),
                aprBps: Value(4200),
                isIncluded: Value(true),
              ),
            );

        await db.into(db.balanceObservations).insertOnConflictUpdate(
              BalanceObservationsCompanion(
                id: const Value('obs_hdfc_today'),
                accountId: const Value('acct_hdfc_bank'),
                observedAt: Value(today9am.toUtc()),
                balancePaise: const Value(2000000), // ₹20,000
                sourceId: const Value('arch_sample_bal'),
                isValid: const Value(true),
              ),
            );

        await db.into(db.sourceArchives).insertOnConflictUpdate(
              SourceArchivesCompanion(
                id: const Value('arch_sample_1'),
                sourceType: const Value('sms'),
                sender: const Value('AD-HDFCBK'),
                body: const Value(
                  'Rs.1,200.00 debited from A/c XX4821 via UPI to Swiggy. Avl Bal Rs.18,800.00',
                ),
                receivedAt: Value(today9am.add(const Duration(hours: 1)).toUtc()),
                fingerprint: const Value('sample_fp_swiggy_1200'),
              ),
            );

        final sampleTxns = <FinancialTransaction>[
          FinancialTransaction(
            id: 'txn_sample_1',
            fingerprint: 'sample_fp_swiggy_1200',
            accountId: 'acct_hdfc_bank',
            flow: FlowType.spend,
            amountPaise: 120000,
            isDebit: true,
            paymentMethod: PaymentMethod.upi,
            category: 'Food & Dining',
            payee: 'Swiggy',
            note: 'Lunch Order',
            effectiveAt: today9am.add(const Duration(hours: 1)).toUtc(),
            sourceRecordId: 'arch_sample_1',
          ),
          FinancialTransaction(
            id: 'txn_sample_2',
            fingerprint: 'sample_fp_card_800',
            accountId: 'acct_icici_card',
            flow: FlowType.spend,
            amountPaise: 80000,
            isDebit: true,
            paymentMethod: PaymentMethod.creditCard,
            category: 'Groceries',
            payee: 'Blinkit',
            note: 'Weekly Essentials',
            effectiveAt: today9am.add(const Duration(hours: 2)).toUtc(),
          ),
          FinancialTransaction(
            id: 'txn_sample_3',
            fingerprint: 'sample_fp_dinner_1000',
            accountId: 'acct_hdfc_bank',
            flow: FlowType.spend,
            amountPaise: 100000,
            personalSharePaise: 40000,
            isDebit: true,
            paymentMethod: PaymentMethod.upi,
            category: 'Food & Dining',
            payee: 'Toit Brewpub',
            note: 'Shared Meal (Personal Share ₹400)',
            effectiveAt: today9am.subtract(const Duration(days: 2)).toUtc(),
          ),
          FinancialTransaction(
            id: 'txn_sample_4',
            fingerprint: 'sample_fp_fiber_1199',
            accountId: 'acct_icici_card',
            flow: FlowType.spend,
            amountPaise: 119900,
            isDebit: true,
            isCardFundedUpi: true,
            paymentMethod: PaymentMethod.creditCard,
            category: 'Bills & Utilities',
            payee: 'Airtel Fiber',
            note: 'RuPay Card UPI',
            effectiveAt: today9am.subtract(const Duration(days: 4)).toUtc(),
          ),
        ];

        for (final t in sampleTxns) {
          await db.into(db.transactions).insertOnConflictUpdate(
                WorkbenchDatabase.transactionToCompanion(t),
              );
        }

        await db.into(db.commitments).insertOnConflictUpdate(
              CommitmentsCompanion(
                id: const Value('comm_rent_3500'),
                title: const Value('House Maintenance'),
                amountPaise: const Value(350000),
                dueAt: Value(today9am.add(const Duration(days: 3)).toUtc()),
                category: const Value('Bills & Utilities'),
                accountId: const Value('acct_hdfc_bank'),
                isIncluded: const Value(true),
              ),
            );

        await db.into(db.cardStatements).insertOnConflictUpdate(
              CardStatementsCompanion(
                id: const Value('stmt_icici_latest'),
                cardAccountId: const Value('acct_icici_card'),
                cycleStart: Value(
                  DateTime(now.year, now.month - 1, 20).toUtc(),
                ),
                cycleClose: Value(
                  DateTime(now.year, now.month, 19).subtract(const Duration(days: 30)).toUtc(),
                ),
                dueDate: Value(today9am.add(const Duration(days: 5)).toUtc()),
                statementBalancePaise: const Value(650000),
                minimumDuePaise: const Value(50000),
                aprBps: const Value(4200),
              ),
            );

        await db.into(db.trips).insertOnConflictUpdate(
              TripsCompanion(
                id: const Value('trip_goa_sample'),
                name: const Value('Coorg Weekend'),
                participantsJson: Value(jsonEncode(['You', 'Aarav', 'Meera'])),
                createdAt: Value(today9am.subtract(const Duration(days: 5)).toUtc()),
              ),
            );

        await db.into(db.tripExpenses).insertOnConflictUpdate(
              TripExpensesCompanion(
                id: const Value('texp_1'),
                tripId: const Value('trip_goa_sample'),
                title: const Value('Homestay Booking'),
                totalPaise: const Value(900000),
                personalSharePaise: const Value(300000),
                paidBy: const Value('You'),
                sharesJson: Value(
                  jsonEncode({'You': 300000, 'Aarav': 300000, 'Meera': 300000}),
                ),
                createdAt: Value(today9am.subtract(const Duration(days: 5)).toUtc()),
              ),
            );

        await db.into(db.waitingListItems).insertOnConflictUpdate(
              WaitingListItemsCompanion(
                id: const Value('wait_1'),
                title: const Value('Noise Cancelling Headphones'),
                pricePaise: const Value(1499900),
                reason: const Value('Check 72-Hour Cooling Off'),
                status: const Value('WAITING'),
                createdAt: Value(today9am.subtract(const Duration(days: 1)).toUtc()),
                remindAt: Value(today9am.add(const Duration(days: 2)).toUtc()),
              ),
            );

        await db.into(db.savingsGoals).insertOnConflictUpdate(
              SavingsGoalsCompanion(
                id: const Value('goal_1'),
                title: const Value('Emergency Fund'),
                targetPaise: const Value(10000000),
                savedPaise: const Value(4200000),
                targetDate: Value(today9am.add(const Duration(days: 180)).toUtc()),
              ),
            );
      });
      _revision++;
    });
  }
}
