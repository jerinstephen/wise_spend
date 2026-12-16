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

  /// Serializes safely for native Android/iOS widget rendering.
  /// When [isMasked] is true (PIN lock or hidden amounts), NO numeric amounts,
  /// progress ratios, limit alerts, or balance alerts are leaked in the payload.
  Map<String, dynamic> toNativeJson() {
    if (isMasked) {
      return {
        'widgetId': widgetId,
        'headerDateLabel': headerDateLabel,
        'limitStatus': 'Locked',
        'todayDisplay': '••••',
        'todaySplitDisplay': 'Card •••• · UPI ••••',
        'unbilledDisplay': '••••',
        'periodSpendDisplay': '••••',
        'limitDisplay': '••••',
        'remainingDisplay': 'Unlock To View',
        'isOverLimit': false,
        'progressRatio': 0.0,
        'billInLabel': '••',
        'bankBalanceDisplay': '••••',
        'lowBalanceAlert': false,
        'isMasked': true,
        'hasSelectedCard': hasSelectedCard,
        'scopeLabel': scopeLabel,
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

    return {
      'widgetId': widgetId,
      'headerDateLabel': headerDateLabel,
      'limitStatus': limitStatus.label,
      'todayCombinedSpendPaise': todayCombinedSpendPaise,
      'todayDisplay': MoneyFormat.formatPaise(
        todayCombinedSpendPaise,
        useTrueMinusForPositive: true,
      ),
      'todaySplitDisplay':
          'Card ${MoneyFormat.formatPaise(todayCardSpendPaise, useTrueMinusForPositive: true)} · UPI ${MoneyFormat.formatPaise(todayUpiSpendPaise, useTrueMinusForPositive: true)}',
      'unbilledDisplay': MoneyFormat.formatPaise(
        unbilledCardSpendPaise,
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
      'billInLabel': billInLabel,
      'bankBalanceDisplay': bankBalancePaise != null
          ? MoneyFormat.formatPaise(bankBalancePaise!)
          : 'Unavailable',
      'lowBalanceAlert': lowBalanceAlert,
      'isMasked': false,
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
    String? selectedCardAccountId,
    int? monthlyLimitPaise,
    int? statementDayOverride,
    int lowBalanceThresholdPaise = defaultLowBalanceThresholdPaise,
  }) {
    final cards = accounts
        .where((a) => a.kind == AccountKind.creditCard && a.isIncluded)
        .toList(growable: false);
    final selectedCard = selectedCardAccountId != null
        ? cards.where((c) => c.id == selectedCardAccountId).firstOrNull
        : null;

    final hasSelectedCard = selectedCardAccountId == null
        ? cards.isNotEmpty
        : selectedCard != null;

    final int periodSpendPaise;
    final int unbilledCardSpendPaise;
    final StatementCycleWindow billCycleWindow;
    final String scopeLabel;

    if (selectedCard != null) {
      scopeLabel = selectedCard.name;
      final cardSnap = CardAccounts.evaluateCards(
        accounts: [selectedCard],
        transactions: transactions,
        asOf: now,
        statementDayOverrides: statementDayOverride != null
            ? {selectedCard.id: statementDayOverride}
            : null,
      ).first;
      periodSpendPaise = cardSnap.unbilledChargesPaise;
      unbilledCardSpendPaise = cardSnap.unbilledChargesPaise;
      billCycleWindow = cardSnap.cycleWindow;
    } else {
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
    );
  }
}

/// Persists and pushes prepared Money Widget payloads via `home_widget`.
class WidgetStateRepository {
  static const String _androidProviderName = 'MoneyWidgetProvider';
  static const String _iOSWidgetName = 'MoneyWidget';
  static const String _appGroupId = 'group.com.wisespend.app.moneywidget';

  Future<void> publishPayloads(List<MoneyWidgetPayload> payloads) async {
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
      for (final p in payloads) {
        await HomeWidget.saveWidgetData<String>(
          'money_widget_${p.widgetId}',
          jsonEncode(p.toNativeJson()),
        );
      }
      await HomeWidget.updateWidget(
        androidName: _androidProviderName,
        qualifiedAndroidName: 'com.example.wise_spend.widget.MoneyWidgetProvider',
        iOSName: _iOSWidgetName,
      );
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
        themeMode: themeMode,
        selectedCardAccountId: p.cardAccountId,
        monthlyLimitPaise: p.monthlyLimitPaise ?? defaultMonthlyLimitPaise,
        statementDayOverride: p.statementDayOverride,
        lowBalanceThresholdPaise: p.lowBalanceThresholdPaise,
      );
    }).toList(growable: false);

    await _repo.publishPayloads(payloads);
    return payloads;
  }
}
