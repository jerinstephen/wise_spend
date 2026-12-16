import 'dart:isolate';
import '../../core/time_utils.dart';
import '../engines/bank_balances.dart';
import '../engines/card_accounts.dart';
import '../engines/card_billing_summary.dart';
import '../engines/commitment_engine.dart';
import '../engines/spending_ledger.dart';
import '../models/financial_models.dart';

class LedgerResolutionRequest {
  const LedgerResolutionRequest({
    required this.accounts,
    required this.observations,
    required this.transactions,
    required this.statements,
    required this.commitments,
    required this.payeeRules,
    required this.asOfUtc,
    required this.timeZoneName,
    required this.weeklyLimitPaise,
    required this.weeklyCategories,
    required this.insightsYear,
    required this.insightsMonth,
    required this.revision,
  });

  final List<AccountRecord> accounts;
  final List<BalanceObservation> observations;
  final List<FinancialTransaction> transactions;
  final List<CardStatement> statements;
  final List<CommitmentItem> commitments;
  final List<PayeeRule> payeeRules;
  final DateTime asOfUtc;
  final String timeZoneName;
  final int weeklyLimitPaise;
  final Set<String> weeklyCategories;
  final int insightsYear;
  final int insightsMonth;
  final int revision;
}

class TransferSuggestion {
  const TransferSuggestion({
    required this.debitTransactionId,
    required this.creditTransactionId,
    required this.amountPaise,
  });

  final String debitTransactionId;
  final String creditTransactionId;
  final int amountPaise;
}

class LedgerResolutionSnapshot {
  const LedgerResolutionSnapshot({
    required this.revision,
    required this.resolvedTransactions,
    required this.transferSuggestions,
    required this.monthlySpendPaise,
    required this.todayBreakdown,
    required this.categoryBreakdown,
    required this.top10Spends,
    required this.bankBalanceResult,
    required this.cardSnapshots,
    required this.cardDetails,
    required this.commitmentEvaluation,
    required this.weeklyAllowance,
  });

  final int revision;
  final List<FinancialTransaction> resolvedTransactions;
  final List<TransferSuggestion> transferSuggestions;
  final int monthlySpendPaise;
  final TodayWidgetSpendBreakdown todayBreakdown;
  final Map<String, int> categoryBreakdown;
  final List<TopSpendRow> top10Spends;
  final BankBalanceResult bankBalanceResult;
  final List<CardAccountSnapshot> cardSnapshots;
  final List<CardBillingDetail> cardDetails;
  final CommitmentEvaluation commitmentEvaluation;
  final WeeklyAllowanceStatus weeklyAllowance;
}

/// Executes deduplication, payee rules, transfer suggestions, and all pure Dart
/// domain engines inside a worker [Isolate] to keep the UI isolate free at 60/120 fps.
class LedgerIsolateResolver {
  const LedgerIsolateResolver._();

  static Future<LedgerResolutionSnapshot> resolveInBackground(
    LedgerResolutionRequest request,
  ) {
    return Isolate.run(() => resolveSync(request));
  }

  static LedgerResolutionSnapshot resolveSync(LedgerResolutionRequest request) {
    final location = WorkbenchTime.resolveLocation(request.timeZoneName);
    final asOf = WorkbenchTime.toLocal(request.asOfUtc, location);

    // 1. Deduplicate by fingerprint & apply payee rules (respecting explicit user choice).
    final seenFingerprints = <String, String>{};
    final resolved = <FinancialTransaction>[];

    final sortedRaw = [...request.transactions]
      ..sort((a, b) => a.effectiveAt.compareTo(b.effectiveAt));

    for (final raw in sortedRaw) {
      var txn = raw;
      final primaryId = seenFingerprints[txn.fingerprint];
      if (primaryId != null && primaryId != txn.id && !txn.isDuplicate) {
        txn = txn.copyWith(isDuplicate: true, duplicateOfId: primaryId);
      } else if (!txn.isDuplicate) {
        seenFingerprints.putIfAbsent(txn.fingerprint, () => txn.id);
      }

      if (!txn.hasExplicitUserChoice) {
        for (final rule in request.payeeRules) {
          if (txn.payee
              .toLowerCase()
              .contains(rule.payeePattern.toLowerCase())) {
            txn = txn.copyWith(category: rule.category, flow: rule.flow);
            break;
          }
        }
      }
      resolved.add(txn);
    }

    // 2. Detect prepared transfer suggestions (matching debit/credit across accounts within 48h).
    final suggestions = _detectTransferSuggestions(resolved);

    // 3. Run pure Dart financial engines.
    final monthStart =
        WorkbenchTime.startOfMonth(location, asOf.year, asOf.month);
    final monthEnd =
        WorkbenchTime.nextMonthStart(location, asOf.year, asOf.month);

    final monthlySpendPaise = SpendingLedger.totalPersonalSpendPaise(
      resolved,
      location: location,
      startInclusive: monthStart,
      endExclusive: monthEnd,
    );

    final todayBreakdown =
        SpendingLedger.widgetTodayCardAndUpi(resolved, now: asOf);

    final categoryBreakdown = SpendingLedger.spendByCategory(
      resolved,
      location: location,
      startInclusive: monthStart,
      endExclusive: monthEnd,
    );

    final top10Spends = SpendingLedger.top10Spends(
      resolved,
      year: request.insightsYear,
      month: request.insightsMonth,
      location: location,
    );

    final bankBalanceResult = BankBalances.compute(
      accounts: request.accounts,
      observations: request.observations,
      transactions: resolved,
    );

    final cardSnapshots = CardAccounts.evaluateCards(
      accounts: request.accounts,
      transactions: resolved,
      asOf: asOf,
    );

    final cardDetails = request.accounts
        .where((a) => a.kind == AccountKind.creditCard && a.isIncluded)
        .map(
          (card) => CardBillingSummary.summarize(
            card: card,
            statements: request.statements,
            observations: request.observations,
            transactions: resolved,
            asOf: asOf,
          ),
        )
        .toList(growable: false);

    final commitmentEvaluation = CommitmentEngine.evaluate(
      combinedBankBalancePaise: bankBalanceResult.combinedBalancePaise,
      commitments: request.commitments,
      transactions: resolved,
      asOf: asOf,
    );

    final weeklyAllowance = CommitmentEngine.weeklyAllowance(
      weeklyLimitPaise: request.weeklyLimitPaise,
      transactions: resolved,
      asOf: asOf,
      chosenCategories: request.weeklyCategories,
    );

    return LedgerResolutionSnapshot(
      revision: request.revision,
      resolvedTransactions: resolved,
      transferSuggestions: suggestions,
      monthlySpendPaise: monthlySpendPaise,
      todayBreakdown: todayBreakdown,
      categoryBreakdown: categoryBreakdown,
      top10Spends: top10Spends,
      bankBalanceResult: bankBalanceResult,
      cardSnapshots: cardSnapshots,
      cardDetails: cardDetails,
      commitmentEvaluation: commitmentEvaluation,
      weeklyAllowance: weeklyAllowance,
    );
  }

  static List<TransferSuggestion> _detectTransferSuggestions(
    List<FinancialTransaction> txns,
  ) {
    final debits = txns
        .where((t) => !t.isDuplicate && t.isDebit && t.flow == FlowType.spend)
        .toList();
    final credits = txns
        .where((t) => !t.isDuplicate && !t.isDebit && t.flow == FlowType.income)
        .toList();
    final suggestions = <TransferSuggestion>[];

    for (final d in debits) {
      for (final c in credits) {
        if (d.accountId == c.accountId) continue;
        if (d.amountPaise != c.amountPaise) continue;
        final hours = d.effectiveAt.difference(c.effectiveAt).inHours.abs();
        if (hours <= 48) {
          suggestions.add(
            TransferSuggestion(
              debitTransactionId: d.id,
              creditTransactionId: c.id,
              amountPaise: d.amountPaise,
            ),
          );
          break;
        }
      }
    }
    return suggestions;
  }
}
