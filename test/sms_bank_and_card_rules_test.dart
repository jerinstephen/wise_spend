import 'dart:convert';
import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:wise_spend/core/time_utils.dart';
import 'package:wise_spend/data/database/workbench_database.dart';
import 'package:wise_spend/data/notifications/bill_reminder_service.dart';
import 'package:wise_spend/data/repositories/workbench_store.dart';
import 'package:wise_spend/domain/engines/bank_balances.dart';
import 'package:wise_spend/domain/engines/card_billing_summary.dart';
import 'package:wise_spend/domain/engines/commitment_engine.dart';
import 'package:wise_spend/domain/engines/ledger_isolate_resolver.dart';
import 'package:wise_spend/domain/engines/notification_alert_engine.dart';
import 'package:wise_spend/domain/engines/vendor_intelligence.dart';
import 'package:wise_spend/domain/models/alert_models.dart';
import 'package:wise_spend/domain/models/financial_models.dart';
import 'package:wise_spend/domain/parsers/sms_transaction_parser.dart';
import 'package:wise_spend/features/widget_bridge/money_widget_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late tz.Location ist;

  setUpAll(() {
    WorkbenchTime.ensureInitialized();
    ist = WorkbenchTime.istLocation();
  });

  group('Bank Balance SMS Identification Rules', () {
    test('Filters unrecognized senders, OTPs, FASTag, expected refunds, and card-only alerts', () {
      final t = DateTime.utc(2026, 12, 16, 8, 0);

      // Unrecognized bank/sender
      final unknown = SmsTransactionParser.parseSms(
        id: '1',
        sender: 'AD-RANDOM',
        body: 'Rs.500 debited from A/c XX1234. Avl Bal Rs.10,000.',
        receivedAt: t,
        knownAccounts: const [],
      );
      expect(unknown.transaction, isNull);
      expect(unknown.balanceObservation, isNull);

      // OTP ignored
      final otp = SmsTransactionParser.parseSms(
        id: '2',
        sender: 'AD-HDFCBK',
        body: 'OTP is 482910 for Rs.2,500 transaction on HDFC Bank A/c XX4821.',
        receivedAt: t,
        knownAccounts: const [],
      );
      expect(otp.transaction, isNull);

      // FASTag / toll ignored
      final toll = SmsTransactionParser.parseSms(
        id: '3',
        sender: 'AD-ICICIB',
        body: 'Rs.120 debited for NHAI FASTag toll plaza from A/c XX1111. Avl Bal Rs.5,000',
        receivedAt: t,
        knownAccounts: const [],
      );
      expect(toll.transaction, isNull);
      expect(toll.balanceObservation, isNull);

      // Expected / future credit ignored
      final expected = SmsTransactionParser.parseSms(
        id: '4',
        sender: 'AD-AXISBK',
        body: 'Refund of Rs.899 will be credited to your Axis Bank A/c XX3333 in 3 days.',
        receivedAt: t,
        knownAccounts: const [],
      );
      expect(expected.transaction, isNull);

      // Credit card alert without bank account number does not emit bank balance
      final cardOnly = SmsTransactionParser.parseSms(
        id: '5',
        sender: 'AD-KOTAKB',
        body: 'Rs.1,500 spent on Kotak Credit Card XX7788. Available Credit Limit Rs.48,500.',
        receivedAt: t,
        knownAccounts: const [],
      );
      expect(cardOnly.discoveredAccount?.kind, AccountKind.creditCard);
      expect(cardOnly.balanceObservation?.balancePaise, 0);
      expect(cardOnly.balanceObservation?.availableCreditPaise, 4850000);
    });

    test('HDFC daily balance summary + same-day winner + drops unidentified account + UTR dedup + 48h card repayment', () {
      final hdfcDaily = SmsTransactionParser.parseSms(
        id: 'b1',
        sender: 'AD-HDFCBK',
        body:
            'Available Balance in HDFC Bank A/c XX4821 as on 15-12-2026 is Rs.45,000.00',
        receivedAt: DateTime.utc(2026, 12, 16, 4, 0),
        knownAccounts: const [],
      );
      expect(hdfcDaily.balanceObservation?.balancePaise, 4500000);
      expect(hdfcDaily.balanceObservation?.observedAt.day, 15);
      expect(hdfcDaily.discoveredAccount?.institution, 'HDFC');
      expect(hdfcDaily.discoveredAccount?.last4, '4821');

      const hdfcNumbered = AccountRecord(
        id: 'acct_hdfc_4821',
        name: 'HDFC 4821',
        institution: 'HDFC',
        last4: '4821',
        kind: AccountKind.bank,
      );
      const hdfcUnidentified = AccountRecord(
        id: 'acct_hdfc_0000',
        name: 'HDFC Unidentified',
        institution: 'HDFC',
        last4: '0000',
        kind: AccountKind.bank,
      );
      const hdfcCard = AccountRecord(
        id: 'acct_card_hdfc_9999',
        name: 'HDFC Card',
        institution: 'HDFC',
        last4: '9999',
        kind: AccountKind.creditCard,
      );

      // Two snapshots on 15 Dec (newer 18:00 wins over 09:00) + unidentified account snapshot
      final obsMorning = BalanceObservation(
        id: 'o_am',
        accountId: 'acct_hdfc_4821',
        observedAt: tz.TZDateTime(ist, 2026, 12, 15, 9, 0).toUtc(),
        balancePaise: 5000000,
      );
      final obsEvening = BalanceObservation(
        id: 'o_pm',
        accountId: 'acct_hdfc_4821',
        observedAt: tz.TZDateTime(ist, 2026, 12, 15, 18, 0).toUtc(),
        balancePaise: 4500000, // ₹45,000 wins for Dec 15
      );
      final obsUnidentified = BalanceObservation(
        id: 'o_unid',
        accountId: 'acct_hdfc_0000',
        observedAt: tz.TZDateTime(ist, 2026, 12, 15, 19, 0).toUtc(),
        balancePaise: 9999900, // Should be dropped because HDFC 4821 exists!
      );

      final tAfter1 = FinancialTransaction(
        id: 'tx_dup_1',
        fingerprint: 'fp_u1',
        accountId: 'acct_hdfc_4821',
        flow: FlowType.spend,
        amountPaise: 100000, // ₹1,000
        isDebit: true,
        paymentMethod: PaymentMethod.upi,
        category: 'Food & Dining',
        payee: 'Swiggy',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 16, 10, 0).toUtc(),
        referenceNumber: 'UTR99887766',
      );
      final tAfter1DupUtr = FinancialTransaction(
        id: 'tx_dup_2',
        fingerprint: 'fp_u2_different_sms_wording',
        accountId: 'acct_hdfc_4821',
        flow: FlowType.spend,
        amountPaise: 100000, // Same UTR -> deduplicated!
        isDebit: true,
        paymentMethod: PaymentMethod.upi,
        category: 'Food & Dining',
        payee: 'Swiggy',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 16, 10, 1).toUtc(),
        referenceNumber: 'UTR99887766',
      );
      final tBankCardPay = FinancialTransaction(
        id: 'tx_bank_cc',
        fingerprint: 'fp_bank_cc',
        accountId: 'acct_hdfc_4821',
        flow: FlowType.spend,
        amountPaise: 500000, // ₹5,000 bank debit for card bill
        isDebit: true,
        paymentMethod: PaymentMethod.netBanking,
        category: 'General Spend',
        payee: 'HDFC Card',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 16, 12, 0).toUtc(),
      );
      final tCardRepay = FinancialTransaction(
        id: 'tx_card_rep',
        fingerprint: 'fp_card_rep',
        accountId: 'acct_card_hdfc_9999',
        flow: FlowType.repayment,
        amountPaise: 500000, // Matches bank debit within 48h!
        isDebit: false,
        paymentMethod: PaymentMethod.netBanking,
        category: 'Card Repayments',
        payee: 'Payment Received',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 16, 13, 0).toUtc(),
      );

      final snap = LedgerIsolateResolver.resolveSync(
        LedgerResolutionRequest(
          accounts: [hdfcNumbered, hdfcUnidentified, hdfcCard],
          observations: [obsMorning, obsEvening, obsUnidentified],
          transactions: [tAfter1, tAfter1DupUtr, tBankCardPay, tCardRepay],
          statements: const [],
          commitments: const [],
          payeeRules: const [],
          asOfUtc: tz.TZDateTime(ist, 2026, 12, 16, 15, 0).toUtc(),
          timeZoneName: 'Asia/Kolkata',
          weeklyLimitPaise: 500000,
          weeklyCategories: const {},
          insightsYear: 2026,
          insightsMonth: 12,
          revision: 1,
        ),
      );

      // 45,000 - 1,000 (deduped) - 5,000 (linked card repayment once) = 39,000
      expect(snap.bankBalanceResult.combinedBalancePaise, 3900000);
      expect(snap.bankBalanceResult.perAccount.length, 1);
    });
  });

  group('Credit Card Outstanding & Deductions Liability Rules', () {
    test('Tier 1: Limit estimated from Avl + Outstanding, cycle statement vs current-cycle available credit', () {
      const card = AccountRecord(
        id: 'cc1',
        name: 'SBI Prime',
        institution: 'SBI',
        last4: '5544',
        kind: AccountKind.creditCard,
        statementCloseDay: 19,
      );

      final asOf = tz.TZDateTime(ist, 2026, 12, 16, 12, 0);

      // Prior cycle statement (Nov 19): ₹10,000; EMI offer ignored because normal statement exists
      final normalStmt = CardStatement(
        id: 'st_norm',
        cardAccountId: 'cc1',
        cycleStart: tz.TZDateTime(ist, 2026, 10, 20).toUtc(),
        cycleClose: tz.TZDateTime(ist, 2026, 11, 19).toUtc(),
        dueDate: tz.TZDateTime(ist, 2026, 12, 7).toUtc(),
        statementBalancePaise: 1000000, // ₹10,000
        minimumDuePaise: 50000,
        isEmiOffer: false,
      );
      final emiStmt = CardStatement(
        id: 'st_emi',
        cardAccountId: 'cc1',
        cycleStart: tz.TZDateTime(ist, 2026, 11, 1).toUtc(),
        cycleClose: tz.TZDateTime(ist, 2026, 11, 25).toUtc(),
        dueDate: tz.TZDateTime(ist, 2026, 12, 10).toUtc(),
        statementBalancePaise: 2500000,
        minimumDuePaise: 100000,
        isEmiOffer: true,
      );

      // SMS observations: Avl Credit ₹85,000 + Reported Outstanding ₹15,000 => Limit = ₹1,00,000
      final availObs = BalanceObservation(
        id: 'obs_avail',
        accountId: 'cc1',
        observedAt: tz.TZDateTime(ist, 2026, 12, 10, 10, 0).toUtc(), // In current cycle (>= Nov 20)
        balancePaise: 0,
        availableCreditPaise: 8500000,
      );
      final outObs = BalanceObservation(
        id: 'obs_out',
        accountId: 'cc1',
        observedAt: tz.TZDateTime(ist, 2026, 12, 10, 10, 0).toUtc(),
        balancePaise: 0,
        reportedOutstandingPaise: 1500000,
      );

      // Subsequent charge ₹3,000 + refund ₹500 + repayment ₹2,000 after Dec 10
      final txns = [
        FinancialTransaction(
          id: 'c_spend',
          fingerprint: 'cf1',
          accountId: 'cc1',
          flow: FlowType.spend,
          amountPaise: 300000,
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Shopping',
          payee: 'Amazon',
          effectiveAt: tz.TZDateTime(ist, 2026, 12, 11, 12, 0).toUtc(),
        ),
        FinancialTransaction(
          id: 'c_refund',
          fingerprint: 'cf2',
          accountId: 'cc1',
          flow: FlowType.income,
          amountPaise: 50000,
          isDebit: false,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Income',
          payee: 'Amazon Refund',
          effectiveAt: tz.TZDateTime(ist, 2026, 12, 12, 12, 0).toUtc(),
        ),
        FinancialTransaction(
          id: 'c_repay',
          fingerprint: 'cf3',
          accountId: 'cc1',
          flow: FlowType.repayment,
          amountPaise: 200000,
          isDebit: false,
          paymentMethod: PaymentMethod.netBanking,
          category: 'Card Repayments',
          payee: 'SBI Card Payment',
          effectiveAt: tz.TZDateTime(ist, 2026, 12, 13, 12, 0).toUtc(),
        ),
      ];

      final detail = CardBillingSummary.summarize(
        card: card,
        statements: [normalStmt, emiStmt],
        observations: [availObs, outObs],
        transactions: txns,
        asOf: asOf,
      );

      expect(detail.latestStatement?.id, 'st_norm');
      expect(detail.effectiveCreditLimitPaise, 10000000); // ₹1,00,000
      // Avl = 85,000 - 3,000 + 500 + 2,000 = 84,500
      expect(detail.availableCreditPaise, 8450000);
      // Total Outstanding = 1,00,000 - 84,500 = 15,500
      expect(detail.totalOutstandingPaise, 1550000);
      // Deductions Liability: baseline Reported Outstanding (Dec 10) ₹15,000 + 3,000 - 500 - 2,000 = ₹15,500
      expect(detail.deductionsLiabilityPaise, 1550000);
    });

    test('Tier 2 & Tier 3 & Deductions Liability integrated in CommitmentEngine', () {
      final asOf = tz.TZDateTime(ist, 2026, 12, 16, 12, 0);

      // Tier 2: Limit + Avl Credit SMS (no statement/cycle)
      const card2 = AccountRecord(
        id: 'cc2',
        name: 'Axis Ace',
        institution: 'AXIS',
        last4: '2211',
        kind: AccountKind.creditCard,
        creditLimitPaise: 5000000, // ₹50,000
        statementCloseDay: 0,
      );
      final obsAvail2 = BalanceObservation(
        id: 'o2',
        accountId: 'cc2',
        observedAt: tz.TZDateTime(ist, 2026, 12, 14, 9, 0).toUtc(),
        balancePaise: 0,
        availableCreditPaise: 4200000, // ₹42,000
      );
      final spend2 = FinancialTransaction(
        id: 's2',
        fingerprint: 's2',
        accountId: 'cc2',
        flow: FlowType.spend,
        amountPaise: 150000, // ₹1,500
        isDebit: true,
        paymentMethod: PaymentMethod.creditCard,
        category: 'Food',
        payee: 'Zomato',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 15, 9, 0).toUtc(),
      );

      final d2 = CardBillingSummary.summarize(
        card: card2,
        statements: const [],
        observations: [obsAvail2],
        transactions: [spend2],
        asOf: asOf,
      );
      // Adjusted avail = 42,000 - 1,500 = 40,500 => Outstanding = 50,000 - 40,500 = 9,500
      expect(d2.availableCreditPaise, 4050000);
      expect(d2.totalOutstandingPaise, 950000);

      // Tier 3: Only Reported Outstanding SMS exists (no limit, no available credit)
      const card3 = AccountRecord(
        id: 'cc3',
        name: 'Kotak Zen',
        institution: 'KOTAK',
        last4: '3344',
        kind: AccountKind.creditCard,
      );
      final obsOut3 = BalanceObservation(
        id: 'o3',
        accountId: 'cc3',
        observedAt: tz.TZDateTime(ist, 2026, 12, 14, 9, 0).toUtc(),
        balancePaise: 0,
        reportedOutstandingPaise: 800000, // ₹8,000
      );
      final spend3 = FinancialTransaction(
        id: 's3',
        fingerprint: 's3',
        accountId: 'cc3',
        flow: FlowType.spend,
        amountPaise: 200000, // ₹2,000
        isDebit: true,
        paymentMethod: PaymentMethod.creditCard,
        category: 'Travel',
        payee: 'Uber',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 15, 10, 0).toUtc(),
      );
      final d3 = CardBillingSummary.summarize(
        card: card3,
        statements: const [],
        observations: [obsOut3],
        transactions: [spend3],
        asOf: asOf,
      );
      expect(d3.totalOutstandingPaise, 1000000); // ₹10,000
      expect(d3.deductionsLiabilityPaise, 1000000);

      // CommitmentEngine subtracts card3 liability (₹10,000) from bank cash (₹25,000)
      final eval = CommitmentEngine.evaluate(
        combinedBankBalancePaise: 2500000,
        commitments: const [],
        transactions: [spend3],
        asOf: asOf,
        cardDetails: [d3],
      );
      expect(eval.cardLiabilityPaise, 1000000);
      expect(eval.afterCommitmentsPaise, 1500000);
    });

    test('Parser extracts statement, reported outstanding, available credit, and EMI offer flag', () {
      final stmtSms = SmsTransactionParser.parseSms(
        id: 'st1',
        sender: 'VM-ICICIB',
        body:
            'ICICI Credit Card XX9034 Statement Amount is Rs.12,450.00. Minimum Amount Due is Rs.625.00. Available Credit Limit Rs.87,550.00.',
        receivedAt: DateTime.utc(2026, 12, 16, 5, 0),
        knownAccounts: const [],
      );
      expect(stmtSms.discoveredStatement?.statementBalancePaise, 1245000);
      expect(stmtSms.discoveredStatement?.minimumDuePaise, 62500);
      expect(stmtSms.discoveredStatement?.isEmiOffer, isFalse);
      expect(stmtSms.balanceObservation?.availableCreditPaise, 8755000);
      expect(stmtSms.transaction, isNull); // Notice only, no fake spend created

      final outSms = SmsTransactionParser.parseSms(
        id: 'out1',
        sender: 'VM-HDFCBK',
        body:
            'Total Outstanding on HDFC Credit Card XX1234 is Rs.18,200.50 as on 16-12-2026.',
        receivedAt: DateTime.utc(2026, 12, 16, 6, 0),
        knownAccounts: const [],
      );
      expect(outSms.balanceObservation?.reportedOutstandingPaise, 1820050);

      // Debit card excluded from Credit Card grouping
      final debitSms = SmsTransactionParser.parseSms(
        id: 'dc1',
        sender: 'AD-SBIINB',
        body: 'Rs.950.00 debited using SBI Debit Card XX4411 at Petrol Pump. Avl Bal Rs.12,000.00',
        receivedAt: DateTime.utc(2026, 12, 16, 7, 0),
        knownAccounts: const [],
      );
      expect(debitSms.discoveredAccount?.kind, AccountKind.bank);
      expect(debitSms.transaction?.paymentMethod, PaymentMethod.debitCard);
      expect(debitSms.balanceObservation?.balancePaise, 1200000);
    });
  });

  group('Multi-Bank, CC Unbilled Method A/B, and Widget Privacy Rules', () {
    test('Sorts bank accounts alphabetically, tracks Since Previous Report, and respects manual override timestamp', () {
      final t10Dec = tz.TZDateTime(ist, 2026, 12, 10, 9, 0).toUtc();
      final t15Dec = tz.TZDateTime(ist, 2026, 12, 15, 9, 0).toUtc();
      final t16Dec = tz.TZDateTime(ist, 2026, 12, 16, 9, 0).toUtc();

      final hdfc99 = AccountRecord(
        id: 'b_hdfc_9999',
        name: 'HDFC 9999',
        institution: 'HDFC',
        last4: '9999',
        kind: AccountKind.bank,
        // Manual override OLDER than t15Dec SMS -> SMS wins
        manualBalancePaise: 100000,
        manualBalanceUpdatedAt: t10Dec,
      );
      final hdfc12 = AccountRecord(
        id: 'b_hdfc_1234',
        name: 'HDFC 1234',
        institution: 'HDFC',
        last4: '1234',
        kind: AccountKind.bank,
        // Manual override NEWER than t15Dec SMS -> Manual wins!
        manualBalancePaise: 900000,
        manualBalanceUpdatedAt: t16Dec,
      );
      const axis01 = AccountRecord(
        id: 'b_axis_0001',
        name: 'Axis 0001',
        institution: 'AXIS',
        last4: '0001',
        kind: AccountKind.bank,
      );

      final res = BankBalances.compute(
        accounts: [hdfc99, hdfc12, axis01],
        observations: [
          BalanceObservation(
            id: 'obs_h99_1',
            accountId: 'b_hdfc_9999',
            observedAt: t10Dec,
            balancePaise: 200000,
          ),
          BalanceObservation(
            id: 'obs_h99_2',
            accountId: 'b_hdfc_9999',
            observedAt: t15Dec,
            balancePaise: 350000,
          ),
          BalanceObservation(
            id: 'obs_h12_1',
            accountId: 'b_hdfc_1234',
            observedAt: t15Dec,
            balancePaise: 500000,
          ),
          BalanceObservation(
            id: 'obs_ax_1',
            accountId: 'b_axis_0001',
            observedAt: t15Dec,
            balancePaise: 150000,
          ),
        ],
        transactions: const [],
        location: ist,
      );

      // Sorted alphabetically: AXIS 0001, HDFC 1234, HDFC 9999
      expect(
        res.perAccount.map((s) => s.account.id).toList(),
        ['b_axis_0001', 'b_hdfc_1234', 'b_hdfc_9999'],
      );
      // HDFC 9999 delta = 350,000 - 200,000 = +150,000
      expect(res.perAccount[2].balancePaise, 350000);
      expect(res.perAccount[2].changeSincePreviousReportPaise, 150000);
      // HDFC 1234 uses newer manual 900,000
      expect(res.perAccount[1].balancePaise, 900000);
      expect(res.perAccount[1].usedNewerManualOverride, isTrue);
      // Combined = 150,000 + 900,000 + 350,000 = 1,400,000
      expect(res.combinedBalancePaise, 1400000);
    });

    test('CC Unbilled Method A (statement cutoff or configured close day, skips unconfigured) vs Method B (cycle spend)', () {
      final asOf = tz.TZDateTime(ist, 2026, 12, 16, 18, 0);

      // Card A: Statement notice issued 10 Dec 12:00
      const cardA = AccountRecord(
        id: 'cc_a',
        name: 'HDFC Regalia',
        institution: 'HDFC',
        last4: '1111',
        kind: AccountKind.creditCard,
        statementCloseDay: 10,
      );
      final stmtA = CardStatement(
        id: 'stmt_a',
        cardAccountId: 'cc_a',
        cycleStart: tz.TZDateTime(ist, 2026, 11, 11).toUtc(),
        cycleClose: tz.TZDateTime(ist, 2026, 12, 10, 12, 0).toUtc(),
        dueDate: tz.TZDateTime(ist, 2026, 12, 28).toUtc(),
        statementBalancePaise: 500000,
        minimumDuePaise: 25000,
      );
      final txnBeforeStmt = FinancialTransaction(
        id: 't_before',
        fingerprint: 't_before',
        accountId: 'cc_a',
        flow: FlowType.spend,
        amountPaise: 200000,
        isDebit: true,
        paymentMethod: PaymentMethod.creditCard,
        category: 'Food',
        payee: 'Old Dinner',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 10, 11, 0).toUtc(),
      );
      final txnAfterStmt = FinancialTransaction(
        id: 't_after',
        fingerprint: 't_after',
        accountId: 'cc_a',
        flow: FlowType.spend,
        amountPaise: 120000,
        isDebit: true,
        paymentMethod: PaymentMethod.creditCard,
        category: 'Shopping',
        payee: 'New Order',
        refundAdjustmentPaise: 20000,
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 11, 14, 0).toUtc(),
      );

      final dA = CardBillingSummary.summarize(
        card: cardA,
        statements: [stmtA],
        observations: const [],
        transactions: [txnBeforeStmt, txnAfterStmt],
        asOf: asOf,
      );
      // Method A strictly after statement notice (10 Dec 12:00) -> 120,000 - 20,000 = 100,000
      expect(dA.statementAnchoredUnbilledPaise, 100000);
      // Method B current cycle (11 Dec -> 10 Jan) -> 100,000
      expect(dA.unbilledChargesPaise, 100000);

      // Card B: No statement, no configured close day (statementCloseDay == 0)
      const cardB = AccountRecord(
        id: 'cc_b',
        name: 'SBI SimplyClick',
        institution: 'SBI',
        last4: '2222',
        kind: AccountKind.creditCard,
        statementCloseDay: 0,
      );
      final txnB = FinancialTransaction(
        id: 't_b',
        fingerprint: 't_b',
        accountId: 'cc_b',
        flow: FlowType.spend,
        amountPaise: 85000,
        isDebit: true,
        paymentMethod: PaymentMethod.creditCard,
        category: 'General Spend',
        payee: 'Bookstore',
        effectiveAt: tz.TZDateTime(ist, 2026, 12, 14, 15, 0).toUtc(),
      );
      final dB = CardBillingSummary.summarize(
        card: cardB,
        statements: const [],
        observations: const [],
        transactions: [txnB],
        asOf: asOf,
      );
      // Method A skips card cleanly (null) instead of falsely returning ₹0
      expect(dB.statementAnchoredUnbilledPaise, isNull);
      // Method B falls back to 19th cycle and sums ₹850
      expect(dB.unbilledChargesPaise, 85000);
    });

    test('Widget Card Summary, Card Payday fallback, and hidden-card / privacy exclusion', () {
      final now = tz.TZDateTime(ist, 2026, 12, 16, 14, 0);
      const hiddenCard = AccountRecord(
        id: 'cc_hidden',
        name: 'Hidden HDFC',
        institution: 'HDFC',
        last4: '1111',
        kind: AccountKind.creditCard,
        isIncluded: false,
      );
      const visibleCard = AccountRecord(
        id: 'cc_vis',
        name: 'Visible ICICI',
        institution: 'ICICI',
        last4: '4444',
        kind: AccountKind.creditCard,
        statementCloseDay: 19,
        isIncluded: true,
      );

      final snapWithOneVisible = LedgerIsolateResolver.resolveSync(
        LedgerResolutionRequest(
          accounts: const [hiddenCard, visibleCard],
          observations: const [],
          transactions: [
            FinancialTransaction(
              id: 'th',
              fingerprint: 'th',
              accountId: 'cc_hidden',
              flow: FlowType.spend,
              amountPaise: 900000,
              isDebit: true,
              paymentMethod: PaymentMethod.creditCard,
              category: 'Shopping',
              payee: 'Hidden Spend',
              effectiveAt: now.toUtc(),
            ),
            FinancialTransaction(
              id: 'tv',
              fingerprint: 'tv',
              accountId: 'cc_vis',
              flow: FlowType.spend,
              amountPaise: 150000,
              isDebit: true,
              paymentMethod: PaymentMethod.creditCard,
              category: 'Food',
              payee: 'Visible Spend',
              effectiveAt: now.toUtc(),
            ),
          ],
          statements: const [],
          commitments: const [],
          payeeRules: const [],
          asOfUtc: now.toUtc(),
          timeZoneName: 'Asia/Kolkata',
          weeklyLimitPaise: 500000,
          weeklyCategories: const {},
          insightsYear: 2026,
          insightsMonth: 12,
          revision: 1,
        ),
      );

      // Card Summary skips hiddenCard and sums only visibleCard (₹1,500)
      final summaryPayload = WidgetStateLoader.buildPayload(
        widgetId: 10,
        snapshot: snapWithOneVisible,
        accounts: const [hiddenCard, visibleCard],
        transactions: snapWithOneVisible.resolvedTransactions,
        now: now,
        isMasked: false,
        themeMode: 'dark',
        mode: MoneyWidgetMode.cardSummary,
      );
      expect(summaryPayload.visibleCardsCount, 1);
      expect(summaryPayload.unbilledCardSpendPaise, 150000);
      expect(summaryPayload.totalCardOutstandingPaise, 150000);
      expect(summaryPayload.isEmptyCardState, isFalse);

      // Card Payday skips hiddenCard and falls back to first remaining visible card
      final paydayPayload = WidgetStateLoader.buildPayload(
        widgetId: 11,
        snapshot: snapWithOneVisible,
        accounts: const [hiddenCard, visibleCard],
        transactions: snapWithOneVisible.resolvedTransactions,
        now: now,
        isMasked: false,
        themeMode: 'dark',
        mode: MoneyWidgetMode.cardPayday,
        selectedCardAccountId: 'cc_hidden',
      );
      expect(paydayPayload.scopeLabel, 'Visible ICICI ••4444');
      expect(paydayPayload.unbilledCardSpendPaise, 150000);

      // If all cards hidden -> empty fallback state
      final emptySummary = WidgetStateLoader.buildPayload(
        widgetId: 12,
        snapshot: snapWithOneVisible,
        accounts: const [hiddenCard],
        transactions: snapWithOneVisible.resolvedTransactions,
        now: now,
        isMasked: false,
        themeMode: 'dark',
        mode: MoneyWidgetMode.cardSummary,
      );
      expect(emptySummary.isEmptyCardState, isTrue);
      expect(emptySummary.toNativeJson()['remainingDisplay'], 'No Cards / Set Up');

      // Widget hidden in settings masks amounts cleanly
      final maskedWidget = WidgetStateLoader.buildPayload(
        widgetId: 13,
        snapshot: snapWithOneVisible,
        accounts: const [hiddenCard, visibleCard],
        transactions: snapWithOneVisible.resolvedTransactions,
        now: now,
        isMasked: true,
        isPinLocked: false,
        themeMode: 'dark',
        mode: MoneyWidgetMode.cardSummary,
      );
      final maskedJson = maskedWidget.toNativeJson();
      expect(maskedJson['isMasked'], isTrue);
      expect(maskedJson['totalOutstandingDisplay'], '••••');
      expect(maskedJson['remainingDisplay'], 'Amounts Hidden In Widgets');
    });

    test('Left For Month subtracts EMIs + Loans + One-Time + CC Outstanding without leaking Salary, and Monthly EMIs roll to next month', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);

      await store.setPreference('monthlySalaryPaise', '12000000'); // ₹1,20,000 private
      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'cc_vis',
          name: 'HDFC Regalia',
          institution: 'HDFC',
          last4: '4321',
          kind: AccountKind.creditCard,
          statementCloseDay: 19,
        ),
      );
      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'cc_hid',
          name: 'Hidden Card',
          institution: 'SBI',
          last4: '9999',
          kind: AccountKind.creditCard,
          isIncluded: false,
        ),
      );

      // Visible CC spend ₹12,000 + hidden CC spend ₹5,000 + EMI bank debit ₹15,000
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'tx_cc1',
          fingerprint: 'tx_cc1',
          accountId: 'cc_vis',
          flow: FlowType.spend,
          amountPaise: 1200000,
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Shopping',
          payee: 'Apple Store',
          effectiveAt: DateTime.utc(2026, 12, 15, 10, 0),
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'tx_cc_hid',
          fingerprint: 'tx_cc_hid',
          accountId: 'cc_hid',
          flow: FlowType.spend,
          amountPaise: 500000,
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Food',
          payee: 'Secret Hidden',
          effectiveAt: DateTime.utc(2026, 12, 15, 11, 0),
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'tx_emi_paid',
          fingerprint: 'tx_emi_paid',
          accountId: 'b_hdfc',
          flow: FlowType.spend,
          amountPaise: 1500000,
          isDebit: true,
          paymentMethod: PaymentMethod.netBanking,
          category: 'Loan & EMI',
          payee: 'Personal Loan Debit',
          effectiveAt: DateTime.utc(2026, 12, 16, 9, 0),
        ),
      );

      final personalLoan = CommitmentItem(
        id: 'comm_pl',
        title: 'Personal Loan EMI',
        amountPaise: 1500000, // ₹15,000
        dueAt: DateTime.utc(2026, 12, 10, 12, 0),
        category: 'Loan & EMI',
        frequency: CommitmentFrequency.monthly,
      );
      final carLoan = CommitmentItem(
        id: 'comm_car',
        title: 'Car Loan EMI',
        amountPaise: 1800000, // ₹18,000
        dueAt: DateTime.utc(2026, 12, 20, 12, 0),
        category: 'Loan & EMI',
        frequency: CommitmentFrequency.monthly,
      );
      final vendorOnce = CommitmentItem(
        id: 'comm_vendor',
        title: 'Vendor Inventory',
        amountPaise: 1400000, // ₹14,000
        dueAt: DateTime.utc(2026, 12, 18, 12, 0),
        category: 'Vendor & Inventory',
        frequency: CommitmentFrequency.once,
      );

      await store.saveCommitment(personalLoan);
      await store.saveCommitment(carLoan);
      await store.saveCommitment(vendorOnce);

      final snap = await store.resolveLedger(
        insightsYear: 2026,
        insightsMonth: 12,
        useIsolate: false,
      );

      // Left For Month = 1,20,000 - (15,000 + 18,000 + 14,000 + 12,000) = ₹61,000
      expect(snap.commitmentEvaluation.leftForMonthPaise, 6100000);

      final widgetPayload = WidgetStateLoader.buildPayload(
        widgetId: 20,
        snapshot: snap,
        accounts: await store.getAccounts(),
        transactions: snap.resolvedTransactions,
        now: tz.TZDateTime(ist, 2026, 12, 16, 16, 0),
        isMasked: false,
        themeMode: 'dark',
        mode: MoneyWidgetMode.leftForMonth,
      );
      final widgetJson = jsonEncode(widgetPayload.toNativeJson());
      expect(widgetPayload.toNativeJson()['leftForMonthDisplay'], '₹61,000');
      // Salary must NEVER appear anywhere in widget payload
      expect(widgetJson.contains('120000'), isFalse);
      expect(widgetJson.contains('1,20,000'), isFalse);

      // SQL CC Activity excludes hidden card & non-CC bank txns
      final ccTxns = await db.queryCreditCardActivity(visibleCardIds: const ['cc_vis']);
      expect(ccTxns.map((t) => t.id).toList(), ['tx_cc1']);
      final ccSum = await db.queryCreditCardActivitySpendPaise(
        visibleCardIds: const ['cc_vis'],
      );
      expect(ccSum, 1200000);

      // Matching Monthly EMI rolls cleanly to January 2027
      await store.matchAndRollCommitment(
        item: personalLoan,
        transactionId: 'tx_emi_paid',
      );
      final allComms = await db.select(db.commitments).get();
      expect(allComms.length, 4); // pl (matched Dec) + rolled pl (Jan) + car + vendor
      final rolled = allComms.firstWhere((c) => c.dueAt.toUtc().month == 1);
      expect(rolled.title, 'Personal Loan EMI');
      expect(rolled.matchedTransactionId, isNull);
      expect(rolled.frequency, CommitmentFrequency.monthly.storageKey);
    });

    test('Widget Set (1 Money, 2 Card Bill, 3 Today) populates PDF fields accurately', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 6, 12, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);

      await store.setPreference(
        'nextPaydayAt',
        DateTime.utc(2027, 1, 1, 0, 0).toIso8601String(),
      );
      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'b_hdfc',
          name: 'HDFC Bank',
          institution: 'HDFC',
          last4: '1234',
          kind: AccountKind.bank,
        ),
      );
      await store.addBalanceObservation(
        BalanceObservation(
          id: 'obs_b1',
          accountId: 'b_hdfc',
          observedAt: DateTime.utc(2026, 12, 6, 8, 0),
          balancePaise: 3245000, // ₹32,450
        ),
      );
      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'cc_4821',
          name: 'HDFC Card',
          institution: 'HDFC',
          last4: '4821',
          kind: AccountKind.creditCard,
          creditLimitPaise: 10000000,
          statementCloseDay: 19,
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'tx_c1',
          fingerprint: 'tx_c1',
          accountId: 'cc_4821',
          flow: FlowType.spend,
          amountPaise: 1460000, // ₹14,600 unbilled
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Shopping',
          payee: 'Merchant',
          effectiveAt: DateTime.utc(2026, 12, 5, 10, 0),
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'tx_today',
          fingerprint: 'tx_today',
          accountId: 'b_hdfc',
          flow: FlowType.spend,
          amountPaise: 200000, // ₹2,000 today (over daily pace!)
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'Food',
          payee: 'Dinner',
          effectiveAt: DateTime.utc(2026, 12, 6, 11, 0),
        ),
      );

      final snap = await store.resolveLedger(
        insightsYear: 2026,
        insightsMonth: 12,
        useIsolate: false,
      );
      final accts = await store.getAccounts();
      final nowIst = tz.TZDateTime(ist, 2026, 12, 6, 17, 30);

      final moneyPayload = WidgetStateLoader.buildPayload(
        widgetId: 1,
        snapshot: snap,
        accounts: accts,
        transactions: snap.resolvedTransactions,
        now: nowIst,
        isMasked: false,
        themeMode: 'dark',
        mode: MoneyWidgetMode.summary,
        monthlyLimitPaise: 3000000,
      );
      final moneyJson = moneyPayload.toNativeJson();
      expect(moneyJson['todayStatusPill'], 'Over Today');
      expect(moneyJson['isOverToday'], isTrue);
      expect(moneyJson['freeAfterBillsDisplay'], '₹15,850');
      expect(moneyJson['spentSinceBillDisplay'], '−₹14,600');
      expect(moneyJson['salaryDateLabel'], '1 Jan');
      expect(moneyJson['billCloseDateLabel'], '19 Dec');

      final cardPayload = WidgetStateLoader.buildPayload(
        widgetId: 2,
        snapshot: snap,
        accounts: accts,
        transactions: snap.resolvedTransactions,
        now: nowIst,
        isMasked: false,
        themeMode: 'dark',
        mode: MoneyWidgetMode.cardPayday,
        monthlyLimitPaise: 2000000,
      );
      final cardJson = cardPayload.toNativeJson();
      expect(cardJson['cardScopeShort'], 'Card ••4821');
      expect(cardJson['unbilledDisplay'], '−₹14,600');
      expect(cardJson['totalOutstandingDisplay'], '−₹14,600');
      expect(cardJson['cardPlanLeftDisplay'], '₹85,400 Left');
    });

    test('Offline Vendor seed normalizes merchants, distinguishes EMI reminder/offer/debit, and detects recurring bills + due alerts', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);

      await store.ensureVendorSeeded();
      final count = await db.countVendors();
      expect(count, greaterThan(500));

      final mcdResults = await db.searchVendors(query: "McDonald's");
      expect(mcdResults.any((v) => v.category == 'Food & Dining'), isTrue);

      // Parse SMS types: EMI offer (ignored), AutoPay scheduled (reminder), EMI debited (actual spend)
      final emiOfferSms = SmsTransactionParser.parseSms(
        id: 'eo1',
        sender: 'VM-HDFCBK',
        body: 'Convert your Rs.25,000 purchase on HDFC Credit Card XX4821 to EMI offer at 14% APR.',
        receivedAt: DateTime.utc(2026, 12, 15, 10, 0),
        knownAccounts: const [],
      );
      expect(emiOfferSms.transaction, isNull);

      final autoPaySched = SmsTransactionParser.parseSms(
        id: 'ap1',
        sender: 'VM-HDFCBK',
        body: 'Your AutoPay mandate for Rs.649.00 to NETFLIX is scheduled on 18-12-2026 from HDFC Bank A/c XX4821.',
        receivedAt: DateTime.utc(2026, 12, 16, 9, 0),
        knownAccounts: const [],
      );
      expect(autoPaySched.transaction, isNull);
      expect(autoPaySched.discoveredReminder?.amountPaise, 64900);

      await store.ingestParsedResults([autoPaySched]);

      // Recurring historical EMI (7 Nov & 7 Dec ₹42,889) -> predicts 7 Jan + normalizes merchant
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'emi_nov',
          fingerprint: 'emi_nov',
          accountId: 'b_hdfc',
          flow: FlowType.spend,
          amountPaise: 4288900,
          isDebit: true,
          paymentMethod: PaymentMethod.netBanking,
          category: 'General Spend',
          payee: 'BAJAJ HOUSING FINANCE',
          effectiveAt: DateTime.utc(2026, 11, 7, 9, 0),
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'emi_dec',
          fingerprint: 'emi_dec',
          accountId: 'b_hdfc',
          flow: FlowType.spend,
          amountPaise: 4288900,
          isDebit: true,
          paymentMethod: PaymentMethod.netBanking,
          category: 'General Spend',
          payee: 'BAJAJ HOUSING FINANCE',
          effectiveAt: DateTime.utc(2026, 12, 7, 9, 0),
        ),
      );
      // Manual edit on another payment MUST be preserved over vendor catalog!
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'manual_spot',
          fingerprint: 'manual_spot',
          accountId: 'b_hdfc',
          flow: FlowType.spend,
          amountPaise: 11900,
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'Gifts',
          payee: 'SPOTIFYINDIA',
          effectiveAt: DateTime.utc(2026, 12, 16, 8, 0),
          hasExplicitUserChoice: true,
        ),
      );

      final snap = await store.resolveLedger(
        insightsYear: 2026,
        insightsMonth: 12,
        useIsolate: false,
      );

      // Normalized auto-categorization vs explicit choice preservation
      final emiDec =
          snap.resolvedTransactions.firstWhere((t) => t.id == 'emi_dec');
      expect(emiDec.payee, 'Bajaj Housing Finance');
      expect(emiDec.category, 'Loan & EMI');

      final manualSpot =
          snap.resolvedTransactions.firstWhere((t) => t.id == 'manual_spot');
      expect(manualSpot.payee, 'SPOTIFYINDIA');
      expect(manualSpot.category, 'Gifts');

      // Recurring detector forecasts 7 Jan ₹42,889 Loan & EMI
      final emiForecast = snap.recurringForecasts.firstWhere(
        (f) => f.vendorKey == VendorIntelligence.normalizeKey('Bajaj Housing Finance'),
      );
      expect(emiForecast.estimatedPaise, 4288900);
      expect(emiForecast.expectedDueAt.month, 1);
      expect(emiForecast.expectedDueAt.day, 7);

      // Due reminders within 3 days includes scheduled Netflix AutoPay on 18 Dec
      final dueSoon = BillReminderService.findDueCandidates(
        snapshot: snap,
        now: tz.TZDateTime(ist, 2026, 12, 16, 15, 0),
      );
      expect(dueSoon.any((c) => c.amountPaise == 64900), isTrue);
    });

    test('NotificationAlertEngine builds Spend, ephemeral OTP (10m), Limit, Bill, Income & Summary cards', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 17, 10, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);
      final nowIst = tz.TZDateTime(ist, 2026, 12, 17, 13, 16);

      // Ephemeral OTP extraction works without creating any ledger transaction.
      const otpBody = 'HDFC Bank: Your OTP is 482910 for card XX4821. Never share it with anyone.';
      final otp = NotificationAlertEngine.extractEphemeralOtp(
        sender: 'VM-HDFCBK',
        body: otpBody,
        receivedAt: nowIst.toUtc(),
      );
      expect(otp, isNotNull);
      expect(otp!.bankName, 'HDFC');
      expect(otp.code, '482910');
      expect(
        SmsTransactionParser.parseSms(
          id: 'otp_1',
          sender: 'VM-HDFCBK',
          body: otpBody,
          receivedAt: nowIst.toUtc(),
          knownAccounts: const [],
        ).transaction,
        isNull,
      );

      final otpCard = NotificationAlertEngine.buildOtpAlert(otp);
      expect(otpCard.channel, AlertChannel.otp);
      expect(otpCard.timeoutMs, 600000);
      expect(otpCard.actions.first.label, 'Copy Code');
      expect(otpCard.actions.first.isPrimaryMint, isTrue);

      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'cc_4821',
          name: 'HDFC Regalia',
          institution: 'HDFC',
          last4: '4821',
          kind: AccountKind.creditCard,
          creditLimitPaise: 10000000,
          statementCloseDay: 19,
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'sp_swiggy',
          fingerprint: 'sp_swiggy',
          accountId: 'cc_4821',
          flow: FlowType.spend,
          amountPaise: 42000,
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Food & Dining',
          payee: 'Swiggy',
          effectiveAt: DateTime.utc(2026, 12, 17, 7, 30),
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'sp_cap',
          fingerprint: 'sp_cap',
          accountId: 'cc_4821',
          flow: FlowType.spend,
          amountPaise: 2400000,
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Shopping',
          payee: 'Electronics',
          effectiveAt: DateTime.utc(2026, 12, 10, 7, 30),
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'inc_sal',
          fingerprint: 'inc_sal',
          accountId: 'bank_1',
          flow: FlowType.income,
          amountPaise: 8500000,
          isDebit: false,
          paymentMethod: PaymentMethod.netBanking,
          category: 'Salary',
          payee: 'Salary',
          effectiveAt: DateTime.utc(2026, 12, 16, 6, 0),
        ),
      );

      final snap = await store.resolveLedger(
        insightsYear: 2026,
        insightsMonth: 12,
        useIsolate: false,
      );

      final spendTxn =
          snap.resolvedTransactions.firstWhere((t) => t.id == 'sp_swiggy');
      final spendCard = NotificationAlertEngine.buildSpendAlert(
        txn: spendTxn,
        snapshot: snap,
        accounts: [for (final d in snap.cardDetails) d.card],
        monthlyCapPaise: 3000000,
        now: nowIst,
      );
      expect(spendCard.titleMarkup, contains('Spent At Swiggy'));
      expect(spendCard.actions.map((a) => a.label), ['Not A Spend', 'Change Category']);

      final limitCard = NotificationAlertEngine.buildLimitAlert(
        snapshot: snap,
        monthlyLimitPaise: 3000000,
        now: nowIst,
      );
      expect(limitCard?.titleMarkup, contains('% Of Monthly Cap Used'));

      final billCards = NotificationAlertEngine.buildBillAlerts(
        snapshot: snap,
        now: nowIst,
      );
      expect(
        billCards.any((b) => b.titleMarkup == 'Card Bill Generates In 2 Days'),
        isTrue,
      );

      final incTxn =
          snap.resolvedTransactions.firstWhere((t) => t.id == 'inc_sal');
      final incCard = NotificationAlertEngine.buildIncomeAlert(
        txn: incTxn,
        snapshot: snap,
        now: nowIst,
      );
      expect(incCard.titleMarkup, contains('<mint>+₹85,000</mint> Salary Credited'));
    });
  });
}
