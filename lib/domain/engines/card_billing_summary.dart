import 'package:timezone/timezone.dart' as tz;
import '../../core/time_utils.dart';
import '../models/financial_models.dart';
import 'card_accounts.dart';

class CardRepaymentScenario {
  const CardRepaymentScenario({
    required this.label,
    required this.payPaise,
    required this.estimatedInterestPaise,
    required this.isEstimatedInterest,
    required this.missingAprSetting,
  });

  final String label;
  final int payPaise;
  final int? estimatedInterestPaise;
  final bool isEstimatedInterest;
  final bool missingAprSetting;
}

class CardBillingDetail {
  const CardBillingDetail({
    required this.card,
    required this.latestStatement,
    required this.cycleWindow,
    required this.statementRemainingPaise,
    required this.confirmedRepaymentsPaise,
    required this.unbilledChargesPaise,
    required this.availableCreditPaise,
    required this.repaymentHistory,
    required this.scenarios,
    required this.missingAprSetting,
    required this.missingLimitSetting,
  });

  final AccountRecord card;
  final CardStatement? latestStatement;
  final StatementCycleWindow cycleWindow;
  final int statementRemainingPaise;
  final int confirmedRepaymentsPaise;
  final int unbilledChargesPaise;
  final int? availableCreditPaise;
  final List<FinancialTransaction> repaymentHistory;
  final List<CardRepaymentScenario> scenarios;
  final bool missingAprSetting;
  final bool missingLimitSetting;
}

/// Pure Dart credit card statement, available credit, and repayment scenario engine.
class CardBillingSummary {
  const CardBillingSummary._();

  static CardBillingDetail summarize({
    required AccountRecord card,
    required Iterable<CardStatement> statements,
    required Iterable<BalanceObservation> observations,
    required Iterable<FinancialTransaction> transactions,
    required tz.TZDateTime asOf,
  }) {
    final cardStatements = statements
        .where((s) => s.cardAccountId == card.id)
        .toList()
      ..sort((a, b) => b.cycleClose.compareTo(a.cycleClose));
    final latestStatement =
        cardStatements.isNotEmpty ? cardStatements.first : null;

    final cardSnapshot = CardAccounts.evaluateCards(
      accounts: [card],
      transactions: transactions,
      asOf: asOf,
    ).first;

    // Confirmed matching repayments against the latest statement (never inferred from reminders).
    final repayments = <FinancialTransaction>[];
    var confirmedRepaymentsPaise = 0;

    for (final txn in transactions) {
      if (txn.isDuplicate) continue;
      final isRepaymentToCard = (txn.flow == FlowType.repayment &&
              (txn.accountId == card.id || txn.linkedAccountId == card.id)) ||
          (txn.flow == FlowType.transfer && txn.linkedAccountId == card.id);
      if (!isRepaymentToCard) continue;

      repayments.add(txn);
      if (latestStatement == null ||
          !txn.effectiveAt.isBefore(latestStatement.cycleClose)) {
        confirmedRepaymentsPaise += txn.amountPaise;
      }
    }
    repayments.sort((a, b) => b.effectiveAt.compareTo(a.effectiveAt));

    final rawRemaining = (latestStatement?.statementBalancePaise ?? 0) -
        confirmedRepaymentsPaise;
    final statementRemainingPaise = rawRemaining > 0 ? rawRemaining : 0;

    // Available credit: prefer valid available-credit evidence adjusted once by later movements.
    BalanceObservation? latestAvailObs;
    for (final obs in observations) {
      if (!obs.isValid ||
          obs.accountId != card.id ||
          obs.availableCreditPaise == null) {
        continue;
      }
      if (latestAvailObs == null ||
          obs.observedAt.isAfter(latestAvailObs.observedAt)) {
        latestAvailObs = obs;
      }
    }

    int? availableCreditPaise;
    if (latestAvailObs != null && latestAvailObs.availableCreditPaise != null) {
      var avail = latestAvailObs.availableCreditPaise!;
      for (final txn in transactions) {
        if (txn.isDuplicate) continue;
        if (!txn.effectiveAt.isAfter(latestAvailObs.observedAt)) continue;
        final isRepaymentToCard = (txn.flow == FlowType.repayment &&
                (txn.accountId == card.id || txn.linkedAccountId == card.id)) ||
            (txn.flow == FlowType.transfer && txn.linkedAccountId == card.id);
        if (isRepaymentToCard) {
          avail += txn.amountPaise;
        } else if (txn.accountId == card.id &&
            txn.flow == FlowType.spend &&
            (txn.paymentMethod == PaymentMethod.creditCard ||
                txn.isCardFundedUpi)) {
          avail -= (txn.amountPaise - txn.refundAdjustmentPaise);
        }
      }
      availableCreditPaise = avail < 0 ? 0 : avail;
    } else if (card.creditLimitPaise != null) {
      final est = card.creditLimitPaise! -
          statementRemainingPaise -
          cardSnapshot.unbilledChargesPaise;
      availableCreditPaise = est < 0 ? 0 : est;
    }

    final aprBps = latestStatement?.aprBps ?? card.aprBps;
    final missingApr = aprBps == null;
    final missingLimit = card.creditLimitPaise == null;

    final fullOutstanding =
        statementRemainingPaise + cardSnapshot.unbilledChargesPaise;
    final minDue = latestStatement?.minimumDuePaise ?? 0;

    int? estimateMonthlyInterest(int carriedPaise) {
      if (aprBps == null || carriedPaise <= 0) return aprBps == null ? null : 0;
      // Integer arithmetic: monthly rate = aprBps / 10000 / 12
      return (carriedPaise * aprBps) ~/ (10000 * 12);
    }

    final scenarios = <CardRepaymentScenario>[
      CardRepaymentScenario(
        label: 'Pay Statement Remaining',
        payPaise: statementRemainingPaise,
        estimatedInterestPaise: missingApr ? null : 0,
        isEstimatedInterest: true,
        missingAprSetting: missingApr,
      ),
      CardRepaymentScenario(
        label: 'Pay Minimum Due',
        payPaise: minDue > statementRemainingPaise ? statementRemainingPaise : minDue,
        estimatedInterestPaise: estimateMonthlyInterest(
          (statementRemainingPaise - minDue) > 0
              ? (statementRemainingPaise - minDue)
              : 0,
        ),
        isEstimatedInterest: true,
        missingAprSetting: missingApr,
      ),
      CardRepaymentScenario(
        label: 'Pay Full Outstanding',
        payPaise: fullOutstanding,
        estimatedInterestPaise: missingApr ? null : 0,
        isEstimatedInterest: true,
        missingAprSetting: missingApr,
      ),
    ];

    return CardBillingDetail(
      card: card,
      latestStatement: latestStatement,
      cycleWindow: cardSnapshot.cycleWindow,
      statementRemainingPaise: statementRemainingPaise,
      confirmedRepaymentsPaise: confirmedRepaymentsPaise,
      unbilledChargesPaise: cardSnapshot.unbilledChargesPaise,
      availableCreditPaise: availableCreditPaise,
      repaymentHistory: repayments,
      scenarios: scenarios,
      missingAprSetting: missingApr,
      missingLimitSetting: missingLimit,
    );
  }
}
