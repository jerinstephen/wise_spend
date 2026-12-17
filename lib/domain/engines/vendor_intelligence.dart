import 'package:timezone/timezone.dart' as tz;

import '../../core/time_utils.dart';
import '../models/financial_models.dart';

/// Offline vendor normalization and recurring EMI / bill forecast engine.
class VendorIntelligence {
  const VendorIntelligence._();

  static String normalizeKey(String raw) {
    var s = raw.trim().toLowerCase();
    s = s.replaceFirst(RegExp(r'^vpa:\s*'), '');
    if (s.contains('@')) {
      s = s.split('@').first;
    }
    return s.replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  static VendorEntry? matchVendor(
    String payee,
    Map<String, VendorEntry> catalogByKey,
  ) {
    if (catalogByKey.isEmpty) return null;
    final key = normalizeKey(payee);
    if (key.isEmpty) return null;

    final exact = catalogByKey[key];
    if (exact != null) return exact;

    // Best longest alias contained inside payee (e.g., 'mcdonalds' inside
    // 'mcdonalds123', 'spotifyindia' inside 'spotifyindiapvtltd').
    VendorEntry? best;
    var bestLen = 0;
    for (final entry in catalogByKey.entries) {
      final alias = entry.key;
      if (alias.length < 4) continue;
      if (key.contains(alias) && alias.length > bestLen) {
        best = entry.value;
        bestLen = alias.length;
      }
    }
    return best;
  }

  /// Applies vendor display normalization & category/flow inference cleanly
  /// while strictly preserving manual user choices (`hasExplicitUserChoice`)
  /// and excluded / not-me / transfer flows.
  static FinancialTransaction normalizeTransaction(
    FinancialTransaction txn,
    Map<String, VendorEntry> catalogByKey,
  ) {
    if (txn.hasExplicitUserChoice ||
        catalogByKey.isEmpty ||
        txn.flow == FlowType.excluded ||
        txn.flow == FlowType.notMe ||
        txn.flow == FlowType.transfer) {
      return txn;
    }
    final match = matchVendor(txn.payee, catalogByKey);
    if (match == null) return txn;

    // Preserve incoming credits unless vendor explicitly identifies card repayment.
    final resolvedFlow =
        (!txn.isDebit && match.flow != FlowType.repayment)
            ? txn.flow
            : match.flow;

    return txn.copyWith(
      payee: match.name,
      category: match.category,
      flow: resolvedFlow,
    );
  }

  /// Detects recurring EMIs, subscriptions, AutoPay bills, and user-marked monthly
  /// vendors from historical SMS transactions without inventing false duplicates.
  static List<RecurringBillForecast> detectRecurringBills({
    required Iterable<FinancialTransaction> transactions,
    required Map<String, VendorEntry> catalogByKey,
    required Iterable<CommitmentItem> existingCommitments,
    required tz.TZDateTime asOf,
  }) {
    final activeTxns = transactions
        .where(
          (t) =>
              !t.isDuplicate &&
              t.isDebit &&
              t.flow != FlowType.excluded &&
              t.flow != FlowType.notMe &&
              t.flow != FlowType.transfer &&
              t.amountPaise > 0,
        )
        .toList()
      ..sort((a, b) => a.effectiveAt.compareTo(b.effectiveAt));

    final byKey = <String, List<FinancialTransaction>>{};
    for (final t in activeTxns) {
      final key = normalizeKey(t.payee);
      if (key.length < 3) continue;
      byKey.putIfAbsent(key, () => <FinancialTransaction>[]).add(t);
    }

    final committedKeys = <String>{};
    for (final c in existingCommitments) {
      if (!c.isIncluded && !c.isReminderOnly) continue;
      committedKeys.add(normalizeKey(c.title));
    }

    final todayStart = WorkbenchTime.startOfDay(asOf);
    final forecasts = <RecurringBillForecast>[];

    for (final entry in byKey.entries) {
      final key = entry.key;
      final group = entry.value;
      final vendor = matchVendor(group.last.payee, catalogByKey);
      final distinctMonths = group
          .map((t) {
            final l = WorkbenchTime.toLocal(t.effectiveAt, asOf.location);
            return '${l.year}-${l.month}';
          })
          .toSet();

      final isUserMonthly = vendor?.isMonthlyCommitment ?? false;
      final isRecurringCandidate = distinctMonths.length >= 2 || isUserMonthly;
      if (!isRecurringCandidate) continue;

      final latest = group.last;
      final latestLocal = WorkbenchTime.toLocal(latest.effectiveAt, asOf.location);

      // Compute median-ish typical amount (latest when consistent, else average).
      final recentAmounts =
          group.reversed.take(3).map((e) => e.amountPaise).toList();
      final typicalPaise = recentAmounts.length == 1
          ? recentAmounts.first
          : (recentAmounts.reduce((a, b) => a + b) ~/ recentAmounts.length);

      final dueDayRaw = vendor?.defaultDueDay ?? latestLocal.day;
      var targetYear = asOf.year;
      var targetMonth = asOf.month;
      var clampedDay = WorkbenchTime.clampDay(targetYear, targetMonth, dueDayRaw);
      var candidateLocal = tz.TZDateTime(
        asOf.location,
        targetYear,
        targetMonth,
        clampedDay,
        12,
      );

      // If this month's occurrence is already past OR already paid this month, roll next month.
      final paidThisMonth = latestLocal.year == asOf.year &&
          latestLocal.month == asOf.month;
      if (candidateLocal.isBefore(todayStart) || paidThisMonth) {
        targetMonth = asOf.month == 12 ? 1 : asOf.month + 1;
        targetYear = asOf.month == 12 ? asOf.year + 1 : asOf.year;
        clampedDay = WorkbenchTime.clampDay(targetYear, targetMonth, dueDayRaw);
        candidateLocal = tz.TZDateTime(
          asOf.location,
          targetYear,
          targetMonth,
          clampedDay,
          12,
        );
      }

      final cat = vendor?.category ?? latest.category;
      final title = vendor?.name ?? latest.payee;
      final String tag;
      if (cat == 'Subscriptions') {
        tag = 'Monthly Subscription';
      } else if (cat == 'Utilities' || cat == 'Bills & Utilities') {
        tag = 'AutoPay';
      } else {
        tag = 'Recurring · Estimated';
      }

      final normTitleKey = normalizeKey(title);
      final alreadyCommitted = committedKeys.any(
        (ck) =>
            ck == key ||
            ck == normTitleKey ||
            (ck.length >= 4 &&
                (ck.contains(normTitleKey) || normTitleKey.contains(ck))),
      );

      forecasts.add(
        RecurringBillForecast(
          title: title,
          vendorKey: key,
          category: cat,
          estimatedPaise: typicalPaise,
          expectedDueAt: candidateLocal.toUtc(),
          sourceTag: tag,
          occurrenceCount: group.length,
          isEstimated: true,
          alreadyCommitted: alreadyCommitted,
        ),
      );
    }

    forecasts.sort((a, b) => a.expectedDueAt.compareTo(b.expectedDueAt));
    return forecasts;
  }
}
