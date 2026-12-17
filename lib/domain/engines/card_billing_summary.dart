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
    required this.totalOutstandingPaise,
    required this.deductionsLiabilityPaise,
    required this.availableCreditPaise,
    required this.effectiveCreditLimitPaise,
    required this.repaymentHistory,
    required this.scenarios,
    required this.missingAprSetting,
    required this.missingLimitSetting,
    this.statementAnchoredUnbilledPaise,
    this.lastReportedAvailableCreditPaise,
    this.latestReportedOutstandingPaise,
    this.dailyCycleAllowancePaise,
    this.cardActivity = const [],
  });

  final AccountRecord card;
  final CardStatement? latestStatement;
  final StatementCycleWindow cycleWindow;
  final int statementRemainingPaise;
  final int confirmedRepaymentsPaise;
  /// Method B: Active billing cycle spend (`cycleStart` through today).
  final int unbilledChargesPaise;
  /// Method A: Statement-cutoff anchored unbilled spend (null if neither statement SMS nor configured close day).
  final int? statementAnchoredUnbilledPaise;
  final int totalOutstandingPaise;
  final int deductionsLiabilityPaise;
  final int? availableCreditPaise;
  final int? lastReportedAvailableCreditPaise;
  final int? latestReportedOutstandingPaise;
  final int? effectiveCreditLimitPaise;
  final int? dailyCycleAllowancePaise;
  final List<FinancialTransaction> repaymentHistory;
  final List<FinancialTransaction> cardActivity;
  final List<CardRepaymentScenario> scenarios;
  final bool missingAprSetting;
  final bool missingLimitSetting;
}

/// Pure Dart credit card statement, available credit, total outstanding,
/// and deductions liability engine.
class CardBillingSummary {
  const CardBillingSummary._();

  static CardBillingDetail summarize({
    required AccountRecord card,
    required Iterable<CardStatement> statements,
    required Iterable<BalanceObservation> observations,
    required Iterable<FinancialTransaction> transactions,
    required tz.TZDateTime asOf,
  }) {
    final allCardStatements = statements
        .where((s) => s.cardAccountId == card.id)
        .toList();
    final normalStatements = allCardStatements
        .where((s) => !s.isEmiOffer)
        .toList()
      ..sort((a, b) => b.cycleClose.compareTo(a.cycleClose));
    final emiStatements = allCardStatements
        .where((s) => s.isEmiOffer)
        .toList()
      ..sort((a, b) => b.cycleClose.compareTo(a.cycleClose));

    // A quoted bill is provisional. Prefer an actual statement for its cycle.
    final normal = normalStatements.firstOrNull;
    final offer = emiStatements.firstOrNull;
    final latestStatement = normal == null ||
            (offer != null &&
                offer.cycleClose.difference(normal.cycleClose).inDays >= 27)
        ? offer : normal;

    final cardSnapshot = CardAccounts.evaluateCards(
      accounts: [card],
      transactions: transactions,
      asOf: asOf,
    ).first;

    // Partition card events: purchases (+debt), repayments (-debt), posted refunds (-debt).
    final repayments = <FinancialTransaction>[];
    final cardActivity = <FinancialTransaction>[];
    final cardEvents = <({DateTime at, int debtDeltaPaise})>[];
    var confirmedRepaymentsPaise = 0;

    for (final txn in transactions) {
      if (txn.isDuplicate) continue;
      final isRepaymentToCard = (txn.flow == FlowType.repayment &&
              (txn.accountId == card.id || txn.linkedAccountId == card.id)) ||
          (txn.flow == FlowType.transfer && txn.linkedAccountId == card.id);
      if (isRepaymentToCard) {
        repayments.add(txn);
        cardActivity.add(txn);
        cardEvents.add((at: txn.effectiveAt, debtDeltaPaise: -txn.amountPaise));
        if (latestStatement == null ||
            !txn.effectiveAt.isBefore(latestStatement.cycleClose)) {
          confirmedRepaymentsPaise += txn.amountPaise;
        }
        continue;
      }

      if (txn.accountId != card.id && txn.linkedAccountId != card.id) continue;
      cardActivity.add(txn);

      if (txn.accountId != card.id) continue;

      if (txn.flow == FlowType.spend &&
          (txn.paymentMethod == PaymentMethod.creditCard ||
              txn.isCardFundedUpi)) {
        final netCharge = txn.amountPaise - txn.refundAdjustmentPaise;
        if (netCharge > 0) {
          cardEvents.add((at: txn.effectiveAt, debtDeltaPaise: netCharge));
        }
      } else if (txn.flow == FlowType.income && !txn.isDebit) {
        // Posted refund on the card reduces debt and restores available credit.
        cardEvents.add((at: txn.effectiveAt, debtDeltaPaise: -txn.amountPaise));
      }
    }
    repayments.sort((a, b) => b.effectiveAt.compareTo(a.effectiveAt));
    cardActivity.sort((a, b) => b.effectiveAt.compareTo(a.effectiveAt));

    // Method A — Anchored to Statement Cutoff (for Card Comparison & Summary views).
    int? statementAnchoredUnbilledPaise;
    final asOfDayEndExclusive = tz.TZDateTime(
      asOf.location,
      asOf.year,
      asOf.month,
      asOf.day + 1,
    );
    if (latestStatement != null || card.statementCloseDay > 0) {
      var anchoredSum = 0;
      for (final txn in transactions) {
        if (txn.isDuplicate || txn.transferHoldActive) continue;
        if (txn.accountId != card.id) continue;
        if (txn.flow != FlowType.spend) continue;
        if (txn.paymentMethod != PaymentMethod.creditCard &&
            !txn.isCardFundedUpi) {
          continue;
        }
        final localTime = WorkbenchTime.toLocal(txn.effectiveAt, asOf.location);
        if (!localTime.isBefore(asOfDayEndExclusive)) continue;

        final afterCutoff = latestStatement != null
            ? txn.effectiveAt.isAfter(latestStatement.cycleClose)
            : !localTime.isBefore(cardSnapshot.cycleWindow.cycleStart);
        if (afterCutoff) {
          anchoredSum += txn.effectivePersonalAmountPaise;
        }
      }
      statementAnchoredUnbilledPaise = anchoredSum;
    }

    final rawRemaining = (latestStatement?.statementBalancePaise ?? 0) -
        confirmedRepaymentsPaise;
    final statementRemainingPaise = rawRemaining > 0 ? rawRemaining : 0;

    // Latest Available Credit & Latest Reported Outstanding observations.
    BalanceObservation? latestAvailObs;
    BalanceObservation? latestOutstandingObs;
    for (final obs in observations) {
      if (!obs.isValid || obs.accountId != card.id) continue;
      if (obs.availableCreditPaise != null) {
        if (latestAvailObs == null ||
            obs.observedAt.isAfter(latestAvailObs.observedAt)) {
          latestAvailObs = obs;
        }
      }
      if (obs.reportedOutstandingPaise != null) {
        if (latestOutstandingObs == null ||
            obs.observedAt.isAfter(latestOutstandingObs.observedAt)) {
          latestOutstandingObs = obs;
        }
      }
    }

    // Estimate card limit as Latest Available Credit + Latest Reported Outstanding
    // when no manual limit is configured and both appear in SMS.
    int? effectiveLimitPaise = card.creditLimitPaise;
    if (effectiveLimitPaise == null &&
        latestAvailObs?.availableCreditPaise != null &&
        latestOutstandingObs?.reportedOutstandingPaise != null &&
        latestAvailObs!.observedAt.isAtSameMomentAs(latestOutstandingObs!.observedAt)) {
      effectiveLimitPaise = latestAvailObs.availableCreditPaise! +
          latestOutstandingObs.reportedOutstandingPaise!;
    }

    int netDebtDeltaAfter(DateTime baselineUtc) {
      var delta = 0;
      for (final ev in cardEvents) {
        if (ev.at.isAfter(baselineUtc)) {
          delta += ev.debtDeltaPaise;
        }
      }
      return delta;
    }

    int? availableCreditPaise;
    late final int totalOutstandingPaise;

    // Keep the raw credit balance signed until debt has been calculated.
    final useStatement = latestStatement != null && card.statementCloseDay > 0 &&
        (latestAvailObs == null ||
            WorkbenchTime.toLocal(latestAvailObs.observedAt, asOf.location)
                .isBefore(cardSnapshot.cycleWindow.cycleStart));
    if (latestStatement != null && latestStatement.isEmiOffer &&
        (latestOutstandingObs == null ||
            latestOutstandingObs.observedAt.isBefore(latestStatement.cycleClose))) {
      final debt = latestStatement.statementBalancePaise +
          netDebtDeltaAfter(latestStatement.cycleClose);
      totalOutstandingPaise = debt < 0 ? 0 : debt;
      if (effectiveLimitPaise != null) {
        final remaining = effectiveLimitPaise - totalOutstandingPaise;
        availableCreditPaise = remaining < 0 ? 0 : remaining;
      }
    } else if (effectiveLimitPaise != null && (useStatement || latestAvailObs != null)) {
      final rawAvailable = useStatement
          ? effectiveLimitPaise - latestStatement.statementBalancePaise -
              netDebtDeltaAfter(latestStatement.cycleClose)
          : latestAvailObs!.availableCreditPaise! -
              netDebtDeltaAfter(latestAvailObs.observedAt);
      final out = effectiveLimitPaise - rawAvailable;
      totalOutstandingPaise = out < 0 ? 0 : out;
      availableCreditPaise = rawAvailable < 0 ? 0 : rawAvailable;
    }
    // 3. Reported outstanding SMS only
    else if (latestOutstandingObs != null) {
      final out = latestOutstandingObs.reportedOutstandingPaise! +
          netDebtDeltaAfter(latestOutstandingObs.observedAt);
      totalOutstandingPaise = out < 0 ? 0 : out;
      if (effectiveLimitPaise != null) {
        final avail = effectiveLimitPaise - totalOutstandingPaise;
        availableCreditPaise = avail < 0 ? 0 : avail;
      }
    }
    // Fallback when only limit/statement/unbilled exist
    else {
      totalOutstandingPaise =
          statementRemainingPaise + cardSnapshot.unbilledChargesPaise;
      if (effectiveLimitPaise != null) {
        final avail = effectiveLimitPaise - totalOutstandingPaise;
        availableCreditPaise = avail < 0 ? 0 : avail;
      }
    }

    // 4. Deductions / Commitments Liability:
    // Whichever baseline arrived most recently — Reported Outstanding or Statement Balance (or 0).
    late final int deductionsLiabilityPaise;
    if (latestOutstandingObs != null && latestStatement != null) {
      if (!latestOutstandingObs.observedAt
          .isBefore(latestStatement.cycleClose)) {
        final val = latestOutstandingObs.reportedOutstandingPaise! +
            netDebtDeltaAfter(latestOutstandingObs.observedAt);
        deductionsLiabilityPaise = val < 0 ? 0 : val;
      } else {
        final val = latestStatement.statementBalancePaise +
            netDebtDeltaAfter(latestStatement.cycleClose);
        deductionsLiabilityPaise = val < 0 ? 0 : val;
      }
    } else if (latestOutstandingObs != null) {
      final val = latestOutstandingObs.reportedOutstandingPaise! +
          netDebtDeltaAfter(latestOutstandingObs.observedAt);
      deductionsLiabilityPaise = val < 0 ? 0 : val;
    } else if (latestStatement != null) {
      final val = latestStatement.statementBalancePaise +
          netDebtDeltaAfter(latestStatement.cycleClose);
      deductionsLiabilityPaise = val < 0 ? 0 : val;
    } else {
      final val = cardEvents.fold<int>(0, (sum, ev) => sum + ev.debtDeltaPaise);
      deductionsLiabilityPaise = val < 0 ? 0 : val;
    }

    final aprBps = latestStatement?.aprBps ?? card.aprBps;
    final missingApr = aprBps == null;
    final missingLimit = effectiveLimitPaise == null;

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
        payPaise:
            minDue > statementRemainingPaise ? statementRemainingPaise : minDue,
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
        payPaise: totalOutstandingPaise,
        estimatedInterestPaise: missingApr ? null : 0,
        isEstimatedInterest: true,
        missingAprSetting: missingApr,
      ),
    ];

    final daysLeftInCycle = cardSnapshot.cycleWindow.daysUntilClose + 1;
    final dailyCycleAllowancePaise =
        (availableCreditPaise != null && daysLeftInCycle > 0)
            ? availableCreditPaise ~/ daysLeftInCycle
            : null;

    return CardBillingDetail(
      card: card,
      latestStatement: latestStatement,
      cycleWindow: cardSnapshot.cycleWindow,
      statementRemainingPaise: statementRemainingPaise,
      confirmedRepaymentsPaise: confirmedRepaymentsPaise,
      unbilledChargesPaise: cardSnapshot.unbilledChargesPaise,
      statementAnchoredUnbilledPaise: statementAnchoredUnbilledPaise,
      totalOutstandingPaise: totalOutstandingPaise,
      deductionsLiabilityPaise: deductionsLiabilityPaise,
      availableCreditPaise: availableCreditPaise,
      lastReportedAvailableCreditPaise: latestAvailObs?.availableCreditPaise,
      latestReportedOutstandingPaise:
          latestOutstandingObs?.reportedOutstandingPaise,
      effectiveCreditLimitPaise: effectiveLimitPaise,
      dailyCycleAllowancePaise: dailyCycleAllowancePaise,
      repaymentHistory: repayments,
      cardActivity: cardActivity,
      scenarios: scenarios,
      missingAprSetting: missingApr,
      missingLimitSetting: missingLimit,
    );
  }
}
