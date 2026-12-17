import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../../domain/engines/ledger_isolate_resolver.dart';
import '../../domain/engines/vendor_intelligence.dart';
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
    this.widgetAmountsHidden = false,
    this.pinEnabled = false,
    this.biometricEnabled = false,
    this.proEntitlementActive = false,
    this.lastSyncAt,
    this.lastSmsSyncMs,
    this.nextPaydayAt,
    this.savingsToProtectPaise = 0,
    this.monthlySalaryPaise,
    this.categoryBudgetsPaise = const {},
    this.customCategories = const [],
    this.autoLabelObvious = false,
    this.contactsOptIn = false,
    this.expenseLocationOptIn = false,
    this.notificationsEnabled = true,
    this.spendAlertsEnabled = true,
    this.otpAlertsEnabled = true,
    this.limitAlertsEnabled = true,
    this.billAlertsEnabled = true,
    this.incomeAlertsEnabled = true,
    this.dailySummaryEnabled = true,
  });

  final int weeklyLimitPaise;
  final Set<String> weeklyCategories;
  final int monthlyLimitPaise;
  final int defaultCloseDay;
  final String themeName; // light, dark, amoled, system
  final bool amountsHidden;
  final bool widgetAmountsHidden;
  final bool pinEnabled;
  final bool biometricEnabled;
  final bool proEntitlementActive;
  final DateTime? lastSyncAt;
  final int? lastSmsSyncMs;
  final DateTime? nextPaydayAt;
  final int savingsToProtectPaise;
  final int? monthlySalaryPaise;
  final Map<String, int> categoryBudgetsPaise;
  final List<String> customCategories;
  final bool autoLabelObvious;
  final bool contactsOptIn;
  final bool expenseLocationOptIn;
  final bool notificationsEnabled;
  final bool spendAlertsEnabled;
  final bool otpAlertsEnabled;
  final bool limitAlertsEnabled;
  final bool billAlertsEnabled;
  final bool incomeAlertsEnabled;
  final bool dailySummaryEnabled;
}

class BatchLabelUndoToken {
  const BatchLabelUndoToken({
    required this.payee,
    required this.newCategory,
    required this.previousTransactions,
    required this.previousRule,
  });

  final String payee;
  final String newCategory;
  final List<FinancialTransaction> previousTransactions;
  final PayeeRuleRow? previousRule;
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
    final customCatsRaw = map['customCategoriesJson'];
    final customCats = customCatsRaw == null || customCatsRaw.isEmpty
        ? <String>[]
        : (jsonDecode(customCatsRaw) as List<dynamic>)
            .map((e) => e.toString())
            .toList(growable: false);
    return WorkbenchPreferences(
      weeklyLimitPaise:
          int.tryParse(map['weeklyLimitPaise'] ?? '') ?? 500000,
      weeklyCategories: weeklyCats,
      monthlyLimitPaise:
          int.tryParse(map['monthlyLimitPaise'] ?? '') ?? 2500000,
      defaultCloseDay: int.tryParse(map['defaultCloseDay'] ?? '') ?? 19,
      themeName: map['themeName'] ?? 'system',
      amountsHidden: map['amountsHidden'] == 'true',
      widgetAmountsHidden: map['widgetAmountsHidden'] == 'true',
      pinEnabled: map['pinEnabled'] == 'true',
      biometricEnabled: map['biometricEnabled'] == 'true',
      proEntitlementActive: map['proEntitlementActive'] == 'true',
      lastSyncAt: map['lastSyncAt'] != null
          ? DateTime.tryParse(map['lastSyncAt']!)
          : null,
      lastSmsSyncMs: int.tryParse(map['lastSmsSyncMs'] ?? ''),
      nextPaydayAt: map['nextPaydayAt'] != null
          ? DateTime.tryParse(map['nextPaydayAt']!)
          : null,
      savingsToProtectPaise:
          int.tryParse(map['savingsToProtectPaise'] ?? '') ?? 0,
      monthlySalaryPaise: int.tryParse(map['monthlySalaryPaise'] ?? ''),
      categoryBudgetsPaise: categoryBudgets,
      customCategories: customCats,
      autoLabelObvious: map['autoLabelObvious'] == 'true',
      contactsOptIn: map['contactsOptIn'] == 'true',
      expenseLocationOptIn: map['expenseLocationOptIn'] == 'true',
      notificationsEnabled: map['notificationsEnabled'] != 'false',
      spendAlertsEnabled: map['spendAlertsEnabled'] != 'false',
      otpAlertsEnabled: map['otpAlertsEnabled'] != 'false',
      limitAlertsEnabled: map['limitAlertsEnabled'] != 'false',
      billAlertsEnabled: map['billAlertsEnabled'] != 'false',
      incomeAlertsEnabled: map['incomeAlertsEnabled'] != 'false',
      dailySummaryEnabled: map['dailySummaryEnabled'] != 'false',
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

  /// Toggles an account/card's active inclusion without deleting SMS or history.
  Future<void> setAccountIncluded(String accountId, bool isIncluded) {
    return _serializeWrite(() async {
      await (db.update(db.accounts)..where((a) => a.id.equals(accountId))).write(
        AccountsCompanion(isIncluded: Value(isIncluded)),
      );
      _revision++;
    });
  }

  /// Sets a manual bank balance override stamped with the current time.
  Future<void> setManualBankBalance(String accountId, int? balancePaise) {
    return _serializeWrite(() async {
      await (db.update(db.accounts)..where((a) => a.id.equals(accountId))).write(
        AccountsCompanion(
          manualBalancePaise: Value(balancePaise),
          manualBalanceUpdatedAt: Value(
            balancePaise != null ? _clock.now().toUtc() : null,
          ),
        ),
      );
      _revision++;
    });
  }

  static List<VendorsCompanion>? _cachedCatalog;

  static Future<List<VendorsCompanion>> _loadBundledCatalog() async {
    final existing = _cachedCatalog;
    if (existing != null) return existing;
    final companions = <VendorsCompanion>[];
    try {
      final rawJson = await rootBundle.loadString(
        'assets/vendor_catalog.json',
        cache: false,
      );
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      for (final item in decoded) {
        if (item is! Map) continue;
        final key = (item['matchKey'] ?? '').toString();
        final name = (item['displayName'] ?? '').toString();
        final cat = (item['category'] ?? 'General Spend').toString();
        final flow = (item['flow'] ?? 'SPEND').toString();
        final monthly = item['defaultMonthly'] == true;
        if (key.length < 3 || name.isEmpty) continue;
        companions.add(
          VendorsCompanion(
            aliasKey: Value(key),
            name: Value(name),
            category: Value(cat),
            origin: const Value('bundled'),
            flow: Value(flow),
            isMonthlyCommitment: Value(monthly),
          ),
        );
      }
      if (companions.isNotEmpty) {
        _cachedCatalog = List<VendorsCompanion>.unmodifiable(companions);
      }
    } catch (_) {
      // Safe fallback when Flutter asset bundle isn't initialized in pure unit tests.
    }
    return companions;
  }

  bool _vendorSeedDone = false;

  /// Seeds offline `Vendors` SQLite table from bundled CSV/online directory
  /// (`assets/vendor_catalog.json`) without overwriting user-edited entries.
  Future<void> ensureVendorSeeded() async {
    if (_vendorSeedDone) return;
    _vendorSeedDone = true;

    final existingVer = await (db.select(db.appPreferences)
          ..where((p) => p.key.equals('vendorSeedVersion')))
        .getSingleOrNull();
    if (existingVer?.value == '3' && await db.countVendors() > 0) {
      return;
    }

    final companions = await _loadBundledCatalog();

    await _serializeWrite(() async {
      await db.transaction(() async {
        // Clean obsolete non-user seed rows from older seed formats before seeding v3.
        await (db.delete(db.vendors)
              ..where((v) => v.origin.equals('user').not()))
            .go();
        for (var i = 0; i < companions.length; i += 100) {
          final end =
              (i + 100 < companions.length) ? i + 100 : companions.length;
          final chunk = companions.sublist(i, end);
          final placeholders = List.filled(
            chunk.length,
            '(?, ?, ?, ?, ?, ?)',
          ).join(', ');
          final args = <Object?>[];
          for (final c in chunk) {
            args.add(c.aliasKey.value);
            args.add(c.name.value);
            args.add(c.category.value);
            args.add(c.origin.value);
            args.add(c.flow.value);
            args.add(c.isMonthlyCommitment.value ? 1 : 0);
          }
          await db.customStatement(
            'INSERT OR IGNORE INTO vendors '
            '(alias_key, name, category, origin, flow, is_monthly_commitment) '
            'VALUES $placeholders',
            args,
          );
        }
        await db.into(db.appPreferences).insertOnConflictUpdate(
              const AppPreferencesCompanion(
                key: Value('vendorSeedVersion'),
                value: Value('3'),
              ),
            );
      });
    });
  }

  Future<void> saveVendorEntry({
    required String rawPayeeOrKey,
    required String displayName,
    required String category,
    required FlowType flow,
    bool isMonthlyCommitment = false,
    int? defaultDueDay,
    int? typicalAmountPaise,
  }) {
    return _serializeWrite(() async {
      final key = VendorIntelligence.normalizeKey(rawPayeeOrKey);
      if (key.isEmpty) return;
      await db.transaction(() async {
        await db.into(db.vendors).insertOnConflictUpdate(
              VendorsCompanion(
                aliasKey: Value(key),
                name: Value(displayName.trim()),
                category: Value(category),
                origin: const Value('user'),
                flow: Value(flow.storageKey),
                isMonthlyCommitment: Value(isMonthlyCommitment),
                defaultDueDay: Value(defaultDueDay),
              ),
            );
        if (isMonthlyCommitment &&
            typicalAmountPaise != null &&
            typicalAmountPaise > 0) {
          final now = _clock.now().toUtc();
          final targetDay = defaultDueDay ?? now.day;
          final maxDay = DateTime.utc(now.year, now.month + 1, 0).day;
          final clamped = targetDay > maxDay ? maxDay : targetDay;
          final due = DateTime.utc(now.year, now.month, clamped, 12);
          await db.into(db.commitments).insertOnConflictUpdate(
                CommitmentsCompanion(
                  id: Value('comm_vendor_$key'),
                  title: Value(displayName.trim()),
                  amountPaise: Value(typicalAmountPaise),
                  dueAt: Value(due),
                  category: Value(category),
                  isIncluded: const Value(true),
                  frequency: Value(CommitmentFrequency.monthly.storageKey),
                ),
              );
        }
      });
      _revision++;
    });
  }

  Future<LedgerResolutionSnapshot> resolveLedger({
    required int insightsYear,
    required int insightsMonth,
    String timeZoneName = 'Asia/Kolkata',
    bool useIsolate = true,
  }) async {
    await ensureVendorSeeded();
    final prefs = await loadPreferences();
    final accountRows = await db.select(db.accounts).get();
    final obsRows = await db.select(db.balanceObservations).get();
    final txnRows = await db.select(db.transactions).get();
    final stmtRows = await db.select(db.cardStatements).get();
    final commRows = await db.select(db.commitments).get();
    final ruleRows = await db.select(db.payeeRules).get();
    final vendorRows = await db.select(db.vendors).get();

    final accounts = accountRows
        .map(
          (r) => AccountRecord(
            id: r.id,
            name: r.name,
            institution: r.institution,
            last4: r.last4,
            kind: AccountKind.fromStorage(r.kind),
            manualBalancePaise: r.manualBalancePaise,
            manualBalanceUpdatedAt: r.manualBalanceUpdatedAt?.toUtc(),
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
            reportedOutstandingPaise: r.reportedOutstandingPaise,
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
            isEmiOffer: r.isEmiOffer,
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
            frequency: CommitmentFrequency.fromStorage(r.frequency),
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

    final vendorsList = vendorRows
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
      savingsToProtectPaise: prefs.savingsToProtectPaise,
      nextPaydayUtc: prefs.nextPaydayAt,
      monthlySalaryPaise: prefs.monthlySalaryPaise,
      vendors: vendorsList,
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

  Future<BatchLabelUndoToken> batchLabelPayee({
    required String payee,
    required String category,
    required FlowType flow,
  }) {
    return _serializeWrite(() async {
      final previousTxns = <FinancialTransaction>[];
      PayeeRuleRow? previousRule;
      await db.transaction(() async {
        final now = _clock.now().toUtc();
        final id = 'rule_${payee.toLowerCase().hashCode}';
        previousRule = await (db.select(db.payeeRules)
              ..where((r) => r.id.equals(id)))
            .getSingleOrNull();
        await db.into(db.payeeRules).insertOnConflictUpdate(
              PayeeRulesCompanion(
                id: Value(id),
                payeePattern: Value(payee),
                category: Value(category),
                flow: Value(flow.storageKey),
                updatedAt: Value(now),
              ),
            );

        final matchingRows = await (db.select(db.transactions)
              ..where(
                (t) =>
                    t.payee.equals(payee) &
                    t.hasExplicitUserChoice.equals(false),
              ))
            .get();

        for (final row in matchingRows) {
          final prev = WorkbenchDatabase.transactionFromRow(row);
          previousTxns.add(prev);
          final updated = prev.copyWith(category: category, flow: flow);
          await db.into(db.transactions).insertOnConflictUpdate(
                WorkbenchDatabase.transactionToCompanion(updated),
              );
        }
      });
      _revision++;
      return BatchLabelUndoToken(
        payee: payee,
        newCategory: category,
        previousTransactions: previousTxns,
        previousRule: previousRule,
      );
    });
  }

  Future<void> restoreBatchLabelUndo(BatchLabelUndoToken token) {
    return _serializeWrite(() async {
      await db.transaction(() async {
        final id = 'rule_${token.payee.toLowerCase().hashCode}';
        if (token.previousRule == null) {
          await (db.delete(db.payeeRules)..where((r) => r.id.equals(id))).go();
        } else {
          final prev = token.previousRule!;
          await db.into(db.payeeRules).insertOnConflictUpdate(
                PayeeRulesCompanion(
                  id: Value(prev.id),
                  payeePattern: Value(prev.payeePattern),
                  category: Value(prev.category),
                  flow: Value(prev.flow),
                  updatedAt: Value(prev.updatedAt),
                ),
              );
        }
        for (final txn in token.previousTransactions) {
          await db.into(db.transactions).insertOnConflictUpdate(
                WorkbenchDatabase.transactionToCompanion(txn),
              );
        }
      });
      _revision++;
    });
  }

  Future<int> ingestParsedResults(List<ParsedSmsResult> results) async {
    await ensureVendorSeeded();
    return _serializeWrite(() async {
      var insertedCount = 0;
      await db.transaction(() async {
        final vendorRows = await db.select(db.vendors).get();
        final vendorMap = <String, VendorEntry>{
          for (final r in vendorRows)
            r.aliasKey: VendorEntry(
              aliasKey: r.aliasKey,
              name: r.name,
              category: r.category,
              origin: r.origin,
              flow: FlowType.fromStorage(r.flow),
              isMonthlyCommitment: r.isMonthlyCommitment,
              defaultDueDay: r.defaultDueDay,
            ),
        };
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
          if (item.discoveredAccount != null) {
            final acc = item.discoveredAccount!;
            await db.into(db.accounts).insert(
                  AccountsCompanion(
                    id: Value(acc.id),
                    name: Value(acc.name),
                    institution: Value(acc.institution),
                    last4: Value(acc.last4),
                    kind: Value(acc.kind.storageKey),
                    manualBalancePaise: Value(acc.manualBalancePaise),
                    manualBalanceUpdatedAt: Value(
                      acc.manualBalanceUpdatedAt?.toUtc(),
                    ),
                    creditLimitPaise: Value(acc.creditLimitPaise),
                    statementCloseDay: Value(acc.statementCloseDay),
                    dueDay: Value(acc.dueDay),
                    aprBps: Value(acc.aprBps),
                    isIncluded: Value(acc.isIncluded),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }
          if (item.balanceObservation != null) {
            final obs = item.balanceObservation!;
            await db.into(db.balanceObservations).insertOnConflictUpdate(
                  BalanceObservationsCompanion(
                    id: Value(obs.id),
                    accountId: Value(obs.accountId),
                    observedAt: Value(obs.observedAt.toUtc()),
                    balancePaise: Value(obs.balancePaise),
                    availableCreditPaise: Value(obs.availableCreditPaise),
                    reportedOutstandingPaise:
                        Value(obs.reportedOutstandingPaise),
                    sourceId: Value(obs.sourceId),
                    isValid: Value(obs.isValid),
                  ),
                );
          }
          if (item.discoveredStatement != null) {
            final stmt = item.discoveredStatement!;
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
                    isEmiOffer: Value(stmt.isEmiOffer),
                  ),
                );
          }
          if (item.discoveredReminder != null) {
            final rem = item.discoveredReminder!;
            await db.into(db.commitments).insert(
                  CommitmentsCompanion(
                    id: Value(rem.id),
                    title: Value(rem.title),
                    amountPaise: Value(rem.amountPaise),
                    dueAt: Value(rem.dueAt.toUtc()),
                    category: Value(rem.category),
                    accountId: Value(rem.accountId),
                    cardAccountId: Value(rem.cardAccountId),
                    isIncluded: Value(rem.isIncluded),
                    isReminderOnly: Value(rem.isReminderOnly),
                    isEstimate: Value(rem.isEstimate),
                    frequency: Value(rem.frequency.storageKey),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }
          if (item.transaction != null) {
            final rawTxn = item.transaction!;
            if (existingFingerprints.contains(rawTxn.fingerprint)) {
              // Avoid duplicating previously imported transactions.
              continue;
            }
            existingFingerprints.add(rawTxn.fingerprint);
            final txn =
                VendorIntelligence.normalizeTransaction(rawTxn, vendorMap);
            await db.into(db.transactions).insertOnConflictUpdate(
                  WorkbenchDatabase.transactionToCompanion(txn),
                );
            // Auto-match matching unmatched obligation within +/- 7 days of due date.
            if (txn.isDebit) {
              final unmatched = await (db.select(db.commitments)
                    ..where((c) => c.matchedTransactionId.isNull()))
                  .get();
              final txnKey = VendorIntelligence.normalizeKey(txn.payee);
              for (final c in unmatched) {
                if (c.amountPaise != txn.amountPaise) continue;
                final dayDiff =
                    txn.effectiveAt.difference(c.dueAt.toUtc()).inDays.abs();
                if (dayDiff > 7) continue;
                final commKey = VendorIntelligence.normalizeKey(c.title);
                if (commKey == txnKey ||
                    (commKey.length >= 4 &&
                        (txnKey.contains(commKey) || commKey.contains(txnKey)))) {
                  await (db.update(db.commitments)
                        ..where((row) => row.id.equals(c.id)))
                      .write(
                    CommitmentsCompanion(
                      matchedTransactionId: Value(txn.id),
                      isReminderOnly: const Value(false),
                      isUncertainMatch: const Value(false),
                    ),
                  );
                  break;
                }
              }
            }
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
              manualBalanceUpdatedAt: Value(
                account.manualBalanceUpdatedAt?.toUtc(),
              ),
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
              frequency: Value(item.frequency.storageKey),
            ),
          );
      _revision++;
    });
  }

  /// Marks a commitment paid/matched and, if Monthly, creates next month's obligation cleanly.
  Future<void> matchAndRollCommitment({
    required CommitmentItem item,
    required String transactionId,
  }) {
    return _serializeWrite(() async {
      await db.transaction(() async {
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
                matchedTransactionId: Value(transactionId),
                isReminderOnly: const Value(false),
                isEstimate: Value(item.isEstimate),
                isUncertainMatch: const Value(false),
                frequency: Value(item.frequency.storageKey),
              ),
            );
        if (item.frequency == CommitmentFrequency.monthly) {
          final currentUtc = item.dueAt.toUtc();
          final nextMonth = currentUtc.month == 12 ? 1 : currentUtc.month + 1;
          final nextYear =
              currentUtc.month == 12 ? currentUtc.year + 1 : currentUtc.year;
          final maxDay = DateTime.utc(nextYear, nextMonth + 1, 0).day;
          final clampedDay = currentUtc.day > maxDay ? maxDay : currentUtc.day;
          final nextDue = DateTime.utc(
            nextYear,
            nextMonth,
            clampedDay,
            currentUtc.hour,
            currentUtc.minute,
          );
          final nextId =
              'comm_${nextYear}_${nextMonth}_${item.id.hashCode.abs()}';
          await db.into(db.commitments).insert(
                CommitmentsCompanion(
                  id: Value(nextId),
                  title: Value(item.title),
                  amountPaise: Value(item.amountPaise),
                  dueAt: Value(nextDue),
                  category: Value(item.category),
                  accountId: Value(item.accountId),
                  cardAccountId: Value(item.cardAccountId),
                  isIncluded: Value(item.isIncluded),
                  matchedTransactionId: const Value(null),
                  isReminderOnly: const Value(false),
                  isEstimate: Value(item.isEstimate),
                  isUncertainMatch: const Value(false),
                  frequency: Value(item.frequency.storageKey),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      });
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
              reportedOutstandingPaise: Value(obs.reportedOutstandingPaise),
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
              isEmiOffer: Value(stmt.isEmiOffer),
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
            manualBalanceUpdatedAt: r.manualBalanceUpdatedAt?.toUtc(),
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
    String widgetMode = 'summary',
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
              widgetMode: Value(widgetMode),
              ownerToken: Value(ownerToken),
              updatedAt: Value(_clock.now().toUtc()),
            ),
          );
    });
  }

  Future<List<WidgetPlacementRow>> getWidgetPlacements() {
    return db.select(db.widgetPlacements).get();
  }
}
