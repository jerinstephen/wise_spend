import 'package:timezone/timezone.dart' as tz;
import '../../core/time_utils.dart';
import '../models/financial_models.dart';

class CardAccountSnapshot {
  const CardAccountSnapshot({
    required this.account,
    required this.cycleWindow,
    required this.unbilledChargesPaise,
    required this.repaymentsInCyclePaise,
  });

  final AccountRecord account;
  final StatementCycleWindow cycleWindow;
  final int unbilledChargesPaise;
  final int repaymentsInCyclePaise;
}

/// Pure Dart engine for credit card accounts, cycle boundaries, and unbilled card charges.
class CardAccounts {
  const CardAccounts._();

  static const int defaultStatementCloseDay = 19;

  /// Computes cycle windows and unbilled card charges for all included credit cards.
  static List<CardAccountSnapshot> evaluateCards({
    required Iterable<AccountRecord> accounts,
    required Iterable<FinancialTransaction> transactions,
    required tz.TZDateTime asOf,
    Map<String, int>? statementDayOverrides,
  }) {
    final cards = accounts
        .where((a) => a.kind == AccountKind.creditCard && a.isIncluded)
        .toList(growable: false);

    final asOfDayEndExclusive = tz.TZDateTime(
      asOf.location,
      asOf.year,
      asOf.month,
      asOf.day + 1,
    );

    final snapshots = <CardAccountSnapshot>[];
    for (final card in cards) {
      final configuredDay =
          statementDayOverrides?[card.id] ?? card.statementCloseDay;
      final closeDay = configuredDay > 0 ? configuredDay : defaultStatementCloseDay;
      final window = WorkbenchTime.statementCycleFor(
        asOf: asOf,
        configuredCloseDay: closeDay,
      );

      var unbilled = 0;
      var repayments = 0;

      for (final txn in transactions) {
        if (txn.isDuplicate) continue;
        final belongsToCard =
            txn.accountId == card.id || txn.linkedAccountId == card.id;
        if (!belongsToCard) continue;

        final localTime = WorkbenchTime.toLocal(txn.effectiveAt, asOf.location);
        if (localTime.isBefore(window.cycleStart) ||
            !localTime.isBefore(asOfDayEndExclusive)) {
          continue;
        }

        if (txn.flow == FlowType.repayment ||
            (txn.flow == FlowType.transfer && txn.linkedAccountId == card.id)) {
          repayments += txn.amountPaise;
          continue;
        }

        if (txn.flow == FlowType.spend &&
            !txn.transferHoldActive &&
            (txn.paymentMethod == PaymentMethod.creditCard ||
                txn.isCardFundedUpi)) {
          // Unbilled card charge (gross/personal charge minus card refund adjustment).
          final netCharge = txn.effectivePersonalAmountPaise;
          if (netCharge > 0) {
            unbilled += netCharge;
          }
        }
      }

      snapshots.add(
        CardAccountSnapshot(
          account: card,
          cycleWindow: window,
          unbilledChargesPaise: unbilled,
          repaymentsInCyclePaise: repayments,
        ),
      );
    }

    return snapshots;
  }

  /// Nearest bill close countdown across included cards (or app default 19 if no card).
  static StatementCycleWindow nearestCycleWindow({
    required List<CardAccountSnapshot> cardSnapshots,
    required tz.TZDateTime asOf,
    int? overrideCloseDay,
  }) {
    if (cardSnapshots.isEmpty) {
      return WorkbenchTime.statementCycleFor(
        asOf: asOf,
        configuredCloseDay: overrideCloseDay ?? defaultStatementCloseDay,
      );
    }
    final sorted = [...cardSnapshots]
      ..sort((a, b) =>
          a.cycleWindow.daysUntilClose.compareTo(b.cycleWindow.daysUntilClose));
    return sorted.first.cycleWindow;
  }
}
