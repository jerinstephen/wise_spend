import '../models/financial_models.dart';

class AccountBalanceSummary {
  const AccountBalanceSummary({
    required this.account,
    required this.balancePaise,
    required this.latestObservation,
    required this.usedManualFallback,
    required this.appliedMovementsCount,
  });

  final AccountRecord account;
  final int? balancePaise;
  final BalanceObservation? latestObservation;
  final bool usedManualFallback;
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
/// For each eligible bank account:
/// - Starts with the latest valid BalanceObservation.
/// - Applies deduplicated signed movements strictly later than that observation.
/// - Uses manual fallback only when no eligible bank observation is available.
class BankBalances {
  const BankBalances._();

  static BankBalanceResult compute({
    required Iterable<AccountRecord> accounts,
    required Iterable<BalanceObservation> observations,
    required Iterable<FinancialTransaction> transactions,
  }) {
    final eligibleBankAccounts = accounts
        .where((a) => a.kind == AccountKind.bank && a.isIncluded)
        .toList(growable: false);

    final validObsByAccount = <String, BalanceObservation>{};
    for (final obs in observations) {
      if (!obs.isValid) continue;
      final existing = validObsByAccount[obs.accountId];
      if (existing == null || obs.observedAt.isAfter(existing.observedAt)) {
        validObsByAccount[obs.accountId] = obs;
      }
    }

    final activeTxns =
        transactions.where((t) => !t.isDuplicate).toList(growable: false);

    final summaries = <AccountBalanceSummary>[];
    var observedTotal = 0;
    var hasAnyObservedBalance = false;

    for (final account in eligibleBankAccounts) {
      final latestObs = validObsByAccount[account.id];
      if (latestObs == null) {
        summaries.add(
          AccountBalanceSummary(
            account: account,
            balancePaise: null,
            latestObservation: null,
            usedManualFallback: false,
            appliedMovementsCount: 0,
          ),
        );
        continue;
      }

      hasAnyObservedBalance = true;
      var running = latestObs.balancePaise;
      var movementCount = 0;

      for (final txn in activeTxns) {
        if (!txn.effectiveAt.isAfter(latestObs.observedAt)) {
          continue;
        }
        // Check primary account movement
        if (txn.accountId == account.id) {
          running += txn.signedMovementPaise;
          movementCount++;
        } else if (txn.linkedAccountId == account.id &&
            txn.flow == FlowType.transfer) {
          // Transfer destination leg when represented as single linked transfer
          running -= txn.signedMovementPaise;
          movementCount++;
        }
      }

      observedTotal += running;
      summaries.add(
        AccountBalanceSummary(
          account: account,
          balancePaise: running,
          latestObservation: latestObs,
          usedManualFallback: false,
          appliedMovementsCount: movementCount,
        ),
      );
    }

    if (hasAnyObservedBalance) {
      return BankBalanceResult(
        combinedBalancePaise: observedTotal,
        perAccount: summaries,
        usedManualFallback: false,
      );
    }

    // No eligible observation available: check manual fallback.
    var manualTotal = 0;
    var hasManual = false;
    final manualSummaries = <AccountBalanceSummary>[];
    for (final account in eligibleBankAccounts) {
      final manual = account.manualBalancePaise;
      if (manual != null) {
        hasManual = true;
        manualTotal += manual;
      }
      manualSummaries.add(
        AccountBalanceSummary(
          account: account,
          balancePaise: manual,
          latestObservation: null,
          usedManualFallback: manual != null,
          appliedMovementsCount: 0,
        ),
      );
    }

    return BankBalanceResult(
      combinedBalancePaise: hasManual ? manualTotal : null,
      perAccount: manualSummaries,
      usedManualFallback: hasManual,
    );
  }
}
