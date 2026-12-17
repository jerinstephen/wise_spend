import 'package:timezone/timezone.dart' as tz;

import '../../core/time_utils.dart';
import '../models/financial_models.dart';
import '../parsers/sms_transaction_parser.dart';
import 'spending_ledger.dart';

class UnlabelledPayeeGroup {
  const UnlabelledPayeeGroup({
    required this.payee,
    required this.transactionIds,
    required this.paymentCount,
    required this.totalPaise,
    required this.averagePaise,
    required this.latestEntries,
    required this.suggestedCategory,
    required this.guessReason,
    required this.isHighConfidence,
  });

  final String payee;
  final List<String> transactionIds;
  final int paymentCount;
  final int totalPaise;
  final int averagePaise;
  final List<({DateTime effectiveAt, int amountPaise})> latestEntries;
  final String suggestedCategory;
  final String guessReason;
  final bool isHighConfidence;
}

class MonthlyLabelProgress {
  const MonthlyLabelProgress({
    required this.totalSpendPaise,
    required this.labelledPaise,
    required this.unlabelledPaise,
    required this.labelledPercent,
    required this.unlabelledPercent,
  });

  final int totalSpendPaise;
  final int labelledPaise;
  final int unlabelledPaise;
  final int labelledPercent;
  final int unlabelledPercent;
}

class DailyPaceSummary {
  const DailyPaceSummary({
    required this.daysToPayday,
    required this.nextPaydayDate,
    required this.bankCashPaise,
    required this.billsAndEmisPaise,
    required this.savingsToProtectPaise,
    required this.freeToSpendPaise,
    required this.dailyPacePaise,
    required this.spentTodayPaise,
    required this.spentYesterdayPaise,
    required this.leftTodayPaise,
  });

  final int daysToPayday;
  final tz.TZDateTime nextPaydayDate;
  final int? bankCashPaise;
  final int billsAndEmisPaise;
  final int savingsToProtectPaise;
  final int? freeToSpendPaise;
  final int? dailyPacePaise;
  final int spentTodayPaise;
  final int spentYesterdayPaise;
  final int? leftTodayPaise;
}

/// Pure Dart planner for Category Batch Labeling, % Labelled metrics, and Daily Pace.
class CategoryBatchPlanner {
  const CategoryBatchPlanner._();

  static const List<String> defaultCategories = [
    'Food',
    'Groceries',
    'Shopping',
    'Transport',
    'Bills & Utilities',
    'Subscriptions',
    'Health',
    'Family',
    'Rent',
    'Entertainment',
    'General Spend',
  ];

  static bool isGenericCategory(String category) {
    final c = category.trim().toLowerCase();
    return c.isEmpty ||
        c == 'general spend' ||
        c == 'payments' ||
        c == 'uncategorized';
  }

  static List<UnlabelledPayeeGroup> buildUnlabelledGroups({
    required Iterable<FinancialTransaction> transactions,
    required Iterable<PayeeRule> payeeRules,
  }) {
    final byPayee = <String, List<FinancialTransaction>>{};
    for (final t in transactions) {
      if (!t.isEligiblePersonalSpend) continue;
      if (t.hasExplicitUserChoice && !isGenericCategory(t.category)) continue;
      if (!isGenericCategory(t.category)) continue;
      final key = t.payee.trim();
      if (key.isEmpty) continue;
      byPayee.putIfAbsent(key, () => <FinancialTransaction>[]).add(t);
    }

    final rulesList = payeeRules.toList(growable: false);
    final groups = <UnlabelledPayeeGroup>[];

    for (final entry in byPayee.entries) {
      final list = entry.value
        ..sort((a, b) => b.effectiveAt.compareTo(a.effectiveAt));
      final totalPaise =
          list.fold<int>(0, (s, t) => s + t.effectivePersonalAmountPaise);
      final count = list.length;
      final avgPaise = count > 0 ? totalPaise ~/ count : 0;

      // Guess suggested category from PayeeRules first, then keyword inference
      String? ruleCat;
      for (final r in rulesList) {
        if (entry.key.toLowerCase().contains(r.payeePattern.toLowerCase()) &&
            !isGenericCategory(r.category)) {
          ruleCat = r.category;
          break;
        }
      }
      final inferred = SmsTransactionParser.inferCategory(
        payee: entry.key,
        body: '',
        flow: FlowType.spend,
      );
      final normalizedInferred =
          inferred == 'Food & Dining' ? 'Food' : inferred;

      final String suggested;
      final String reason;
      final bool highConfidence;
      if (ruleCat != null) {
        suggested = ruleCat;
        reason = 'Guessed From Your Payee Rules.';
        highConfidence = true;
      } else if (!isGenericCategory(normalizedInferred)) {
        suggested = normalizedInferred;
        reason = 'Guessed From The Payee Name.';
        highConfidence = true;
      } else {
        suggested = 'Food';
        reason = 'Needs Your Confirmation To Label Future Payments.';
        highConfidence = false;
      }

      groups.add(
        UnlabelledPayeeGroup(
          payee: entry.key,
          transactionIds: list.map((t) => t.id).toList(growable: false),
          paymentCount: count,
          totalPaise: totalPaise,
          averagePaise: avgPaise,
          latestEntries: list
              .take(3)
              .map((t) => (
                    effectiveAt: t.effectiveAt,
                    amountPaise: t.effectivePersonalAmountPaise,
                  ))
              .toList(growable: false),
          suggestedCategory: suggested,
          guessReason: reason,
          isHighConfidence: highConfidence,
        ),
      );
    }

    groups.sort((a, b) {
      final totalCmp = b.totalPaise.compareTo(a.totalPaise);
      if (totalCmp != 0) return totalCmp;
      final cntCmp = b.paymentCount.compareTo(a.paymentCount);
      if (cntCmp != 0) return cntCmp;
      return a.payee.compareTo(b.payee);
    });
    return groups;
  }

  static MonthlyLabelProgress monthlyLabelProgress({
    required Iterable<FinancialTransaction> transactions,
    required tz.Location location,
    required tz.TZDateTime monthStart,
    required tz.TZDateTime monthEnd,
  }) {
    var total = 0;
    var unlabelled = 0;
    for (final t in transactions) {
      if (!t.isEligiblePersonalSpend) continue;
      final local = WorkbenchTime.toLocal(t.effectiveAt, location);
      if (local.isBefore(monthStart) || !local.isBefore(monthEnd)) continue;
      final amt = t.effectivePersonalAmountPaise;
      total += amt;
      if (isGenericCategory(t.category)) {
        unlabelled += amt;
      }
    }
    final labelled = total - unlabelled;
    final labelledPct = total > 0 ? (labelled * 100) ~/ total : 100;
    final unlabelledPct = total > 0 ? 100 - labelledPct : 0;

    return MonthlyLabelProgress(
      totalSpendPaise: total,
      labelledPaise: labelled,
      unlabelledPaise: unlabelled,
      labelledPercent: labelledPct,
      unlabelledPercent: unlabelledPct,
    );
  }

  static DailyPaceSummary computeDailyPace({
    required Iterable<FinancialTransaction> transactions,
    required tz.TZDateTime now,
    required int? bankCashPaise,
    required int billsAndEmisPaise,
    required int savingsToProtectPaise,
    DateTime? configuredPaydayUtc,
    int? fallbackWeeklyLimitPaise,
  }) {
    final todayStart = WorkbenchTime.startOfDay(now);
    final tomorrowStart =
        tz.TZDateTime(now.location, now.year, now.month, now.day + 1);
    final yesterdayStart =
        tz.TZDateTime(now.location, now.year, now.month, now.day - 1);

    final spentToday = SpendingLedger.totalPersonalSpendPaise(
      transactions,
      location: now.location,
      startInclusive: todayStart,
      endExclusive: tomorrowStart,
    );
    final spentYesterday = SpendingLedger.totalPersonalSpendPaise(
      transactions,
      location: now.location,
      startInclusive: yesterdayStart,
      endExclusive: todayStart,
    );

    final nextMonthEnd = WorkbenchTime.nextMonthStart(
      now.location,
      now.year,
      now.month,
    );
    final defaultPayday = tz.TZDateTime(
      now.location,
      nextMonthEnd.year,
      nextMonthEnd.month,
      nextMonthEnd.day - 1,
    );
    final paydayLocal = configuredPaydayUtc != null
        ? WorkbenchTime.startOfDay(
            WorkbenchTime.toLocal(configuredPaydayUtc, now.location),
          )
        : defaultPayday;

    final rawDays = paydayLocal.difference(todayStart).inDays;
    final daysToPayday = rawDays < 1 ? 1 : rawDays;

    int? freeToSpend;
    int? dailyPace;
    if (bankCashPaise != null) {
      freeToSpend = bankCashPaise - billsAndEmisPaise - savingsToProtectPaise;
      dailyPace = freeToSpend > 0 ? freeToSpend ~/ daysToPayday : 0;
    } else if (fallbackWeeklyLimitPaise != null && fallbackWeeklyLimitPaise > 0) {
      dailyPace = fallbackWeeklyLimitPaise ~/ 7;
    }

    final leftToday = dailyPace != null ? dailyPace - spentToday : null;

    return DailyPaceSummary(
      daysToPayday: daysToPayday,
      nextPaydayDate: paydayLocal,
      bankCashPaise: bankCashPaise,
      billsAndEmisPaise: billsAndEmisPaise,
      savingsToProtectPaise: savingsToProtectPaise,
      freeToSpendPaise: freeToSpend,
      dailyPacePaise: dailyPace,
      spentTodayPaise: spentToday,
      spentYesterdayPaise: spentYesterday,
      leftTodayPaise: leftToday,
    );
  }
}
