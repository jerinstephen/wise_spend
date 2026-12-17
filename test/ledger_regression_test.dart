import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:wise_spend/core/time_utils.dart';
import 'package:wise_spend/domain/engines/bank_balances.dart';
import 'package:wise_spend/domain/engines/card_billing_summary.dart';
import 'package:wise_spend/domain/engines/ledger_isolate_resolver.dart';
import 'package:wise_spend/domain/models/financial_models.dart';

void main() {
  setUpAll(WorkbenchTime.ensureInitialized);
  final now = DateTime.utc(2026, 12, 16, 10);
  final prior = now.subtract(const Duration(days: 1));
  const bank = AccountRecord(
    id: 'bank',
    name: 'Bank',
    institution: 'Axis',
    last4: '1212',
    kind: AccountKind.bank,
  );
  const card = AccountRecord(
    id: 'card',
    name: 'Card',
    institution: 'HDFC',
    last4: '4321',
    kind: AccountKind.creditCard,
  );
  final debit = FinancialTransaction(
    id: 'debit',
    fingerprint: 'd',
    accountId: bank.id,
    flow: FlowType.spend,
    amountPaise: 200000,
    isDebit: true,
    paymentMethod: PaymentMethod.upi,
    category: 'Food',
    payee: 'Grocer',
    effectiveAt: now,
  );
  FinancialTransaction payment(String id) => FinancialTransaction(
    id: id,
    fingerprint: id,
    accountId: card.id,
    flow: FlowType.repayment,
    amountPaise: 200000,
    isDebit: false,
    paymentMethod: PaymentMethod.netBanking,
    category: 'Card Repayments',
    payee: 'Payment',
    effectiveAt: now,
  );

  List<FinancialTransaction> resolve(List<FinancialTransaction> rows) =>
      LedgerIsolateResolver.resolveSync(
        LedgerResolutionRequest(
          accounts: [bank, card],
          observations: const [],
          transactions: rows,
          statements: const [],
          commitments: const [],
          payeeRules: const [],
          asOfUtc: now,
          timeZoneName: 'Asia/Kolkata',
          weeklyLimitPaise: 500000,
          weeklyCategories: const {},
          insightsYear: 2026,
          insightsMonth: 12,
          revision: 1,
        ),
      ).resolvedTransactions;

  test(
    'Equal amounts cannot override groceries or explicit classifications',
    () {
      for (final row in [
        debit,
        debit.copyWith(payee: 'HDFC Card', hasExplicitUserChoice: true),
        debit.copyWith(
          payee: 'HDFC Card',
          effectiveAt: now.subtract(const Duration(hours: 48, minutes: 1)),
        ),
      ]) {
        final result = resolve([row, payment('p')]);
        expect(result.singleWhere((t) => t.id == 'debit').flow, FlowType.spend);
        expect(result.any((t) => t.isDuplicate), isFalse);
      }
    },
  );

  test('Only one card credit can consume a bank debit', () {
    final result = resolve([
      debit.copyWith(payee: 'HDFC Card'),
      payment('p1'),
      payment('p2'),
    ]);
    expect(result.where((t) => t.isDuplicate), hasLength(1));
    expect(result.singleWhere((t) => t.id == 'debit').linkedAccountId, card.id);
  });

  test('Matching references link a debit even without issuer text', () {
    final result = resolve([
      debit.copyWith(referenceNumber: '123456'),
      payment('p').copyWith(referenceNumber: '123456'),
    ]);
    expect(result.singleWhere((t) => t.id == 'p').duplicateOfId, debit.id);
  });

  test('Manual balance only applies movements after entry', () {
    final result = BankBalances.compute(
      accounts: [
        bank.copyWith(
          manualBalancePaise: 1000000,
          manualBalanceUpdatedAt: prior,
        ),
      ],
      observations: const [],
      transactions: [
        debit,
        debit.copyWith(effectiveAt: prior),
      ],
    );
    expect(result.combinedBalancePaise, 800000);
    expect(result.perAccount.single.appliedMovementsCount, 1);
  });

  final available = BalanceObservation(
    id: 'a',
    accountId: card.id,
    observedAt: prior,
    balancePaise: 0,
    availableCreditPaise: 100000,
  );
  test('Over-limit purchases retain full debt', () {
    final result = CardBillingSummary.summarize(
      card: card.copyWith(creditLimitPaise: 5000000),
      statements: const [],
      observations: [available],
      transactions: [
        debit.copyWith(
          accountId: card.id,
          paymentMethod: PaymentMethod.creditCard,
        ),
      ],
      asOf: tz.TZDateTime.from(now, WorkbenchTime.istLocation()),
    );
    expect(result.availableCreditPaise, 0);
    expect(result.totalOutstandingPaise, 5100000);
  });

  test('Different reporting dates cannot establish a credit limit', () {
    final result = CardBillingSummary.summarize(
      card: card,
      statements: const [],
      observations: [
        available,
        BalanceObservation(
          id: 'o',
          accountId: card.id,
          observedAt: now,
          balancePaise: 0,
          reportedOutstandingPaise: 300000,
        ),
      ],
      transactions: const [],
      asOf: tz.TZDateTime.from(now, WorkbenchTime.istLocation()),
    );
    expect(result.effectiveCreditLimitPaise, isNull);
    expect(result.totalOutstandingPaise, 300000);
  });
}
