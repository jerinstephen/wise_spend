import 'package:timezone/timezone.dart' as tz;

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../models/alert_models.dart';
import '../models/financial_models.dart';
import 'ledger_isolate_resolver.dart';

/// Pure Dart alert builder producing styled Spend, OTP, Limit, Bill, Income, and Summary alerts.
/// Strictly integer money math (no `double` for money).
class NotificationAlertEngine {
  const NotificationAlertEngine._();

  static final RegExp _otpContextRegex = RegExp(
    r'\b(?:otp|one\s*time\s*password|verification\s*code|passcode)\b',
    caseSensitive: false,
  );
  static final RegExp _otpDigitsRegex = RegExp(r'\b([0-9]{4,8})\b');

  /// Extracts an ephemeral OTP from a live incoming SMS without storing it to SQLite.
  static EphemeralOtpAlert? extractEphemeralOtp({
    required String sender,
    required String body,
    required DateTime receivedAt,
  }) {
    if (!_otpContextRegex.hasMatch(body)) return null;
    final match = _otpDigitsRegex.firstMatch(body);
    if (match == null) return null;
    final code = match.group(1)!;
    final upper = '${sender.toUpperCase()} ${body.toUpperCase()}';
    final bankName = upper.contains('HDFC')
        ? 'HDFC'
        : (upper.contains('ICICI')
            ? 'ICICI'
            : (upper.contains('SBI')
                ? 'SBI'
                : (upper.contains('KOTAK')
                    ? 'Kotak'
                    : (upper.contains('AXIS') ? 'Axis' : 'Bank'))));
    return EphemeralOtpAlert(
      bankName: bankName,
      code: code,
      receivedAt: receivedAt,
    );
  }

  static RichAlertCard buildOtpAlert(EphemeralOtpAlert otp) {
    return RichAlertCard(
      id: 'otp_${otp.receivedAt.millisecondsSinceEpoch}',
      channel: AlertChannel.otp,
      timeLabel: 'now',
      titleMarkup: '${otp.bankName} Bank Code Received',
      line1Markup: 'Tap Copy To Use It. Never Share It With Anyone.',
      line2Markup: 'Disappears In 10 Min.',
      route: 'smsworkbench://alerts',
      otpCode: otp.code,
      timeoutMs: 10 * 60 * 1000,
      createdAt: otp.receivedAt,
      actions: [
        AlertActionItem(
          label: 'Copy Code',
          type: 'copyOtp',
          value: otp.code,
          isPrimaryMint: true,
        ),
        const AlertActionItem(
          label: 'Dismiss',
          type: 'dismiss',
          value: 'dismiss',
        ),
      ],
    );
  }

  static RichAlertCard buildSpendAlert({
    required FinancialTransaction txn,
    required LedgerResolutionSnapshot snapshot,
    required List<AccountRecord> accounts,
    required int monthlyCapPaise,
    required tz.TZDateTime now,
    bool masked = false,
  }) {
    final amtStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(txn.amountPaise);
    final pace = snapshot.dailyPaceSummary;
    final account = accounts.where((a) => a.id == txn.accountId).firstOrNull;
    final acctLabel = account == null
        ? 'Account'
        : (account.kind == AccountKind.creditCard
            ? 'Card ••${account.last4}'
            : '${account.institution} ••${account.last4}');

    final todayPaise = pace?.spentTodayPaise ?? txn.amountPaise;
    final dailyAllowed = pace?.dailyPacePaise ?? 0;
    final todayStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(todayPaise);
    final allowedStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(dailyAllowed);

    final String line1;
    if (dailyAllowed > 0 && todayPaise > dailyAllowed) {
      final overStr = masked
          ? '₹ ••••'
          : MoneyFormat.formatPaise(todayPaise - dailyAllowed);
      line1 =
          '$acctLabel · Today <red>−$todayStr</red> · <red>$overStr over</red> your $allowedStr a day';
    } else if (dailyAllowed > 0) {
      final leftToday = (dailyAllowed - todayPaise).clamp(0, dailyAllowed);
      final leftStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(leftToday);
      line1 = '$acctLabel · Today <red>−$todayStr</red> · $leftStr left today';
    } else {
      line1 = '$acctLabel · Today <red>−$todayStr</red>';
    }

    final cardDetail = account?.kind == AccountKind.creditCard
        ? snapshot.cardDetails.where((c) => c.card.id == txn.accountId).firstOrNull
        : null;
    final capRemaining = (monthlyCapPaise - snapshot.monthlySpendPaise).clamp(0, monthlyCapPaise);
    final capLeftStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(capRemaining);
    final line2 = cardDetail != null
        ? 'Since bill <red>−${masked ? '₹ ••••' : MoneyFormat.formatPaise(cardDetail.unbilledChargesPaise)}</red> · Cap $capLeftStr left'
        : 'Monthly cap $capLeftStr left';

    return RichAlertCard(
      id: 'spend_${txn.id}',
      channel: AlertChannel.spend,
      timeLabel: 'now',
      titleMarkup: '<red>−$amtStr</red> Spent At ${txn.payee}',
      line1Markup: line1,
      line2Markup: line2,
      route: 'smsworkbench://activity?openTxn=${txn.id}',
      transactionId: txn.id,
      createdAt: now.toUtc(),
      actions: [
        AlertActionItem(
          label: 'Not A Spend',
          type: 'markNotSpend',
          value: txn.id,
        ),
        AlertActionItem(
          label: 'Change Category',
          type: 'route',
          value: 'smsworkbench://activity?openTxn=${txn.id}',
        ),
      ],
    );
  }

  static RichAlertCard? buildLimitAlert({
    required LedgerResolutionSnapshot snapshot,
    required int monthlyLimitPaise,
    required tz.TZDateTime now,
    bool masked = false,
  }) {
    if (monthlyLimitPaise <= 0) return null;
    final spent = snapshot.monthlySpendPaise;
    if (spent <= 0) return null;
    final pct = (spent * 100) ~/ monthlyLimitPaise;
    if (pct < 80) return null;

    final remaining = (monthlyLimitPaise - spent).clamp(0, monthlyLimitPaise);
    final daysInMonth = WorkbenchTime.daysInMonth(now.year, now.month);
    final daysLeft = (daysInMonth - now.day + 1).clamp(1, daysInMonth);
    final perDay = remaining ~/ daysLeft;

    final spentStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(spent);
    final capStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(monthlyLimitPaise);
    final remStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(remaining);
    final perDayStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(perDay);

    final dayKey =
        '${now.year}_${now.month.toString().padLeft(2, '0')}_${now.day.toString().padLeft(2, '0')}';

    return RichAlertCard(
      id: 'limit_${dayKey}_$pct',
      channel: AlertChannel.limit,
      timeLabel: 'now',
      titleMarkup: '$pct% Of Monthly Cap Used',
      line1Markup:
          '<red>−$spentStr</red> of $capStr · $remStr left for $daysLeft days, about $perDayStr a day',
      route: 'smsworkbench://plan',
      createdAt: now.toUtc(),
    );
  }

  static List<RichAlertCard> buildBillAlerts({
    required LedgerResolutionSnapshot snapshot,
    required tz.TZDateTime now,
    int windowDays = 3,
    bool masked = false,
  }) {
    final todayStart = WorkbenchTime.startOfDay(now);
    final alerts = <RichAlertCard>[];

    for (final c in snapshot.cardDetails) {
      if (!c.card.isIncluded) continue;
      final closeLocal = WorkbenchTime.startOfDay(c.cycleWindow.nextCloseDate);
      final diffDays = closeLocal.difference(todayStart).inDays;
      if (diffDays >= 0 && diffDays <= windowDays) {
        final unbilled = masked
            ? '₹ ••••'
            : MoneyFormat.formatPaise(c.unbilledChargesPaise);
        final out = masked
            ? '₹ ••••'
            : MoneyFormat.formatPaise(c.totalOutstandingPaise);
        final whenTitle = diffDays == 0
            ? 'Card Bill Generates Today'
            : (diffDays == 1
                ? 'Card Bill Generates Tomorrow'
                : 'Card Bill Generates In $diffDays Days');
        alerts.add(
          RichAlertCard(
            id: 'cardgen_${c.card.id}_${closeLocal.year}_${closeLocal.month}',
            channel: AlertChannel.bills,
            timeLabel: 'now',
            titleMarkup: whenTitle,
            line1Markup: 'Unbilled <red>−$unbilled</red> · Outstanding <red>−$out</red>',
            route: 'smsworkbench://accounts/card/${c.card.id}',
            cardAccountId: c.card.id,
            createdAt: now.toUtc(),
            actions: [
              const AlertActionItem(
                label: 'Plan Payment',
                type: 'route',
                value: 'smsworkbench://plan',
              ),
              AlertActionItem(
                label: 'Open Card',
                type: 'route',
                value: 'smsworkbench://accounts/card/${c.card.id}',
              ),
            ],
          ),
        );
      }
    }

    final seenTitles = <String>{};
    for (final item in snapshot.commitmentEvaluation.unmatchedCommitments) {
      final dueLocal = WorkbenchTime.startOfDay(
        WorkbenchTime.toLocal(item.dueAt, now.location),
      );
      final diff = dueLocal.difference(todayStart).inDays;
      if (diff <= windowDays) {
        seenTitles.add(item.title.toLowerCase());
        final amt = masked ? '₹ ••••' : MoneyFormat.formatPaise(item.amountPaise);
        final when = diff < 0
            ? 'Overdue By ${diff.abs()} Days'
            : (diff == 0 ? 'Due Today' : 'Due In $diff Days');
        alerts.add(
          RichAlertCard(
            id: 'bill_${item.id}',
            channel: AlertChannel.bills,
            timeLabel: 'now',
            titleMarkup: '${item.title} · $when',
            line1Markup: 'Upcoming Obligation <red>−$amt</red> · ${item.category}',
            route: 'smsworkbench://plan',
            createdAt: now.toUtc(),
            actions: [
              const AlertActionItem(
                label: 'Plan Payment',
                type: 'route',
                value: 'smsworkbench://plan',
              ),
            ],
          ),
        );
      }
    }

    for (final fc in snapshot.recurringForecasts) {
      if (fc.alreadyCommitted || seenTitles.contains(fc.title.toLowerCase())) {
        continue;
      }
      final dueLocal = WorkbenchTime.startOfDay(
        WorkbenchTime.toLocal(fc.expectedDueAt, now.location),
      );
      final diff = dueLocal.difference(todayStart).inDays;
      if (diff >= 0 && diff <= windowDays) {
        final amt = masked ? '₹ ••••' : MoneyFormat.formatPaise(fc.estimatedPaise);
        final when = diff == 0 ? 'Expected Today' : 'Expected In $diff Days';
        alerts.add(
          RichAlertCard(
            id: 'fc_${fc.vendorKey}',
            channel: AlertChannel.bills,
            timeLabel: 'now',
            titleMarkup: '${fc.title} · $when',
            line1Markup: 'Estimated AutoPay / EMI <red>−$amt</red>',
            route: 'smsworkbench://plan',
            createdAt: now.toUtc(),
            actions: [
              const AlertActionItem(
                label: 'Plan Payment',
                type: 'route',
                value: 'smsworkbench://plan',
              ),
            ],
          ),
        );
      }
    }

    return alerts;
  }

  static RichAlertCard buildIncomeAlert({
    required FinancialTransaction txn,
    required LedgerResolutionSnapshot snapshot,
    required tz.TZDateTime now,
    bool masked = false,
  }) {
    final amtStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(txn.amountPaise);
    final freeAfterBills = snapshot.commitmentEvaluation.afterCommitmentsPaise;
    final freeStr = masked
        ? '₹ ••••'
        : (freeAfterBills != null
            ? MoneyFormat.formatPaise(freeAfterBills)
            : 'Unavailable');
    final isSalary = txn.payee.toLowerCase().contains('salary') ||
        txn.category.toLowerCase().contains('salary') ||
        txn.amountPaise >= 1500000;
    final label = isSalary ? 'Salary Credited' : '${txn.payee} Credited';

    return RichAlertCard(
      id: 'income_${txn.id}',
      channel: AlertChannel.income,
      timeLabel: 'now',
      titleMarkup: '<mint>+$amtStr</mint> $label',
      line1Markup:
          'Free after all bills <mint>$freeStr</mint> · ${isSalary ? 'New cycle starts' : 'Balance updated'}',
      route: 'smsworkbench://today',
      transactionId: txn.id,
      createdAt: now.toUtc(),
    );
  }

  static RichAlertCard? buildDailySummaryAlert({
    required LedgerResolutionSnapshot snapshot,
    required tz.TZDateTime now,
    bool masked = false,
  }) {
    final pace = snapshot.dailyPaceSummary;
    if (pace == null || snapshot.resolvedTransactions.isEmpty) return null;
    final yesterdayPaise = pace.spentYesterdayPaise;
    final allowedPaise = pace.dailyPacePaise ?? 0;
    if (yesterdayPaise == 0 && allowedPaise == 0) return null;
    final yStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(yesterdayPaise);
    final allowStr = masked ? '₹ ••••' : MoneyFormat.formatPaise(allowedPaise);
    final dayKey =
        '${now.year}_${now.month.toString().padLeft(2, '0')}_${now.day.toString().padLeft(2, '0')}';

    return RichAlertCard(
      id: 'summary_$dayKey',
      channel: AlertChannel.summary,
      timeLabel: '9:00 pm',
      titleMarkup: 'Yesterday You Spent <red>−$yStr</red>',
      line1Markup: '$allowStr allowed. Tomorrow: $allowStr.',
      route: 'smsworkbench://today',
      createdAt: now.toUtc(),
    );
  }
}
