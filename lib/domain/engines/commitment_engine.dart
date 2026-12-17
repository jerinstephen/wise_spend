import 'package:timezone/timezone.dart' as tz;
import '../../core/time_utils.dart';
import '../models/financial_models.dart';
import 'card_billing_summary.dart';
import 'spending_ledger.dart';

class CommitmentEvaluation {
  const CommitmentEvaluation({
    required this.combinedBankBalancePaise,
    required this.remainingObligationsPaise,
    this.cardLiabilityPaise = 0,
    required this.afterCommitmentsPaise,
    this.leftForMonthPaise,
    required this.matchedCommitments,
    required this.unmatchedCommitments,
    required this.overdueCommitments,
    required this.uncertainCommitments,
  });

  final int? combinedBankBalancePaise;
  final int remainingObligationsPaise;
  final int cardLiabilityPaise;

  /// Null if bank balance is missing/unavailable. Negative value indicates a shortfall.
  final int? afterCommitmentsPaise;

  /// Salary - (EMI + Loan + Commitments + CC Outstanding). Null until salary is configured.
  final int? leftForMonthPaise;

  final List<CommitmentItem> matchedCommitments;
  final List<CommitmentItem> unmatchedCommitments;
  final List<CommitmentItem> overdueCommitments;
  final List<CommitmentItem> uncertainCommitments;

  bool get isShortfall =>
      afterCommitmentsPaise != null && afterCommitmentsPaise! < 0;

  bool get isSalaryConfigured => leftForMonthPaise != null;
}

class WeeklyAllowanceStatus {
  const WeeklyAllowanceStatus({
    required this.weeklyLimitPaise,
    required this.spentThisWeekPaise,
    required this.remainingPaise,
    required this.weekStart,
  });

  final int weeklyLimitPaise;
  final int spentThisWeekPaise;
  final int remainingPaise;
  final tz.TZDateTime weekStart;
}

/// Pure Dart engine for obligations, card liability, After Commitments,
/// and Monday-reset Weekly Allowance.
class CommitmentEngine {
  const CommitmentEngine._();

  /// Evaluates included obligations and card liability against combined bank cash.
  ///
  /// Matched bill payments (whether dated before or after a balance observation)
  /// are excluded from remaining obligations so they are never deducted twice.
  static CommitmentEvaluation evaluate({
    required int? combinedBankBalancePaise,
    required Iterable<CommitmentItem> commitments,
    required Iterable<FinancialTransaction> transactions,
    required tz.TZDateTime asOf,
    Iterable<CardBillingDetail> cardDetails = const [],
    int? monthlySalaryPaise,
  }) {
    final validTxnIds = transactions
        .where((t) => !t.isDuplicate && t.flow != FlowType.excluded)
        .map((t) => t.id)
        .toSet();

    final matched = <CommitmentItem>[];
    final unmatched = <CommitmentItem>[];
    final overdue = <CommitmentItem>[];
    final uncertain = <CommitmentItem>[];
    final cardsCoveredByCommitments = <String>{};
    var remainingObligationsPaise = 0;

    final todayStart = WorkbenchTime.startOfDay(asOf);

    for (final item in commitments) {
      if (item.isUncertainMatch) {
        uncertain.add(item);
      }

      final isMatched = item.matchedTransactionId != null &&
          validTxnIds.contains(item.matchedTransactionId);

      if (isMatched) {
        matched.add(item);
        continue;
      }

      final localDue = WorkbenchTime.toLocal(item.dueAt, asOf.location);
      if (localDue.isBefore(todayStart) && !item.isReminderOnly) {
        overdue.add(item);
      }

      if (item.isIncluded && !item.isReminderOnly) {
        unmatched.add(item);
        remainingObligationsPaise += item.amountPaise;
        if (item.cardAccountId != null) {
          cardsCoveredByCommitments.add(item.cardAccountId!);
        }
      }
    }

    var cardLiabilityPaise = 0;
    for (final detail in cardDetails) {
      if (cardsCoveredByCommitments.contains(detail.card.id)) continue;
      cardLiabilityPaise += detail.deductionsLiabilityPaise;
    }

    final totalReserved = remainingObligationsPaise + cardLiabilityPaise;
    final int? afterCommitmentsPaise = combinedBankBalancePaise == null
        ? null
        : combinedBankBalancePaise - totalReserved;
    final int? leftForMonthPaise =
        (monthlySalaryPaise != null && monthlySalaryPaise > 0)
            ? (monthlySalaryPaise - totalReserved)
            : null;

    return CommitmentEvaluation(
      combinedBankBalancePaise: combinedBankBalancePaise,
      remainingObligationsPaise: totalReserved,
      cardLiabilityPaise: cardLiabilityPaise,
      afterCommitmentsPaise: afterCommitmentsPaise,
      leftForMonthPaise: leftForMonthPaise,
      matchedCommitments: matched,
      unmatchedCommitments: unmatched,
      overdueCommitments: overdue,
      uncertainCommitments: uncertain,
    );
  }

  /// Confirmed weekly limit less eligible personal spending from Monday 00:00.
  /// Empty [chosenCategories] includes all categories. No carryover.
  static WeeklyAllowanceStatus weeklyAllowance({
    required int weeklyLimitPaise,
    required Iterable<FinancialTransaction> transactions,
    required tz.TZDateTime asOf,
    Set<String> chosenCategories = const {},
  }) {
    final weekStart = WorkbenchTime.startOfWeekMonday(asOf);
    final nextDayExclusive = tz.TZDateTime(
      asOf.location,
      asOf.year,
      asOf.month,
      asOf.day + 1,
    );

    final spent = SpendingLedger.totalPersonalSpendPaise(
      transactions,
      location: asOf.location,
      startInclusive: weekStart,
      endExclusive: nextDayExclusive,
      categories: chosenCategories,
    );

    return WeeklyAllowanceStatus(
      weeklyLimitPaise: weeklyLimitPaise,
      spentThisWeekPaise: spent,
      remainingPaise: weeklyLimitPaise - spent,
      weekStart: weekStart,
    );
  }
}
