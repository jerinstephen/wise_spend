import 'package:timezone/timezone.dart' as tz;

import '../../core/time_utils.dart';
import '../models/financial_models.dart';

class AccountBalanceSummary {
  const AccountBalanceSummary({
    required this.account,
    required this.balancePaise,
    required this.latestObservation,
    required this.usedManualFallback,
    required this.appliedMovementsCount,
    this.previousObservation,
    this.changeSincePreviousReportPaise,
    this.balanceHistory = const [],
    this.matchedTransactions = const [],
    this.usedNewerManualOverride = false,
  });

  final AccountRecord account;
  final int? balancePaise;
  final BalanceObservation? latestObservation;
  final BalanceObservation? previousObservation;
  final int? changeSincePreviousReportPaise;
  final List<BalanceObservation> balanceHistory;
  final List<FinancialTransaction> matchedTransactions;
  final bool usedManualFallback;
  final bool usedNewerManualOverride;
  final int appliedMovementsCount;
}

class BankBalanceResult {
  const BankBalanceResult({
    required this.combinedBalancePaise,
    required this.perAccount,
    required this.usedManualFallback,
  });

  /// Null when no eligible bank balance or manual fallback exists.
  /// Preserves distinction between unknown (`null`) and confirmed zero (`0`).
  final int? combinedBalancePaise;
  final List<AccountBalanceSummary> perAccount;
  final bool usedManualFallback;

  bool get isAvailable => combinedBalancePaise != null;
}

/// Pure Dart bank balance reconciliation engine.
///
/// - Drops unidentified (`0000`) accounts when the same bank has a numbered account.
/// - Sorts accounts alphabetically by bank + last 4 digits.
/// - Groups snapshots by bank + last 4 digits and keeps the newest snapshot per day.
/// - Applies deduplicated signed movements strictly later than the latest daily snapshot.
/// - Respects per-account manual balance overrides when newer than the latest SMS or when no SMS exists.
class BankBalances {
  const BankBalances._();

  static BankBalanceResult compute({
    required Iterable<AccountRecord> accounts,
    required Iterable<BalanceObservation> observations,
    required Iterable<FinancialTransaction> transactions,
    tz.Location? location,
  }) {
    final loc = location ?? WorkbenchTime.istLocation();
    final rawBankAccounts = accounts
        .where((a) => a.kind == AccountKind.bank && a.isIncluded)
        .toList(growable: false);

    // Identify banks that already have at least one numbered account (last4 != '0000').
    final banksWithKnownLast4 = <String>{};
    for (final a in rawBankAccounts) {
      if (_hasKnownLast4(a.last4)) {
        banksWithKnownLast4.add(a.institution.trim().toUpperCase());
      }
    }

    // Drop unidentified accounts for banks that have a numbered account, then sort alphabetically.
    final eligibleBankAccounts = rawBankAccounts.where((a) {
      if (_hasKnownLast4(a.last4)) return true;
      return !banksWithKnownLast4.contains(a.institution.trim().toUpperCase());
    }).toList()
      ..sort((a, b) {
        final instCmp = a.institution
            .toLowerCase()
            .compareTo(b.institution.toLowerCase());
        if (instCmp != 0) return instCmp;
        final last4Cmp = a.last4.compareTo(b.last4);
        if (last4Cmp != 0) return last4Cmp;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    // Group observations per account by local calendar day; keep newest per day.
    final dailyWinnersByAccount = <String, Map<String, BalanceObservation>>{};
    for (final obs in observations) {
      if (!obs.isValid) continue;
      // Ignore observations that carry only card credit info without bank balance.
      if (obs.balancePaise == 0 &&
          (obs.availableCreditPaise != null ||
              obs.reportedOutstandingPaise != null)) {
        continue;
      }
      final localDay = WorkbenchTime.toLocal(obs.observedAt, loc);
      final dayKey =
          '${localDay.year}-${localDay.month.toString().padLeft(2, '0')}-${localDay.day.toString().padLeft(2, '0')}';
      final accountDays = dailyWinnersByAccount.putIfAbsent(
        obs.accountId,
        () => <String, BalanceObservation>{},
      );
      final existing = accountDays[dayKey];
      if (existing == null || obs.observedAt.isAfter(existing.observedAt)) {
        accountDays[dayKey] = obs;
      }
    }

    // Ordered daily snapshots (oldest -> newest) per account.
    final historyByAccount = <String, List<BalanceObservation>>{};
    for (final entry in dailyWinnersByAccount.entries) {
      final list = entry.value.values.toList()
        ..sort((a, b) => a.observedAt.compareTo(b.observedAt));
      historyByAccount[entry.key] = list;
    }

    final activeTxns =
        transactions.where((t) => !t.isDuplicate).toList(growable: false);

    final summaries = <AccountBalanceSummary>[];
    var combinedTotal = 0;
    var hasAnyBalance = false;
    var anyManualUsed = false;

    for (final account in eligibleBankAccounts) {
      final history =
          historyByAccount[account.id] ?? const <BalanceObservation>[];
      final latestObs = history.isNotEmpty ? history.last : null;
      final prevObs = history.length >= 2 ? history[history.length - 2] : null;

      final matchedTxns = activeTxns
          .where(
            (t) =>
                t.accountId == account.id ||
                (t.linkedAccountId == account.id &&
                    t.flow == FlowType.transfer),
          )
          .toList()
        ..sort((a, b) => b.effectiveAt.compareTo(a.effectiveAt));

      final hasNewerManual = account.manualBalancePaise != null &&
          (latestObs == null ||
              (account.manualBalanceUpdatedAt != null &&
                  account.manualBalanceUpdatedAt!
                      .isAfter(latestObs.observedAt)));

      if (hasNewerManual) {
        final bal = account.manualBalancePaise!;
        hasAnyBalance = true;
        anyManualUsed = true;
        combinedTotal += bal;
        summaries.add(
          AccountBalanceSummary(
            account: account,
            balancePaise: bal,
            latestObservation: latestObs,
            previousObservation: prevObs,
            changeSincePreviousReportPaise:
                prevObs != null ? bal - prevObs.balancePaise : null,
            balanceHistory: history,
            matchedTransactions: matchedTxns,
            usedManualFallback: true,
            usedNewerManualOverride: latestObs != null,
            appliedMovementsCount: 0,
          ),
        );
        continue;
      }

      if (latestObs == null) {
        summaries.add(
          AccountBalanceSummary(
            account: account,
            balancePaise: null,
            latestObservation: null,
            previousObservation: null,
            changeSincePreviousReportPaise: null,
            balanceHistory: history,
            matchedTransactions: matchedTxns,
            usedManualFallback: false,
            appliedMovementsCount: 0,
          ),
        );
        continue;
      }

      var running = latestObs.balancePaise;
      var movementCount = 0;

      for (final txn in activeTxns) {
        if (!txn.effectiveAt.isAfter(latestObs.observedAt)) {
          continue;
        }
        if (txn.accountId == account.id) {
          running += txn.signedMovementPaise;
          movementCount++;
        } else if (txn.linkedAccountId == account.id &&
            txn.flow == FlowType.transfer) {
          running -= txn.signedMovementPaise;
          movementCount++;
        }
      }

      hasAnyBalance = true;
      combinedTotal += running;
      summaries.add(
        AccountBalanceSummary(
          account: account,
          balancePaise: running,
          latestObservation: latestObs,
          previousObservation: prevObs,
          changeSincePreviousReportPaise:
              prevObs != null ? running - prevObs.balancePaise : null,
          balanceHistory: history,
          matchedTransactions: matchedTxns,
          usedManualFallback: false,
          appliedMovementsCount: movementCount,
        ),
      );
    }

    return BankBalanceResult(
      combinedBalancePaise: hasAnyBalance ? combinedTotal : null,
      perAccount: summaries,
      usedManualFallback: anyManualUsed,
    );
  }

  static bool _hasKnownLast4(String last4) {
    final trimmed = last4.trim();
    return trimmed.isNotEmpty && trimmed != '0000';
  }
}
