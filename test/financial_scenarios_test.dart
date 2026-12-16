import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:timezone/timezone.dart' as tz;

import 'package:wise_spend/core/time_utils.dart';
import 'package:wise_spend/data/database/workbench_database.dart';
import 'package:wise_spend/data/repositories/workbench_store.dart';
import 'package:wise_spend/data/security/backup_service.dart';
import 'package:wise_spend/domain/engines/bank_balances.dart';
import 'package:wise_spend/domain/engines/card_billing_summary.dart';
import 'package:wise_spend/domain/engines/commitment_engine.dart';
import 'package:wise_spend/domain/engines/ledger_isolate_resolver.dart';
import 'package:wise_spend/domain/engines/spending_ledger.dart';
import 'package:wise_spend/domain/models/financial_models.dart';
import 'package:wise_spend/domain/parsers/sms_transaction_parser.dart';
import 'package:wise_spend/features/widget_bridge/money_widget_bridge.dart';

import 'test_fixtures.dart';

void main() {
  late tz.Location ist;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    WorkbenchTime.ensureInitialized();
    ist = WorkbenchTime.istLocation();
  });

  group('Section 03 Worked Reconciliation & Core Rules', () {
    test('Worked example: bank balance, card spend, commitments, shared meal', () {
      final t9am = tz.TZDateTime(ist, 2026, 12, 16, 9, 0).toUtc();
      final t10am = tz.TZDateTime(ist, 2026, 12, 16, 10, 0).toUtc();
      final t1015am = tz.TZDateTime(ist, 2026, 12, 16, 10, 15).toUtc();

      const bank = AccountRecord(
        id: 'bank1',
        name: 'HDFC',
        institution: 'HDFC',
        last4: '1234',
        kind: AccountKind.bank,
      );
      const card = AccountRecord(
        id: 'card1',
        name: 'Regalia',
        institution: 'HDFC',
        last4: '5678',
        kind: AccountKind.creditCard,
      );

      final obs = BalanceObservation(
        id: 'obs1',
        accountId: 'bank1',
        observedAt: t9am,
        balancePaise: 2000000, // ₹20,000
      );

      final txns = [
        FinancialTransaction(
          id: 't1',
          fingerprint: 'fp1',
          accountId: 'bank1',
          flow: FlowType.spend,
          amountPaise: 120000, // ₹1,200 UPI
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'Food & Dining',
          payee: 'Merchant A',
          effectiveAt: t10am,
        ),
        FinancialTransaction(
          id: 't2',
          fingerprint: 'fp2',
          accountId: 'card1',
          flow: FlowType.spend,
          amountPaise: 80000, // ₹800 Card
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Shopping',
          payee: 'Merchant B',
          effectiveAt: t1015am,
        ),
      ];

      final bankRes = BankBalances.compute(
        accounts: [bank, card],
        observations: [obs],
        transactions: txns,
      );
      expect(bankRes.combinedBalancePaise, 1880000); // ₹18,800

      final spend = SpendingLedger.totalPersonalSpendPaise(txns, location: ist);
      expect(spend, 200000); // ₹2,000

      final commEval = CommitmentEngine.evaluate(
        combinedBankBalancePaise: bankRes.combinedBalancePaise,
        commitments: [
          CommitmentItem(
            id: 'c1',
            title: 'Rent + Bills',
            amountPaise: 350000, // ₹3,500
            dueAt: t1015am,
            category: 'Bills',
          ),
        ],
        transactions: txns,
        asOf: tz.TZDateTime.from(t1015am, ist),
      );
      expect(commEval.afterCommitmentsPaise, 1530000); // ₹15,300
    });

    test('Shared meal ₹1,000 with ₹400 personal share', () {
      final t9am = tz.TZDateTime(ist, 2026, 12, 16, 9, 0).toUtc();
      final t11am = tz.TZDateTime(ist, 2026, 12, 16, 11, 0).toUtc();
      const bank = AccountRecord(
        id: 'bank1',
        name: 'HDFC',
        institution: 'HDFC',
        last4: '1234',
        kind: AccountKind.bank,
      );
      final obs = BalanceObservation(
        id: 'obs1',
        accountId: 'bank1',
        observedAt: t9am,
        balancePaise: 1000000, // ₹10,000
      );
      final sharedMeal = FinancialTransaction(
        id: 'meal',
        fingerprint: 'meal_fp',
        accountId: 'bank1',
        flow: FlowType.spend,
        amountPaise: 100000, // ₹1,000 cash out
        personalSharePaise: 40000, // ₹400 personal spend
        isDebit: true,
        paymentMethod: PaymentMethod.upi,
        category: 'Food & Dining',
        payee: 'Dinner',
        effectiveAt: t11am,
      );

      final bankRes = BankBalances.compute(
        accounts: [bank],
        observations: [obs],
        transactions: [sharedMeal],
      );
      expect(bankRes.combinedBalancePaise, 900000); // ₹9,000 (full ₹1,000 out)
      expect(
        SpendingLedger.totalPersonalSpendPaise([sharedMeal], location: ist),
        40000, // ₹400 personal share
      );
    });
  });

  group('Section 06 Acceptance Scenarios', () {
    test('FIN-01: Duplicate debit + reclassify as own-account transfer', () {
      final t9am = tz.TZDateTime(ist, 2026, 12, 16, 9, 0).toUtc();
      final t10am = tz.TZDateTime(ist, 2026, 12, 16, 10, 0).toUtc();

      const bank1 = AccountRecord(
        id: 'b1',
        name: 'HDFC',
        institution: 'HDFC',
        last4: '1111',
        kind: AccountKind.bank,
      );
      const bank2 = AccountRecord(
        id: 'b2',
        name: 'ICICI',
        institution: 'ICICI',
        last4: '2222',
        kind: AccountKind.bank,
      );

      final obs1 = BalanceObservation(
        id: 'o1',
        accountId: 'b1',
        observedAt: t9am,
        balancePaise: 1000000,
      );
      final obs2 = BalanceObservation(
        id: 'o2',
        accountId: 'b2',
        observedAt: t9am,
        balancePaise: 500000,
      );

      final rawTxns = [
        FinancialTransaction(
          id: 'tx1',
          fingerprint: 'same_fp',
          accountId: 'b1',
          flow: FlowType.spend,
          amountPaise: 250000,
          isDebit: true,
          paymentMethod: PaymentMethod.netBanking,
          category: 'General Spend',
          payee: 'Self Transfer',
          effectiveAt: t10am,
        ),
        FinancialTransaction(
          id: 'tx2',
          fingerprint: 'same_fp',
          accountId: 'b1',
          flow: FlowType.spend,
          amountPaise: 250000,
          isDebit: true,
          paymentMethod: PaymentMethod.netBanking,
          category: 'General Spend',
          payee: 'Self Transfer',
          effectiveAt: t10am,
        ),
      ];

      final before = LedgerIsolateResolver.resolveSync(
        LedgerResolutionRequest(
          accounts: [bank1, bank2],
          observations: [obs1, obs2],
          transactions: rawTxns,
          statements: const [],
          commitments: const [],
          payeeRules: const [],
          asOfUtc: t10am,
          timeZoneName: 'Asia/Kolkata',
          weeklyLimitPaise: 500000,
          weeklyCategories: const {},
          insightsYear: 2026,
          insightsMonth: 12,
          revision: 1,
        ),
      );
      expect(before.monthlySpendPaise, 250000); // One eligible purchase
      expect(before.bankBalanceResult.combinedBalancePaise, 1250000);

      // Reclassify primary tx1 as own-account transfer b1 -> b2
      final reclassified = [
        rawTxns.first.copyWith(
          flow: FlowType.transfer,
          linkedAccountId: 'b2',
          hasExplicitUserChoice: true,
        ),
        rawTxns[1],
      ];

      final after = LedgerIsolateResolver.resolveSync(
        LedgerResolutionRequest(
          accounts: [bank1, bank2],
          observations: [obs1, obs2],
          transactions: reclassified,
          statements: const [],
          commitments: const [],
          payeeRules: const [],
          asOfUtc: t10am,
          timeZoneName: 'Asia/Kolkata',
          weeklyLimitPaise: 500000,
          weeklyCategories: const {},
          insightsYear: 2026,
          insightsMonth: 12,
          revision: 2,
        ),
      );

      expect(after.monthlySpendPaise, 0);
      // b1 = 10,000 - 2,500 = 7,500; b2 = 5,000 + 2,500 = 7,500; combined = 15,000
      expect(after.bankBalanceResult.combinedBalancePaise, 1500000);
    });

    test('FIN-02: Matched bill payment before and after observation + missing bank data', () {
      final t8am = tz.TZDateTime(ist, 2026, 12, 16, 8, 0).toUtc();
      final t9am = tz.TZDateTime(ist, 2026, 12, 16, 9, 0).toUtc();
      final t10am = tz.TZDateTime(ist, 2026, 12, 16, 10, 0).toUtc();
      final asOf = tz.TZDateTime(ist, 2026, 12, 16, 12, 0);

      const bank = AccountRecord(
        id: 'b1',
        name: 'HDFC',
        institution: 'HDFC',
        last4: '1234',
        kind: AccountKind.bank,
      );

      // Case A: Payment at 08:00, observation at 09:00 already reflects ₹1,000 deduction (₹19,000)
      final billBefore = FinancialTransaction(
        id: 'bill_before',
        fingerprint: 'bill_before_fp',
        accountId: 'b1',
        flow: FlowType.spend,
        amountPaise: 100000,
        isDebit: true,
        paymentMethod: PaymentMethod.upi,
        category: 'Bills & Utilities',
        payee: 'BESCOM',
        effectiveAt: t8am,
      );
      final obsAt9 = BalanceObservation(
        id: 'obs9',
        accountId: 'b1',
        observedAt: t9am,
        balancePaise: 1900000,
      );
      final commBefore = CommitmentItem(
        id: 'c1',
        title: 'Power Bill',
        amountPaise: 100000,
        dueAt: t10am,
        category: 'Bills & Utilities',
        matchedTransactionId: 'bill_before',
      );

      final balA = BankBalances.compute(
        accounts: [bank],
        observations: [obsAt9],
        transactions: [billBefore],
      );
      final evalA = CommitmentEngine.evaluate(
        combinedBankBalancePaise: balA.combinedBalancePaise,
        commitments: [commBefore],
        transactions: [billBefore],
        asOf: asOf,
      );
      expect(evalA.afterCommitmentsPaise, 1900000); // Deducted once!

      // Case B: Observation at 09:00 (₹20,000), payment at 10:00 (₹1,000)
      final obs20k = BalanceObservation(
        id: 'obs20k',
        accountId: 'b1',
        observedAt: t9am,
        balancePaise: 2000000,
      );
      final billAfter = billBefore.copyWith(effectiveAt: t10am);
      final balB = BankBalances.compute(
        accounts: [bank],
        observations: [obs20k],
        transactions: [billAfter],
      );
      final evalB = CommitmentEngine.evaluate(
        combinedBankBalancePaise: balB.combinedBalancePaise,
        commitments: [commBefore],
        transactions: [billAfter],
        asOf: asOf,
      );
      expect(evalB.afterCommitmentsPaise, 1900000); // Deducted once!

      // Case C: Missing bank data stays unavailable (null)
      final balMissing = BankBalances.compute(
        accounts: [bank],
        observations: const [],
        transactions: const [],
      );
      final evalMissing = CommitmentEngine.evaluate(
        combinedBankBalancePaise: balMissing.combinedBalancePaise,
        commitments: [commBefore],
        transactions: const [],
        asOf: asOf,
      );
      expect(evalMissing.combinedBankBalancePaise, isNull);
      expect(evalMissing.afterCommitmentsPaise, isNull);
    });

    test('CARD-01: Close days 19th and 31st including leap Feb, repayments exclude spend', () {
      // Close on 19th: Feb 19 is included in ending cycle; Feb 20 starts new cycle
      final feb19 = tz.TZDateTime(ist, 2024, 2, 19, 15, 0);
      final win19 = WorkbenchTime.statementCycleFor(
        asOf: feb19,
        configuredCloseDay: 19,
      );
      expect(win19.nextCloseDate.day, 19);
      expect(win19.daysUntilClose, 0);
      expect(win19.billInLabel, 'Today');

      final feb20 = tz.TZDateTime(ist, 2024, 2, 20, 9, 0);
      final win20 = WorkbenchTime.statementCycleFor(
        asOf: feb20,
        configuredCloseDay: 19,
      );
      expect(win20.previousCloseDate.day, 19);
      expect(win20.cycleStart.day, 20);
      expect(win20.nextCloseDate.month, 3);
      expect(win20.nextCloseDate.day, 19);

      // Close on 31st in leap February 2024 -> clamps to Feb 29
      final leapFeb28 = tz.TZDateTime(ist, 2024, 2, 28, 12, 0);
      final winLeap = WorkbenchTime.statementCycleFor(
        asOf: leapFeb28,
        configuredCloseDay: 31,
      );
      expect(winLeap.nextCloseDate.month, 2);
      expect(winLeap.nextCloseDate.day, 29);
      expect(winLeap.daysUntilClose, 1);
      expect(winLeap.billInLabel, 'Tomorrow');

      // Non-leap Feb 2025 -> clamps to Feb 28
      final nonLeapFeb27 = tz.TZDateTime(ist, 2025, 2, 27, 12, 0);
      final winNonLeap = WorkbenchTime.statementCycleFor(
        asOf: nonLeapFeb27,
        configuredCloseDay: 31,
      );
      expect(winNonLeap.nextCloseDate.month, 2);
      expect(winNonLeap.nextCloseDate.day, 28);

      // Repayment reduces statement remaining without adding personal spend
      const card = AccountRecord(
        id: 'c1',
        name: 'HDFC Millennia',
        institution: 'HDFC',
        last4: '4321',
        kind: AccountKind.creditCard,
        creditLimitPaise: 10000000,
        statementCloseDay: 19,
      );
      final stmt = CardStatement(
        id: 's1',
        cardAccountId: 'c1',
        cycleStart: tz.TZDateTime(ist, 2026, 1, 20).toUtc(),
        cycleClose: tz.TZDateTime(ist, 2026, 2, 19).toUtc(),
        dueDate: tz.TZDateTime(ist, 2026, 3, 7).toUtc(),
        statementBalancePaise: 500000,
        minimumDuePaise: 25000,
      );
      final txns = [
        FinancialTransaction(
          id: 'repay1',
          fingerprint: 'rp1',
          accountId: 'c1',
          flow: FlowType.repayment,
          amountPaise: 200000,
          isDebit: false,
          paymentMethod: PaymentMethod.netBanking,
          category: 'Card Repayments',
          payee: 'HDFC Card Payment',
          effectiveAt: tz.TZDateTime(ist, 2026, 2, 22, 10, 0).toUtc(),
        ),
        FinancialTransaction(
          id: 'charge1',
          fingerprint: 'ch1',
          accountId: 'c1',
          flow: FlowType.spend,
          amountPaise: 150000,
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Shopping',
          payee: 'Amazon',
          effectiveAt: tz.TZDateTime(ist, 2026, 2, 23, 14, 0).toUtc(),
        ),
      ];
      final detail = CardBillingSummary.summarize(
        card: card,
        statements: [stmt],
        observations: const [],
        transactions: txns,
        asOf: tz.TZDateTime(ist, 2026, 2, 24, 18, 0),
      );
      expect(detail.statementRemainingPaise, 300000);
      expect(detail.unbilledChargesPaise, 150000);
      expect(detail.availableCreditPaise, 10000000 - 300000 - 150000);
      expect(
        SpendingLedger.totalPersonalSpendPaise(txns, location: ist),
        150000, // Repayment does not add spending
      );
    });

    test('INS-01: 13 payments, ties, repeated payees, prior Dec — Drift & in-memory agree', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final decTxns = <FinancialTransaction>[];
      // 13 eligible payments in Dec 2025, including ties and repeated payees
      for (var i = 0; i < 13; i++) {
        final amount = switch (i) {
          0 => 500000,
          1 => 500000, // Tie amount, same or newer time
          2 => 500000, // Tie amount + same time -> fingerprint asc
          _ => (13 - i) * 10000,
        };
        final hour = i == 1 ? 15 : 10;
        final fp = switch (i) {
          0 => 'fp_b',
          1 => 'fp_c',
          2 => 'fp_a',
          _ => 'fp_${i.toString().padLeft(2, '0')}',
        };
        final txn = FinancialTransaction(
          id: 'dec_$i',
          fingerprint: fp,
          accountId: 'b1',
          flow: FlowType.spend,
          amountPaise: amount,
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'Shopping',
          payee: i < 4 ? 'Repeated Cafe' : 'Merchant $i',
          effectiveAt: tz.TZDateTime(ist, 2025, 12, 10 + (i % 10), hour, 0).toUtc(),
        );
        decTxns.add(txn);
        await db.into(db.transactions).insert(
              WorkbenchDatabase.transactionToCompanion(txn),
            );
      }

      final memTop10 = SpendingLedger.top10Spends(
        decTxns,
        year: 2025,
        month: 12,
        location: ist,
      );
      final dbTop10 = await db.queryTop10Spends(
        year: 2025,
        month: 12,
        location: ist,
      );

      expect(memTop10.length, 10);
      expect(dbTop10.length, 10);
      expect(
        dbTop10.map((r) => r.transaction.id).toList(),
        memTop10.map((r) => r.transaction.id).toList(),
      );
      // Repeated payees kept separate
      expect(memTop10.where((r) => r.payee == 'Repeated Cafe').length, 4);
    });

    test('WID-01 & WID-02: Today split, thresholds, low balance boundary & PIN masking', () {
      final now = tz.TZDateTime(ist, 2026, 12, 16, 14, 0);
      final txns = [
        FinancialTransaction(
          id: 'w1',
          fingerprint: 'wfp1',
          accountId: 'c1',
          flow: FlowType.spend,
          amountPaise: 42000, // ₹420 card
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Food',
          payee: 'Card Merchant',
          effectiveAt: now.toUtc(),
        ),
        FinancialTransaction(
          id: 'w2',
          fingerprint: 'wfp2',
          accountId: 'b1',
          flow: FlowType.spend,
          amountPaise: 22000, // ₹220 UPI
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'Transport',
          payee: 'UPI Merchant',
          effectiveAt: now.toUtc(),
        ),
      ];

      final today = SpendingLedger.widgetTodayCardAndUpi(txns, now: now);
      expect(today.combinedPaise, 64000);
      expect(today.cardPaise, 42000);
      expect(today.upiPaise, 22000);

      LedgerResolutionSnapshot makeSnap(int? bankBalPaise) =>
          LedgerResolutionSnapshot(
            revision: 1,
            resolvedTransactions: txns,
            transferSuggestions: const [],
            monthlySpendPaise: 64000,
            todayBreakdown: today,
            categoryBreakdown: const {},
            top10Spends: const [],
            bankBalanceResult: BankBalanceResult(
              combinedBalancePaise: bankBalPaise,
              perAccount: const [],
              usedManualFallback: false,
            ),
            cardSnapshots: const [],
            cardDetails: const [],
            commitmentEvaluation: const CommitmentEvaluation(
              combinedBankBalancePaise: null,
              remainingObligationsPaise: 0,
              afterCommitmentsPaise: null,
              matchedCommitments: [],
              unmatchedCommitments: [],
              overdueCommitments: [],
              uncertainCommitments: [],
            ),
            weeklyAllowance: WeeklyAllowanceStatus(
              weeklyLimitPaise: 500000,
              spentThisWeekPaise: 64000,
              remainingPaise: 436000,
              weekStart: WorkbenchTime.startOfWeekMonday(now),
            ),
          );

      // Thresholds: 640 out of 1000 (<70% On Track), 640 out of 914 (70% Near Limit),
      // 640 out of 640 (100% Near Limit), 640 out of 600 (>100% Over Limit)
      final pOnTrack = WidgetStateLoader.buildPayload(
        widgetId: 1,
        snapshot: makeSnap(600000),
        accounts: const [],
        transactions: txns,
        now: now,
        isMasked: false,
        themeMode: 'light',
        monthlyLimitPaise: 100000,
      );
      expect(pOnTrack.limitStatus, WidgetLimitStatus.onTrack);
      expect(pOnTrack.toNativeJson()['todayDisplay'], '−₹640');
      // ₹6,000 exact -> NOT low balance (strictly below ₹6,000)
      expect(pOnTrack.lowBalanceAlert, isFalse);

      final pNear100 = WidgetStateLoader.buildPayload(
        widgetId: 1,
        snapshot: makeSnap(599999), // ₹5,999.99 -> triggers Low Balance!
        accounts: const [],
        transactions: txns,
        now: now,
        isMasked: false,
        themeMode: 'light',
        monthlyLimitPaise: 64000, // 100%
      );
      expect(pNear100.limitStatus, WidgetLimitStatus.nearLimit);
      expect(pNear100.lowBalanceAlert, isTrue);
      expect(pNear100.toNativeJson()['bankBalanceDisplay'], '₹5,999.99');

      final pOver = WidgetStateLoader.buildPayload(
        widgetId: 1,
        snapshot: makeSnap(500000),
        accounts: const [],
        transactions: txns,
        now: now,
        isMasked: false,
        themeMode: 'dark',
        monthlyLimitPaise: 60000,
        lowBalanceThresholdPaise: 0, // disabled
      );
      expect(pOver.limitStatus, WidgetLimitStatus.overLimit);
      expect(pOver.progressRatio, 1.0);
      expect(pOver.lowBalanceAlert, isFalse);

      // Missing balance -> no low-balance alert
      final pMissing = WidgetStateLoader.buildPayload(
        widgetId: 1,
        snapshot: makeSnap(null),
        accounts: const [],
        transactions: txns,
        now: now,
        isMasked: false,
        themeMode: 'light',
        monthlyLimitPaise: 100000,
      );
      expect(pMissing.lowBalanceAlert, isFalse);

      // PIN-masked payload leaks ZERO amounts or alerts
      final pMasked = WidgetStateLoader.buildPayload(
        widgetId: 1,
        snapshot: makeSnap(100000),
        accounts: const [],
        transactions: txns,
        now: now,
        isMasked: true,
        themeMode: 'light',
        monthlyLimitPaise: 100000,
      );
      final maskedJson = pMasked.toNativeJson();
      expect(maskedJson['todayDisplay'], '••••');
      expect(maskedJson['bankBalanceDisplay'], '••••');
      expect(maskedJson['lowBalanceAlert'], isFalse);
      expect(maskedJson['limitStatus'], 'Locked');
      expect(maskedJson.containsKey('todayCombinedSpendPaise'), isFalse);
    });

    test('DATA-01: Drift schema v11 -> v12 upgrade + encrypted SWB backup/restore + wrong passphrase', () async {
      // 1. Create a v11 SQLite database manually, insert a transaction & correction
      final rawDb = sqlite.sqlite3.openInMemory();
      rawDb.execute('''
        CREATE TABLE source_archives (id TEXT PRIMARY KEY, source_type TEXT NOT NULL, sender TEXT NOT NULL, body TEXT NOT NULL, received_at INTEGER NOT NULL, fingerprint TEXT NOT NULL, is_deleted INTEGER NOT NULL DEFAULT 0);
        CREATE TABLE accounts (id TEXT PRIMARY KEY, name TEXT NOT NULL, institution TEXT NOT NULL, last4 TEXT NOT NULL, kind TEXT NOT NULL, manual_balance_paise INTEGER, credit_limit_paise INTEGER, statement_close_day INTEGER NOT NULL DEFAULT 19, due_day INTEGER, apr_bps INTEGER, is_included INTEGER NOT NULL DEFAULT 1);
        CREATE TABLE balance_observations (id TEXT PRIMARY KEY, account_id TEXT NOT NULL, observed_at INTEGER NOT NULL, balance_paise INTEGER NOT NULL, available_credit_paise INTEGER, source_id TEXT, is_valid INTEGER NOT NULL DEFAULT 1);
        CREATE TABLE transactions (id TEXT PRIMARY KEY, fingerprint TEXT NOT NULL, account_id TEXT NOT NULL, linked_account_id TEXT, flow TEXT NOT NULL, amount_paise INTEGER NOT NULL, is_debit INTEGER NOT NULL, personal_share_paise INTEGER, refund_adjustment_paise INTEGER NOT NULL DEFAULT 0, transfer_hold_active INTEGER NOT NULL DEFAULT 0, is_duplicate INTEGER NOT NULL DEFAULT 0, duplicate_of_id TEXT, is_card_funded_upi INTEGER NOT NULL DEFAULT 0, payment_method TEXT NOT NULL, category TEXT NOT NULL, payee TEXT NOT NULL, note TEXT NOT NULL DEFAULT '', tags_json TEXT NOT NULL DEFAULT '[]', effective_at INTEGER NOT NULL, source_record_id TEXT, has_explicit_user_choice INTEGER NOT NULL DEFAULT 0);
        INSERT INTO accounts (id, name, institution, last4, kind) VALUES ('a1', 'HDFC', 'HDFC', '1111', 'BANK');
        INSERT INTO transactions (id, fingerprint, account_id, flow, amount_paise, is_debit, payment_method, category, payee, note, effective_at, has_explicit_user_choice)
          VALUES ('tx_v11', 'fp_v11', 'a1', 'SPEND', 125000, 1, 'UPI', 'Food & Dining', 'Swiggy', 'Kept Edit', 1765800000, 1);
        PRAGMA user_version = 11;
      ''');

      final upgradedDb = WorkbenchDatabase(NativeDatabase.opened(rawDb));
      final txnsAfterUpgrade = await upgradedDb.queryActivity();
      expect(txnsAfterUpgrade.length, 1);
      expect(txnsAfterUpgrade.first.note, 'Kept Edit');
      expect(txnsAfterUpgrade.first.effectivePersonalAmountPaise, 125000);

      // 2. Export encrypted SWB backup
      final backupSvc = BackupService(kdfIterations: 10000);
      final encrypted = await backupSvc.exportEncryptedBackup(
        db: upgradedDb,
        passphrase: 'correct-horse-battery',
      );

      // 3. Restore into a fresh DB: invalid passphrase must fail and NOT overwrite
      final targetDb = WorkbenchDatabase(NativeDatabase.memory());
      final store = WorkbenchStore(
        db: targetDb,
        activeClock: Clock.fixed(DateTime.utc(2026, 12, 16)),
      );
      await insertTestBackupFixture(store);
      final beforeCount = (await targetDb.queryActivity()).length;
      expect(beforeCount, greaterThan(1));

      await expectLater(
        () => backupSvc.restoreEncryptedBackup(
          db: targetDb,
          encryptedJson: encrypted,
          passphrase: 'wrong-passphrase',
        ),
        throwsA(isA<BackupDecryptionException>()),
      );
      // Existing data untouched!
      expect((await targetDb.queryActivity()).length, beforeCount);

      // 4. Valid passphrase restores exact v11 record
      await backupSvc.restoreEncryptedBackup(
        db: targetDb,
        encryptedJson: encrypted,
        passphrase: 'correct-horse-battery',
      );
      final restoredTxns = await targetDb.queryActivity();
      expect(restoredTxns.length, 1);
      expect(restoredTxns.first.id, 'tx_v11');
      expect(restoredTxns.first.note, 'Kept Edit');

      await upgradedDb.close();
      await targetDb.close();
    });

    test('SMS Parser parses bank debit + Avl Bal and card-funded UPI', () {
      const bank = AccountRecord(
        id: 'b1',
        name: 'HDFC',
        institution: 'HDFC',
        last4: '4821',
        kind: AccountKind.bank,
      );
      const card = AccountRecord(
        id: 'c1',
        name: 'ICICI RuPay',
        institution: 'ICICI',
        last4: '9034',
        kind: AccountKind.creditCard,
      );

      final res1 = SmsTransactionParser.parseSms(
        id: 'sms1',
        sender: 'AD-HDFCBK',
        body:
            'Rs.1,200.00 debited from A/c XX4821 via UPI to Swiggy on 16-12-26. Avl Bal Rs.18,800.00',
        receivedAt: DateTime.utc(2026, 12, 16, 4, 30),
        knownAccounts: [bank, card],
      );
      expect(res1.transaction?.amountPaise, 120000);
      expect(res1.transaction?.paymentMethod, PaymentMethod.upi);
      expect(res1.transaction?.category, 'Food & Dining');
      expect(res1.balanceObservation?.balancePaise, 1880000);

      final res2 = SmsTransactionParser.parseSms(
        id: 'sms2',
        sender: 'VM-ICICIB',
        body:
            'INR 1,199.00 spent on ICICI Credit Card XX9034 via UPI at Airtel Fiber.',
        receivedAt: DateTime.utc(2026, 12, 16, 5, 0),
        knownAccounts: [bank, card],
      );
      expect(res2.transaction?.isCardFundedUpi, isTrue);
      expect(res2.transaction?.paymentMethod, PaymentMethod.creditCard);
    });
  });
}
