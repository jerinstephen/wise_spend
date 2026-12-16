import 'package:timezone/timezone.dart' as tz;
import '../../core/time_utils.dart';
import '../models/financial_models.dart';

class TopSpendRow {
  const TopSpendRow({
    required this.transaction,
    required this.dayOfMonth,
    required this.payee,
    required this.personalAmountPaise,
  });

  final FinancialTransaction transaction;
  final int dayOfMonth;
  final String payee;
  final int personalAmountPaise;
}

class TodayWidgetSpendBreakdown {
  const TodayWidgetSpendBreakdown({
    required this.cardPaise,
    required this.upiPaise,
  });

  final int cardPaise;
  final int upiPaise;

  int get combinedPaise => cardPaise + upiPaise;
}

/// Pure Dart spending engine for personal spend, category totals, and Top 10 Spends.
class SpendingLedger {
  const SpendingLedger._();

  static int totalPersonalSpendPaise(
    Iterable<FinancialTransaction> transactions, {
    tz.Location? location,
    tz.TZDateTime? startInclusive,
    tz.TZDateTime? endExclusive,
    Set<String>? categories,
    Set<PaymentMethod>? paymentMethods,
    bool includeCardFundedUpi = true,
  }) {
    var total = 0;
    final loc = location ?? WorkbenchTime.istLocation();
    for (final txn in transactions) {
      if (!txn.isEligiblePersonalSpend) continue;
      if (categories != null &&
          categories.isNotEmpty &&
          !categories.contains(txn.category)) {
        continue;
      }
      if (paymentMethods != null && paymentMethods.isNotEmpty) {
        final effectiveMethod =
            (includeCardFundedUpi && txn.isCardFundedUpi)
                ? PaymentMethod.creditCard
                : txn.paymentMethod;
        if (!paymentMethods.contains(effectiveMethod)) {
          continue;
        }
      }
      if (startInclusive != null || endExclusive != null) {
        final localTime = WorkbenchTime.toLocal(txn.effectiveAt, loc);
        if (startInclusive != null && localTime.isBefore(startInclusive)) {
          continue;
        }
        if (endExclusive != null && !localTime.isBefore(endExclusive)) {
          continue;
        }
      }
      total += txn.effectivePersonalAmountPaise;
    }
    return total;
  }

  /// Category breakdown in paise, sorted highest spend first.
  static Map<String, int> spendByCategory(
    Iterable<FinancialTransaction> transactions, {
    required tz.Location location,
    required tz.TZDateTime startInclusive,
    required tz.TZDateTime endExclusive,
  }) {
    final sums = <String, int>{};
    for (final txn in transactions) {
      if (!txn.isEligiblePersonalSpend) continue;
      final localTime = WorkbenchTime.toLocal(txn.effectiveAt, location);
      if (localTime.isBefore(startInclusive) || !localTime.isBefore(endExclusive)) {
        continue;
      }
      sums[txn.category] =
          (sums[txn.category] ?? 0) + txn.effectivePersonalAmountPaise;
    }
    final entries = sums.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        return cmp != 0 ? cmp : a.key.compareTo(b.key);
      });
    return Map<String, int>.fromEntries(entries);
  }

  /// Computes today's card and direct-bank UPI spending for Money Widget.
  /// Card-funded UPI is counted once under card spending.
  static TodayWidgetSpendBreakdown widgetTodayCardAndUpi(
    Iterable<FinancialTransaction> transactions, {
    required tz.TZDateTime now,
  }) {
    final dayStart = WorkbenchTime.startOfDay(now);
    final nextDay = tz.TZDateTime(
      now.location,
      dayStart.year,
      dayStart.month,
      dayStart.day + 1,
    );

    var cardPaise = 0;
    var upiPaise = 0;

    for (final txn in transactions) {
      if (!txn.isEligiblePersonalSpend) continue;
      final localTime = WorkbenchTime.toLocal(txn.effectiveAt, now.location);
      if (localTime.isBefore(dayStart) || !localTime.isBefore(nextDay)) {
        continue;
      }
      if (txn.paymentMethod == PaymentMethod.creditCard || txn.isCardFundedUpi) {
        cardPaise += txn.effectivePersonalAmountPaise;
      } else if (txn.paymentMethod == PaymentMethod.upi) {
        upiPaise += txn.effectivePersonalAmountPaise;
      }
    }

    return TodayWidgetSpendBreakdown(cardPaise: cardPaise, upiPaise: upiPaise);
  }

  /// Computes the Top 10 Spends for a calendar month.
  ///
  /// Ordering: highest personal amount first, then newer effectiveAt, then
  /// ascending fingerprint. Repeated purchases at the same merchant stay separate.
  static List<TopSpendRow> top10Spends(
    Iterable<FinancialTransaction> transactions, {
    required int year,
    required int month,
    required tz.Location location,
  }) {
    final monthStart = WorkbenchTime.startOfMonth(location, year, month);
    final monthEnd = WorkbenchTime.nextMonthStart(location, year, month);

    final eligible = <({FinancialTransaction txn, tz.TZDateTime local})>[];
    for (final txn in transactions) {
      if (!txn.isEligiblePersonalSpend) continue;
      final localTime = WorkbenchTime.toLocal(txn.effectiveAt, location);
      if (localTime.isBefore(monthStart) || !localTime.isBefore(monthEnd)) {
        continue;
      }
      eligible.add((txn: txn, local: localTime));
    }

    eligible.sort((a, b) {
      final amountCmp = b.txn.effectivePersonalAmountPaise
          .compareTo(a.txn.effectivePersonalAmountPaise);
      if (amountCmp != 0) return amountCmp;

      final timeCmp = b.txn.effectiveAt.compareTo(a.txn.effectiveAt);
      if (timeCmp != 0) return timeCmp;

      return a.txn.fingerprint.compareTo(b.txn.fingerprint);
    });

    return eligible.take(10).map((entry) {
      return TopSpendRow(
        transaction: entry.txn,
        dayOfMonth: entry.local.day,
        payee: entry.txn.payee,
        personalAmountPaise: entry.txn.effectivePersonalAmountPaise,
      );
    }).toList(growable: false);
  }
}
