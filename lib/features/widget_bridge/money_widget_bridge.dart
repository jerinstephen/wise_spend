import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../data/database/workbench_database.dart';
import '../../domain/engines/card_accounts.dart';
import '../../domain/engines/ledger_isolate_resolver.dart';
import '../../domain/models/financial_models.dart';

enum MoneyWidgetMode {
  summary('summary'),
  cardSummary('card_summary'),
  cardPayday('card_payday'),
  leftForMonth('left_for_month');

  const MoneyWidgetMode(this.storageKey);
  final String storageKey;

  static MoneyWidgetMode fromStorage(String? value) {
    return MoneyWidgetMode.values.firstWhere(
      (e) => e.storageKey == value,
      orElse: () => MoneyWidgetMode.summary,
    );
  }
}

enum WidgetLimitStatus {
  onTrack('On Track'),
  nearLimit('Near Limit'),
  overLimit('Over Limit'),
  noLimit('No Limit');

  const WidgetLimitStatus(this.label);
  final String label;
}

@immutable
class MoneyWidgetPayload {
  const MoneyWidgetPayload({
    required this.widgetId,
    required this.headerDateLabel,
    required this.limitStatus,
    required this.todayCombinedSpendPaise,
    required this.todayCardSpendPaise,
    required this.todayUpiSpendPaise,
    required this.unbilledCardSpendPaise,
    required this.periodSpendPaise,
    required this.personalLimitPaise,
    required this.remainingOrOverPaise,
    required this.isOverLimit,
    required this.progressRatio,
    required this.billInLabel,
    required this.bankBalancePaise,
    required this.lowBalanceAlert,
    required this.isMasked,
    required this.hasSelectedCard,
    required this.scopeLabel,
    required this.themeMode,
    required this.updatedAtIso,
    this.widgetMode = 'summary',
    this.visibleCardsCount = 0,
    this.totalCardOutstandingPaise = 0,
    this.billsRemainingPaise = 0,
    this.earliestDueDateLabel,
    this.leftForMonthPaise,
    this.dailyPaceAllowedPaise,
    this.afterCommitmentsPaise,
    this.billCloseDateLabel,
    this.salaryInDaysLabel,
    this.salaryDateLabel,
    this.cardScopeShort,
    this.cardBilledWeight = 0,
    this.cardUnbilledWeight = 100,
    this.cardPlanLimitPaise,
    this.isEmptyCardState = false,
    this.isPinLocked = false,
  });

  final int widgetId;
  final String headerDateLabel;
  final WidgetLimitStatus limitStatus;
  final int todayCombinedSpendPaise;
  final int todayCardSpendPaise;
  final int todayUpiSpendPaise;
  final int unbilledCardSpendPaise;
  final int periodSpendPaise;
  final int? personalLimitPaise;
  final int? remainingOrOverPaise;
  final bool isOverLimit;
  final double progressRatio;
  final String billInLabel;
  final int? bankBalancePaise;
  final bool lowBalanceAlert;
  final bool isMasked;
  final bool hasSelectedCard;
  final String scopeLabel;
  final String themeMode;
  final String updatedAtIso;
  final String widgetMode;
  final int visibleCardsCount;
  final int totalCardOutstandingPaise;
  final int billsRemainingPaise;
  final String? earliestDueDateLabel;
  final int? leftForMonthPaise;
  final int? dailyPaceAllowedPaise;
  final int? afterCommitmentsPaise;
  final String? billCloseDateLabel;
  final String? salaryInDaysLabel;
  final String? salaryDateLabel;
  final String? cardScopeShort;
  final int cardBilledWeight;
  final int cardUnbilledWeight;
  final int? cardPlanLimitPaise;
  final bool isEmptyCardState;
  final bool isPinLocked;

  /// Serializes safely for native Android/iOS widget rendering.
  /// When [isMasked] is true (PIN lock or Widget Hide setting), NO numeric amounts,
  /// progress ratios, limit alerts, or balance alerts are leaked in the payload.
  Map<String, dynamic> toNativeJson() {
    if (isMasked) {
      return {
        'widgetId': widgetId,
        'headerDateLabel': headerDateLabel,
        'limitStatus': isPinLocked ? 'Locked' : 'Hidden',
        'todayStatusPill': isPinLocked ? 'Locked' : 'Hidden',
        'isOverToday': false,
        'todayDisplay': '••••',
        'todaySplitDisplay': 'Balances Hidden',
        'dailyPaceAllowedDisplay': '••••',
        'todayPaceDeltaDisplay': '••••',
        'unbilledDisplay': '••••',
        'billedDisplay': '••••',
        'periodSpendDisplay': '••••',
        'limitDisplay': '••••',
        'remainingDisplay':
            isPinLocked ? 'Unlock To View' : 'Amounts Hidden In Widgets',
        'isOverLimit': false,
        'progressRatio': 0.0,
        'freeAfterBillsDisplay': '••••',
        'freeAfterBillsPositive': true,
        'spentSinceBillDisplay': '••••',
        'billInLabel': '••',
        'billCloseDateLabel': '••',
        'salaryInDaysLabel': '••',
        'salaryDateLabel': '••',
        'bankBalanceDisplay': '••••',
        'totalOutstandingDisplay': '••••',
        'billsRemainingDisplay': '••••',
        'earliestDueDateLabel': '••',
        'leftForMonthDisplay': '••••',
        'cardScopeShort': cardScopeShort ?? 'Card ••••',
        'cardBilledWeight': 50,
        'cardUnbilledWeight': 50,
        'cardPlanLimitDisplay': '••••',
        'cardPlanLeftDisplay': '••••',
        'cardPlanOver': false,
        'lowBalanceAlert': false,
        'isMasked': true,
        'isPinLocked': isPinLocked,
        'widgetMode': widgetMode,
        'visibleCardsCount': visibleCardsCount,
        'isEmptyCardState': isEmptyCardState,
        'hasSelectedCard': hasSelectedCard,
        'scopeLabel': scopeLabel,
        'themeMode': themeMode,
        'updatedAtIso': updatedAtIso,
      };
    }

    if (isEmptyCardState) {
      return {
        'widgetId': widgetId,
        'headerDateLabel': headerDateLabel,
        'limitStatus': 'No Cards',
        'todayStatusPill': 'No Cards',
        'isOverToday': false,
        'todayDisplay': '₹0',
        'todaySplitDisplay': 'No Visible Credit Cards',
        'dailyPaceAllowedDisplay': '',
        'todayPaceDeltaDisplay': 'Set Up Card',
        'unbilledDisplay': '₹0',
        'billedDisplay': '₹0',
        'periodSpendDisplay': '₹0',
        'limitDisplay': 'No Cards',
        'remainingDisplay': 'No Cards / Set Up',
        'isOverLimit': false,
        'progressRatio': 0.0,
        'freeAfterBillsDisplay': afterCommitmentsPaise != null
            ? MoneyFormat.formatPaise(afterCommitmentsPaise!)
            : 'Unavailable',
        'freeAfterBillsPositive': (afterCommitmentsPaise ?? 0) >= 0,
        'spentSinceBillDisplay': '₹0',
        'billInLabel': 'Set Up',
        'billCloseDateLabel': '',
        'salaryInDaysLabel': salaryInDaysLabel ?? 'Set Payday',
        'salaryDateLabel': salaryDateLabel ?? '',
        'bankBalanceDisplay': bankBalancePaise != null
            ? MoneyFormat.formatPaise(bankBalancePaise!)
            : 'Unavailable',
        'totalOutstandingDisplay': '₹0',
        'billsRemainingDisplay': '₹0',
        'earliestDueDateLabel': 'None',
        'leftForMonthDisplay': leftForMonthPaise != null
            ? MoneyFormat.formatPaise(leftForMonthPaise!)
            : 'Set Salary In Plan',
        'cardScopeShort': 'No Cards',
        'cardBilledWeight': 0,
        'cardUnbilledWeight': 100,
        'cardPlanLimitDisplay': 'No Limit',
        'cardPlanLeftDisplay': 'Set Up In App',
        'cardPlanOver': false,
        'lowBalanceAlert': false,
        'isMasked': false,
        'isPinLocked': false,
        'widgetMode': widgetMode,
        'visibleCardsCount': 0,
        'isEmptyCardState': true,
        'hasSelectedCard': false,
        'scopeLabel': 'No Cards / Set Up',
        'themeMode': themeMode,
        'updatedAtIso': updatedAtIso,
      };
    }

    final remainingLabel = switch ((personalLimitPaise, remainingOrOverPaise)) {
      (null, _) || (_, null) => 'Set Monthly Limit',
      (_, final int rem) when isOverLimit =>
        '${MoneyFormat.formatPaise(rem.abs())} Over',
      (_, final int rem) => '${MoneyFormat.formatPaise(rem)} Left',
    };

    final pace = dailyPaceAllowedPaise;
    final bool isOverToday =
        pace != null && pace > 0 && todayCombinedSpendPaise > pace;
    final todayStatusPill = isOverToday ? 'Over Today' : limitStatus.label;
    final dailyAllowedStr = pace != null && pace > 0
        ? '${MoneyFormat.formatPaise(pace)} A Day Allowed'
        : 'Set Payday Pace';
    final todayDeltaBadge = (pace != null && pace > 0)
        ? (isOverToday
            ? '${MoneyFormat.formatPaise(todayCombinedSpendPaise - pace)} Over ${MoneyFormat.formatPaise(pace)}'
            : '${MoneyFormat.formatPaise(pace - todayCombinedSpendPaise)} Left Of ${MoneyFormat.formatPaise(pace)}')
        : 'Pace Not Set';

    final effCardLimit = cardPlanLimitPaise ?? personalLimitPaise;
    final String cardPlanLeftDisplay;
    final bool cardPlanOver;
    if (effCardLimit != null && effCardLimit > 0) {
      final diff = effCardLimit - unbilledCardSpendPaise;
      cardPlanOver = diff < 0;
      cardPlanLeftDisplay = cardPlanOver
          ? '${MoneyFormat.formatPaise(diff.abs())} Over'
          : '${MoneyFormat.formatPaise(diff)} Left';
    } else {
      cardPlanOver = false;
      cardPlanLeftDisplay = 'Set Limit';
    }

    return {
      'widgetId': widgetId,
      'headerDateLabel': headerDateLabel,
      'limitStatus': limitStatus.label,
      'todayStatusPill': todayStatusPill,
      'isOverToday': isOverToday,
      'todayCombinedSpendPaise': todayCombinedSpendPaise,
      'todayDisplay': MoneyFormat.formatPaise(
        todayCombinedSpendPaise,
        useTrueMinusForPositive: true,
      ),
      'todaySplitDisplay':
          '${MoneyFormat.formatPaise(todayCardSpendPaise, useTrueMinusForPositive: true)} Card · ${MoneyFormat.formatPaise(todayUpiSpendPaise, useTrueMinusForPositive: true)} UPI',
      'dailyPaceAllowedDisplay': dailyAllowedStr,
      'todayPaceDeltaDisplay': todayDeltaBadge,
      'unbilledDisplay': MoneyFormat.formatPaise(
        unbilledCardSpendPaise,
        useTrueMinusForPositive: true,
      ),
      'billedDisplay': MoneyFormat.formatPaise(
        billsRemainingPaise,
        useTrueMinusForPositive: true,
      ),
      'periodSpendDisplay': MoneyFormat.formatPaise(
        periodSpendPaise,
        useTrueMinusForPositive: true,
      ),
      'limitDisplay': personalLimitPaise != null
          ? MoneyFormat.formatPaise(personalLimitPaise!)
          : 'No Limit',
      'remainingDisplay': remainingLabel,
      'isOverLimit': isOverLimit,
      'progressRatio': progressRatio.clamp(0.0, 1.0),
      'freeAfterBillsDisplay': afterCommitmentsPaise != null
          ? MoneyFormat.formatPaise(afterCommitmentsPaise!)
          : 'Unavailable',
      'freeAfterBillsPositive': (afterCommitmentsPaise ?? 0) >= 0,
      'spentSinceBillDisplay': MoneyFormat.formatPaise(
        unbilledCardSpendPaise,
        useTrueMinusForPositive: true,
      ),
      'billInLabel': billInLabel,
      'billCloseDateLabel': billCloseDateLabel ?? '',
      'salaryInDaysLabel': salaryInDaysLabel ?? 'Set Payday',
      'salaryDateLabel': salaryDateLabel ?? '',
      'bankBalanceDisplay': bankBalancePaise != null
          ? MoneyFormat.formatPaise(bankBalancePaise!)
          : 'Unavailable',
      'totalOutstandingDisplay': MoneyFormat.formatPaise(
        totalCardOutstandingPaise,
        useTrueMinusForPositive: true,
      ),
      'billsRemainingDisplay': MoneyFormat.formatPaise(
        billsRemainingPaise,
        useTrueMinusForPositive: true,
      ),
      'earliestDueDateLabel': earliestDueDateLabel ?? 'None',
      'leftForMonthDisplay': leftForMonthPaise != null
          ? MoneyFormat.formatPaise(leftForMonthPaise!)
          : 'Set Salary In Plan',
      'cardScopeShort': cardScopeShort ?? scopeLabel,
      'cardBilledWeight': cardBilledWeight,
      'cardUnbilledWeight': cardUnbilledWeight,
      'cardPlanLimitDisplay': effCardLimit != null
          ? MoneyFormat.formatPaise(effCardLimit)
          : 'No Limit',
      'cardPlanLeftDisplay': cardPlanLeftDisplay,
      'cardPlanOver': cardPlanOver,
      'lowBalanceAlert': lowBalanceAlert,
      'isMasked': false,
      'isPinLocked': false,
      'widgetMode': widgetMode,
      'visibleCardsCount': visibleCardsCount,
      'isEmptyCardState': isEmptyCardState,
      'hasSelectedCard': hasSelectedCard,
      'scopeLabel': scopeLabel,
      'themeMode': themeMode,
      'updatedAtIso': updatedAtIso,
    };
  }
}

/// Pure Dart state builder for Money Widget placements.
class WidgetStateLoader {
  const WidgetStateLoader._();

  static const int defaultLowBalanceThresholdPaise = 600000; // ₹6,000

  static MoneyWidgetPayload buildPayload({
    required int widgetId,
    required LedgerResolutionSnapshot snapshot,
    required List<AccountRecord> accounts,
    required List<FinancialTransaction> transactions,
    required tz.TZDateTime now,
    required bool isMasked,
    required String themeMode,
    MoneyWidgetMode mode = MoneyWidgetMode.summary,
    bool? isPinLocked,
    String? selectedCardAccountId,
    int? monthlyLimitPaise,
    int? statementDayOverride,
    int lowBalanceThresholdPaise = defaultLowBalanceThresholdPaise,
  }) {
    final visibleCards = accounts
        .where((a) => a.kind == AccountKind.creditCard && a.isIncluded)
        .toList()
      ..sort((a, b) {
        final instCmp = a.institution
            .toLowerCase()
            .compareTo(b.institution.toLowerCase());
        if (instCmp != 0) return instCmp;
        return a.last4.compareTo(b.last4);
      });

    final visibleDetails = snapshot.cardDetails
        .where((d) => d.card.isIncluded)
        .toList(growable: false);

    final selectedCard = selectedCardAccountId != null
        ? visibleCards.where((c) => c.id == selectedCardAccountId).firstOrNull
        : null;

    final int periodSpendPaise;
    final int unbilledCardSpendPaise;
    final StatementCycleWindow billCycleWindow;
    final String scopeLabel;
    final bool hasSelectedCard;
    var totalOutstandingPaise = 0;
    var billsRemainingPaise = 0;
    String? earliestDueDateLabel;
    var isEmptyCardState = false;

    if (mode == MoneyWidgetMode.cardSummary) {
      if (visibleCards.isEmpty) {
        hasSelectedCard = false;
        isEmptyCardState = true;
        scopeLabel = 'No Cards / Set Up';
        periodSpendPaise = 0;
        unbilledCardSpendPaise = 0;
        billCycleWindow = CardAccounts.nearestCycleWindow(
          cardSnapshots: const [],
          asOf: now,
          overrideCloseDay: statementDayOverride,
        );
      } else {
        hasSelectedCard = true;
        scopeLabel = '${visibleCards.length} Visible Cards';
        var cycleSpendSum = 0;
        DateTime? earliestDue;
        for (final d in visibleDetails) {
          cycleSpendSum += d.unbilledChargesPaise;
          totalOutstandingPaise += d.totalOutstandingPaise;
          billsRemainingPaise += d.statementRemainingPaise;
          if (d.latestStatement?.isEmiOffer == true) continue;
          final due = d.latestStatement?.dueDate ??
              d.cycleWindow.nextCloseDate.add(const Duration(days: 18)).toUtc();
          if (earliestDue == null || due.isBefore(earliestDue)) {
            earliestDue = due;
          }
        }
        if (visibleDetails.isEmpty) {
          final snaps = CardAccounts.evaluateCards(
            accounts: visibleCards,
            transactions: transactions,
            asOf: now,
          );
          for (final s in snaps) {
            cycleSpendSum += s.unbilledChargesPaise;
          }
          billCycleWindow = CardAccounts.nearestCycleWindow(
            cardSnapshots: snaps,
            asOf: now,
            overrideCloseDay: statementDayOverride,
          );
        } else {
          billCycleWindow = CardAccounts.nearestCycleWindow(
            cardSnapshots: snapshot.cardSnapshots,
            asOf: now,
            overrideCloseDay: statementDayOverride,
          );
        }
        if (earliestDue != null) {
          final localDue = WorkbenchTime.toLocal(earliestDue, now.location);
          earliestDueDateLabel = '${localDue.day}/${localDue.month}';
        }
        unbilledCardSpendPaise = cycleSpendSum;
        periodSpendPaise = totalOutstandingPaise > 0
            ? totalOutstandingPaise
            : cycleSpendSum;
      }
    } else if (mode == MoneyWidgetMode.cardPayday) {
      final targetCard = selectedCard ?? visibleCards.firstOrNull;
      if (targetCard == null) {
        hasSelectedCard = false;
        isEmptyCardState = true;
        scopeLabel = 'No Cards / Set Up';
        periodSpendPaise = 0;
        unbilledCardSpendPaise = 0;
        billCycleWindow = CardAccounts.nearestCycleWindow(
          cardSnapshots: const [],
          asOf: now,
          overrideCloseDay: statementDayOverride,
        );
      } else {
        hasSelectedCard = true;
        scopeLabel = '${targetCard.name} ••${targetCard.last4}';
        final cardSnap = CardAccounts.evaluateCards(
          accounts: [targetCard],
          transactions: transactions,
          asOf: now,
          statementDayOverrides: statementDayOverride != null
              ? {targetCard.id: statementDayOverride}
              : null,
        ).first;
        final detail = visibleDetails
            .where((d) => d.card.id == targetCard.id)
            .firstOrNull;
        unbilledCardSpendPaise = cardSnap.unbilledChargesPaise;
        periodSpendPaise = cardSnap.unbilledChargesPaise;
        totalOutstandingPaise = detail?.totalOutstandingPaise ?? 0;
        billsRemainingPaise = detail?.statementRemainingPaise ?? 0;
        billCycleWindow = cardSnap.cycleWindow;
        if (detail?.latestStatement?.isEmiOffer != true) {
          final due = detail?.latestStatement?.dueDate ??
              cardSnap.cycleWindow.nextCloseDate
                  .add(const Duration(days: 18))
                  .toUtc();
          final localDue = WorkbenchTime.toLocal(due, now.location);
          earliestDueDateLabel = '${localDue.day}/${localDue.month}';
        }
      }
    } else if (selectedCard != null) {
      hasSelectedCard = true;
      scopeLabel = selectedCard.name;
      final cardSnap = CardAccounts.evaluateCards(
        accounts: [selectedCard],
        transactions: transactions,
        asOf: now,
        statementDayOverrides: statementDayOverride != null
            ? {selectedCard.id: statementDayOverride}
            : null,
      ).first;
      final detail = visibleDetails
          .where((d) => d.card.id == selectedCard.id)
          .firstOrNull;
      periodSpendPaise = cardSnap.unbilledChargesPaise;
      unbilledCardSpendPaise = cardSnap.unbilledChargesPaise;
      totalOutstandingPaise = detail?.totalOutstandingPaise ?? 0;
      billsRemainingPaise = detail?.statementRemainingPaise ?? 0;
      billCycleWindow = cardSnap.cycleWindow;
    } else {
      hasSelectedCard = visibleCards.isNotEmpty;
      scopeLabel = 'All Cards';
      final monthStart =
          WorkbenchTime.startOfMonth(now.location, now.year, now.month);
      final monthEnd =
          WorkbenchTime.nextMonthStart(now.location, now.year, now.month);
      var cardAndUpi = 0;
      for (final txn in transactions) {
        if (!txn.isEligiblePersonalSpend) continue;
        final local = WorkbenchTime.toLocal(txn.effectiveAt, now.location);
        if (local.isBefore(monthStart) || !local.isBefore(monthEnd)) continue;
        if (txn.paymentMethod == PaymentMethod.creditCard ||
            txn.paymentMethod == PaymentMethod.upi ||
            txn.isCardFundedUpi) {
          cardAndUpi += txn.effectivePersonalAmountPaise;
        }
      }
      periodSpendPaise = cardAndUpi;
      unbilledCardSpendPaise = snapshot.cardSnapshots.fold<int>(
        0,
        (sum, s) => sum + s.unbilledChargesPaise,
      );
      totalOutstandingPaise = visibleDetails.fold<int>(
        0,
        (sum, d) => sum + d.totalOutstandingPaise,
      );
      billsRemainingPaise = visibleDetails.fold<int>(
        0,
        (sum, d) => sum + d.statementRemainingPaise,
      );
      billCycleWindow = CardAccounts.nearestCycleWindow(
        cardSnapshots: snapshot.cardSnapshots,
        asOf: now,
        overrideCloseDay: statementDayOverride,
      );
    }

    final WidgetLimitStatus limitStatus;
    final double ratio;
    final int? remainingOrOver;
    final bool isOver;

    if (monthlyLimitPaise == null || monthlyLimitPaise <= 0) {
      limitStatus = WidgetLimitStatus.noLimit;
      ratio = 0.0;
      remainingOrOver = null;
      isOver = false;
    } else {
      // Exact integer percentage check to avoid float threshold drift:
      // < 70% => On Track, 70%..100% inclusive => Near Limit, > 100% => Over Limit
      final left = monthlyLimitPaise - periodSpendPaise;
      remainingOrOver = left;
      if (periodSpendPaise > monthlyLimitPaise) {
        limitStatus = WidgetLimitStatus.overLimit;
        isOver = true;
        ratio = 1.0;
      } else if (periodSpendPaise * 100 >= monthlyLimitPaise * 70) {
        limitStatus = WidgetLimitStatus.nearLimit;
        isOver = false;
        ratio = periodSpendPaise / monthlyLimitPaise;
      } else {
        limitStatus = WidgetLimitStatus.onTrack;
        isOver = false;
        ratio = periodSpendPaise / monthlyLimitPaise;
      }
    }

    final bankBal = snapshot.bankBalanceResult.combinedBalancePaise;
    // Alert only strictly below enabled threshold (>0) when balance is visible and known.
    final lowBalanceAlert = !isMasked &&
        bankBal != null &&
        lowBalanceThresholdPaise > 0 &&
        bankBal < lowBalanceThresholdPaise;

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final headerDateLabel =
        '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';

    final int? cardPlanLimitPaise = selectedCard?.creditLimitPaise ??
        (mode == MoneyWidgetMode.cardPayday
            ? visibleCards.firstOrNull?.creditLimitPaise
            : null);
    final String cardScopeShort = selectedCard != null
        ? 'Card ••${selectedCard.last4}'
        : (mode == MoneyWidgetMode.cardPayday && visibleCards.isNotEmpty
            ? 'Card ••${visibleCards.first.last4}'
            : (visibleCards.length == 1
                ? 'Card ••${visibleCards.first.last4}'
                : (visibleCards.isEmpty ? 'No Cards' : '${visibleCards.length} Cards')));

    final totalDebtParts = billsRemainingPaise + unbilledCardSpendPaise;
    final int cardBilledWeight = totalDebtParts > 0
        ? ((billsRemainingPaise * 100) / totalDebtParts).round().clamp(0, 100)
        : 0;
    final int cardUnbilledWeight =
        totalDebtParts > 0 ? (100 - cardBilledWeight).clamp(0, 100) : 100;

    final closeLocal = WorkbenchTime.toLocal(
      billCycleWindow.nextCloseDate,
      now.location,
    );
    final billCloseDateLabel =
        '${closeLocal.day} ${months[closeLocal.month - 1]}';

    final paceSummary = snapshot.dailyPaceSummary;
    final String? salaryInDaysLabel = paceSummary != null
        ? '${paceSummary.daysToPayday} ${paceSummary.daysToPayday == 1 ? 'Day' : 'Days'}'
        : null;
    final String? salaryDateLabel = paceSummary != null
        ? '${paceSummary.nextPaydayDate.day} ${months[paceSummary.nextPaydayDate.month - 1]}'
        : null;

    return MoneyWidgetPayload(
      widgetId: widgetId,
      headerDateLabel: headerDateLabel,
      limitStatus: limitStatus,
      todayCombinedSpendPaise: snapshot.todayBreakdown.combinedPaise,
      todayCardSpendPaise: snapshot.todayBreakdown.cardPaise,
      todayUpiSpendPaise: snapshot.todayBreakdown.upiPaise,
      unbilledCardSpendPaise: unbilledCardSpendPaise,
      periodSpendPaise: periodSpendPaise,
      personalLimitPaise: monthlyLimitPaise,
      remainingOrOverPaise: remainingOrOver,
      isOverLimit: isOver,
      progressRatio: ratio,
      billInLabel: billCycleWindow.billInLabel,
      bankBalancePaise: bankBal,
      lowBalanceAlert: lowBalanceAlert,
      isMasked: isMasked,
      hasSelectedCard: hasSelectedCard,
      scopeLabel: scopeLabel,
      themeMode: themeMode,
      updatedAtIso: now.toUtc().toIso8601String(),
      widgetMode: mode.storageKey,
      visibleCardsCount: visibleCards.length,
      totalCardOutstandingPaise: totalOutstandingPaise,
      billsRemainingPaise: billsRemainingPaise,
      earliestDueDateLabel: earliestDueDateLabel,
      leftForMonthPaise: snapshot.commitmentEvaluation.leftForMonthPaise,
      dailyPaceAllowedPaise: paceSummary?.dailyPacePaise,
      afterCommitmentsPaise:
          snapshot.commitmentEvaluation.afterCommitmentsPaise,
      billCloseDateLabel: billCloseDateLabel,
      salaryInDaysLabel: salaryInDaysLabel,
      salaryDateLabel: salaryDateLabel,
      cardScopeShort: cardScopeShort,
      cardBilledWeight: cardBilledWeight,
      cardUnbilledWeight: cardUnbilledWeight,
      cardPlanLimitPaise: cardPlanLimitPaise,
      isEmptyCardState: isEmptyCardState,
      isPinLocked: isPinLocked ?? isMasked,
    );
  }
}

/// Persists and pushes prepared Money Widget payloads via `home_widget`.
class WidgetStateRepository {
  static const String _androidProviderName = 'MoneyWidgetProvider';
  static const String _iOSWidgetName = 'MoneyWidget';
  static const String _appGroupId = 'group.com.wisespend.app.moneywidget';

  Future<void> publishPayloads(
    List<MoneyWidgetPayload> payloads, {
    MoneyWidgetPayload? cardBillDefault,
    MoneyWidgetPayload? todayStripDefault,
    MoneyWidgetPayload? leftMonthDefault,
  }) async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return;
    }
    try {
      if (Platform.isIOS) {
        await HomeWidget.setAppGroupId(_appGroupId);
      }
      final primary = payloads.isNotEmpty ? payloads.first : null;
      if (primary != null) {
        await HomeWidget.saveWidgetData<String>(
          'money_widget_default',
          jsonEncode(primary.toNativeJson()),
        );
      }
      if (cardBillDefault != null) {
        await HomeWidget.saveWidgetData<String>(
          'widget_card_bill_default',
          jsonEncode(cardBillDefault.toNativeJson()),
        );
      }
      if (todayStripDefault != null) {
        await HomeWidget.saveWidgetData<String>(
          'widget_today_strip_default',
          jsonEncode(todayStripDefault.toNativeJson()),
        );
      }
      if (leftMonthDefault != null) {
        await HomeWidget.saveWidgetData<String>(
          'widget_left_month_default',
          jsonEncode(leftMonthDefault.toNativeJson()),
        );
      }
      for (final p in payloads) {
        await HomeWidget.saveWidgetData<String>(
          'money_widget_${p.widgetId}',
          jsonEncode(p.toNativeJson()),
        );
      }
      for (final qualified in const [
        'com.example.wise_spend.widget.MoneyWidgetProvider',
        'com.example.wise_spend.widget.CardBillWidgetProvider',
        'com.example.wise_spend.widget.TodayStripWidgetProvider',
        'com.example.wise_spend.widget.LeftMonthWidgetProvider',
      ]) {
        await HomeWidget.updateWidget(
          androidName: _androidProviderName,
          qualifiedAndroidName: qualified,
          iOSName: _iOSWidgetName,
        );
      }
    } on MissingPluginException {
      // Safe no-op in widget tests or desktop hosts without native plugin.
    } catch (_) {
      // Avoid crashing UI flows on widget platform bridge failures.
    }
  }
}

class WidgetUpdater {
  WidgetUpdater(this._repo);

  final WidgetStateRepository _repo;

  Future<List<MoneyWidgetPayload>> refreshAll({
    required LedgerResolutionSnapshot snapshot,
    required List<AccountRecord> accounts,
    required List<WidgetPlacementRow> placements,
    required tz.TZDateTime now,
    required bool isMasked,
    bool isPinLocked = false,
    required String themeMode,
    required int defaultMonthlyLimitPaise,
  }) async {
    final effectivePlacements = placements.isEmpty
        ? [
            WidgetPlacementRow(
              widgetId: 0,
              cardAccountId: null,
              monthlyLimitPaise: defaultMonthlyLimitPaise,
              statementDayOverride: null,
              lowBalanceThresholdPaise:
                  WidgetStateLoader.defaultLowBalanceThresholdPaise,
              widgetMode: MoneyWidgetMode.summary.storageKey,
              ownerToken: 'default',
              updatedAt: now.toUtc(),
            ),
          ]
        : placements;

    final payloads = effectivePlacements.map((p) {
      return WidgetStateLoader.buildPayload(
        widgetId: p.widgetId,
        snapshot: snapshot,
        accounts: accounts,
        transactions: snapshot.resolvedTransactions,
        now: now,
        isMasked: isMasked,
        isPinLocked: isPinLocked,
        mode: MoneyWidgetMode.fromStorage(p.widgetMode),
        themeMode: themeMode,
        selectedCardAccountId: p.cardAccountId,
        monthlyLimitPaise: p.monthlyLimitPaise ?? defaultMonthlyLimitPaise,
        statementDayOverride: p.statementDayOverride,
        lowBalanceThresholdPaise: p.lowBalanceThresholdPaise,
      );
    }).toList(growable: false);

    final cardBillDefault = WidgetStateLoader.buildPayload(
      widgetId: -2,
      snapshot: snapshot,
      accounts: accounts,
      transactions: snapshot.resolvedTransactions,
      now: now,
      isMasked: isMasked,
      isPinLocked: isPinLocked,
      mode: MoneyWidgetMode.cardPayday,
      themeMode: themeMode,
      monthlyLimitPaise: defaultMonthlyLimitPaise,
    );
    final todayStripDefault = WidgetStateLoader.buildPayload(
      widgetId: -3,
      snapshot: snapshot,
      accounts: accounts,
      transactions: snapshot.resolvedTransactions,
      now: now,
      isMasked: isMasked,
      isPinLocked: isPinLocked,
      mode: MoneyWidgetMode.summary,
      themeMode: themeMode,
      monthlyLimitPaise: defaultMonthlyLimitPaise,
    );
    final leftMonthDefault = WidgetStateLoader.buildPayload(
      widgetId: -4,
      snapshot: snapshot,
      accounts: accounts,
      transactions: snapshot.resolvedTransactions,
      now: now,
      isMasked: isMasked,
      isPinLocked: isPinLocked,
      mode: MoneyWidgetMode.leftForMonth,
      themeMode: themeMode,
      monthlyLimitPaise: defaultMonthlyLimitPaise,
    );

    await _repo.publishPayloads(
      payloads,
      cardBillDefault: cardBillDefault,
      todayStripDefault: todayStripDefault,
      leftMonthDefault: leftMonthDefault,
    );
    return payloads;
  }
}
