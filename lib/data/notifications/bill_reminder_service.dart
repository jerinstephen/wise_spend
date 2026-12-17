import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/time_utils.dart';
import '../../domain/engines/ledger_isolate_resolver.dart';
import '../../domain/engines/notification_alert_engine.dart';
import '../../domain/models/alert_models.dart';
import '../../domain/models/financial_models.dart';
import '../database/workbench_database.dart';
import '../repositories/workbench_store.dart';

class DueReminderCandidate {
  const DueReminderCandidate({
    required this.id,
    required this.title,
    required this.amountPaise,
    required this.dueDate,
    required this.daysUntilDue,
    required this.isForecast,
  });

  final String id;
  final String title;
  final int amountPaise;
  final DateTime dueDate;
  final int daysUntilDue;
  final bool isForecast;
}

/// Manages local Android styled notifications cleanly using MethodChannel('com.wisespend/notifications').
class BillReminderService {
  const BillReminderService._();

  static const MethodChannel _notifChannel =
      MethodChannel('com.wisespend/notifications');

  static List<DueReminderCandidate> findDueCandidates({
    required LedgerResolutionSnapshot snapshot,
    required tz.TZDateTime now,
    int windowDays = 3,
  }) {
    final todayStart = WorkbenchTime.startOfDay(now);
    final candidates = <DueReminderCandidate>[];
    final seenTitles = <String>{};

    for (final c in snapshot.commitmentEvaluation.unmatchedCommitments) {
      final dueLocal = WorkbenchTime.startOfDay(
        WorkbenchTime.toLocal(c.dueAt, now.location),
      );
      final diffDays = dueLocal.difference(todayStart).inDays;
      if (diffDays <= windowDays) {
        seenTitles.add(c.title.toLowerCase());
        candidates.add(
          DueReminderCandidate(
            id: c.id,
            title: c.title,
            amountPaise: c.amountPaise,
            dueDate: dueLocal,
            daysUntilDue: diffDays,
            isForecast: false,
          ),
        );
      }
    }

    for (final f in snapshot.recurringForecasts) {
      if (f.alreadyCommitted || seenTitles.contains(f.title.toLowerCase())) {
        continue;
      }
      final dueLocal = WorkbenchTime.startOfDay(
        WorkbenchTime.toLocal(f.expectedDueAt, now.location),
      );
      final diffDays = dueLocal.difference(todayStart).inDays;
      if (diffDays >= 0 && diffDays <= windowDays) {
        candidates.add(
          DueReminderCandidate(
            id: 'fc_${f.vendorKey}',
            title: f.title,
            amountPaise: f.estimatedPaise,
            dueDate: dueLocal,
            daysUntilDue: diffDays,
            isForecast: true,
          ),
        );
      }
    }

    candidates.sort((a, b) => a.daysUntilDue.compareTo(b.daysUntilDue));
    return candidates;
  }

  static Future<bool> checkPermission() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _notifChannel
              .invokeMethod<bool>('checkNotificationPermission') ??
          false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestPermission() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _notifChannel
              .invokeMethod<bool>('requestNotificationPermission') ??
          false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> syncNativeChannelPrefs({required bool otpEnabled}) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _notifChannel.invokeMethod<bool>(
        'syncChannelPrefs',
        {'otpEnabled': otpEnabled},
      );
    } catch (_) {
      // Non-fatal on unsupported hosts.
    }
  }

  static Future<bool> dispatchRichAlert(RichAlertCard card) async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return await _notifChannel.invokeMethod<bool>(
            'showRichAlert',
            card.toPlatformPayload(),
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Processes any pending notification action pill clicks (e.g., `Not A Spend`) queued while backgrounded.
  static Future<int> consumePendingNativeActions(WorkbenchStore store) async {
    if (kIsWeb || !Platform.isAndroid) return 0;
    try {
      final raw =
          await _notifChannel.invokeMethod<String>('consumePendingActions');
      if (raw == null || raw.isEmpty || raw == '[]') return 0;
      final list = jsonDecode(raw) as List<dynamic>;
      var applied = 0;
      for (final item in list) {
        if (item is! Map) continue;
        final type = item['type']?.toString();
        final txnId = item['txnId']?.toString();
        if (type == 'markNotSpend' && txnId != null && txnId.isNotEmpty) {
          final existing = await (store.db.select(store.db.transactions)
                ..where((t) => t.id.equals(txnId)))
              .getSingleOrNull();
          if (existing != null) {
            final prev = WorkbenchDatabase.transactionFromRow(existing);
            await store.saveTransactionEdit(
              updated: prev.copyWith(
                flow: FlowType.excluded,
                hasExplicitUserChoice: true,
              ),
              previous: prev,
            );
            applied++;
          }
        }
      }
      return applied;
    } catch (_) {
      return 0;
    }
  }

  /// Sends rich styled Spend, OTP, or Income alerts when live SMS arrives.
  static Future<RichAlertCard?> notifyLiveSms({
    required WorkbenchStore store,
    required LedgerResolutionSnapshot snapshot,
    required List<AccountRecord> accounts,
    required tz.TZDateTime now,
    String? rawSender,
    String? rawBody,
    FinancialTransaction? transaction,
  }) async {
    final prefs = await store.loadPreferences();
    if (!prefs.notificationsEnabled) return null;
    final masked = prefs.amountsHidden || prefs.pinEnabled;

    if (rawBody != null && rawSender != null && prefs.otpAlertsEnabled) {
      final otp = NotificationAlertEngine.extractEphemeralOtp(
        sender: rawSender,
        body: rawBody,
        receivedAt: now.toUtc(),
      );
      if (otp != null) {
        final card = NotificationAlertEngine.buildOtpAlert(otp);
        await dispatchRichAlert(card);
        return card;
      }
    }

    if (transaction == null || transaction.isDuplicate) return null;

    if (transaction.isDebit &&
        transaction.flow == FlowType.spend &&
        prefs.spendAlertsEnabled) {
      final card = NotificationAlertEngine.buildSpendAlert(
        txn: transaction,
        snapshot: snapshot,
        accounts: accounts,
        monthlyCapPaise: prefs.monthlyLimitPaise,
        now: now,
        masked: masked,
      );
      await dispatchRichAlert(card);
      return card;
    }

    if (!transaction.isDebit &&
        transaction.flow == FlowType.income &&
        prefs.incomeAlertsEnabled) {
      final card = NotificationAlertEngine.buildIncomeAlert(
        txn: transaction,
        snapshot: snapshot,
        now: now,
        masked: masked,
      );
      await dispatchRichAlert(card);
      return card;
    }

    return null;
  }

  static Future<int> notifyUpcomingIfNeeded({
    required WorkbenchStore store,
    required LedgerResolutionSnapshot snapshot,
    required tz.TZDateTime now,
    bool autoRequestPermission = false,
  }) async {
    final prefs = await store.loadPreferences();
    if (!prefs.notificationsEnabled) return 0;
    final masked = prefs.amountsHidden || prefs.pinEnabled;

    final pendingCards = <RichAlertCard>[];
    if (prefs.billAlertsEnabled) {
      pendingCards.addAll(
        NotificationAlertEngine.buildBillAlerts(
          snapshot: snapshot,
          now: now,
          masked: masked,
        ),
      );
    }
    if (prefs.limitAlertsEnabled) {
      final limitCard = NotificationAlertEngine.buildLimitAlert(
        snapshot: snapshot,
        monthlyLimitPaise: prefs.monthlyLimitPaise,
        now: now,
        masked: masked,
      );
      if (limitCard != null) pendingCards.add(limitCard);
    }
    if (prefs.dailySummaryEnabled && now.hour >= 21) {
      final summaryCard = NotificationAlertEngine.buildDailySummaryAlert(
        snapshot: snapshot,
        now: now,
        masked: masked,
      );
      if (summaryCard != null) pendingCards.add(summaryCard);
    }

    if (pendingCards.isEmpty) return 0;

    if (!kIsWeb && Platform.isAndroid) {
      var allowed = await checkPermission();
      if (!allowed && autoRequestPermission) {
        allowed = await requestPermission();
      }
      if (!allowed) return 0;
    } else {
      return 0;
    }

    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final sentRow = await (store.db.select(store.db.appPreferences)
          ..where((p) => p.key.equals('notifiedBills_$todayKey')))
        .getSingleOrNull();
    final alreadySent = sentRow != null && sentRow.value.isNotEmpty
        ? (jsonDecode(sentRow.value) as List<dynamic>)
            .map((e) => e.toString())
            .toSet()
        : <String>{};

    var sentCount = 0;
    for (final card in pendingCards) {
      if (alreadySent.contains(card.id)) continue;
      final ok = await dispatchRichAlert(card);
      if (ok) {
        alreadySent.add(card.id);
        sentCount++;
      }
    }

    if (sentCount > 0) {
      await store.setPreference(
        'notifiedBills_$todayKey',
        jsonEncode(alreadySent.toList(growable: false)),
      );
    }
    return sentCount;
  }

  static Future<bool> sendTestReminder() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      var allowed = await checkPermission();
      if (!allowed) {
        allowed = await requestPermission();
      }
      if (!allowed) return false;
      return await dispatchRichAlert(
        RichAlertCard(
          id: 'test_bill_reminder',
          channel: AlertChannel.bills,
          timeLabel: 'now',
          titleMarkup: 'Card Bill Generates In 2 Days',
          line1Markup: 'Unbilled <red>−₹14,600</red> · Outstanding <red>−₹28,800</red>',
          route: 'smsworkbench://plan',
          createdAt: DateTime.now().toUtc(),
          actions: const [
            AlertActionItem(
              label: 'Plan Payment',
              type: 'route',
              value: 'smsworkbench://plan',
            ),
            AlertActionItem(
              label: 'Open Card',
              type: 'route',
              value: 'smsworkbench://accounts',
            ),
          ],
        ),
      );
    } catch (_) {
      return false;
    }
  }

  /// Builds the 6 showcase alert cards matching all six notification channels.
  static List<RichAlertCard> buildShowcaseCards(DateTime nowUtc) {
    return [
      RichAlertCard(
        id: 'sample_spend',
        channel: AlertChannel.spend,
        timeLabel: 'now',
        titleMarkup: '<red>−₹420</red> Spent At Swiggy',
        line1Markup:
            'Card ••4821 · Today <red>−₹640</red> · <red>₹126 over</red> your ₹514 a day',
        line2Markup: 'Since bill <red>−₹14,600</red> · Cap ₹12,740 left',
        route: 'smsworkbench://activity',
        createdAt: nowUtc,
        actions: const [
          AlertActionItem(label: 'Not A Spend', type: 'dismiss', value: 'sample_spend'),
          AlertActionItem(label: 'Change Category', type: 'route', value: 'smsworkbench://activity'),
        ],
      ),
      RichAlertCard(
        id: 'sample_otp',
        channel: AlertChannel.otp,
        timeLabel: '1 min',
        titleMarkup: 'HDFC Bank Code Received',
        line1Markup: 'Tap Copy To Use It. Never Share It With Anyone.',
        line2Markup: 'Disappears In 10 Min.',
        route: 'smsworkbench://alerts',
        otpCode: '482910',
        timeoutMs: 10 * 60 * 1000,
        createdAt: nowUtc.subtract(const Duration(minutes: 1)),
        actions: const [
          AlertActionItem(
            label: 'Copy Code',
            type: 'copyOtp',
            value: '482910',
            isPrimaryMint: true,
          ),
          AlertActionItem(label: 'Dismiss', type: 'dismiss', value: 'sample_otp'),
        ],
      ),
      RichAlertCard(
        id: 'sample_limit',
        channel: AlertChannel.limit,
        timeLabel: '2 h',
        titleMarkup: '80% Of Monthly Cap Used',
        line1Markup:
            '<red>−₹24,000</red> of ₹30,000 · ₹6,000 left for 26 days, about ₹231 a day',
        route: 'smsworkbench://plan',
        createdAt: nowUtc.subtract(const Duration(hours: 2)),
      ),
      RichAlertCard(
        id: 'sample_bill',
        channel: AlertChannel.bills,
        timeLabel: '9 h',
        titleMarkup: 'Card Bill Generates In 2 Days',
        line1Markup: 'Unbilled <red>−₹14,600</red> · Outstanding <red>−₹28,800</red>',
        route: 'smsworkbench://plan',
        createdAt: nowUtc.subtract(const Duration(hours: 9)),
        actions: const [
          AlertActionItem(label: 'Plan Payment', type: 'route', value: 'smsworkbench://plan'),
          AlertActionItem(label: 'Open Card', type: 'route', value: 'smsworkbench://accounts'),
        ],
      ),
      RichAlertCard(
        id: 'sample_income',
        channel: AlertChannel.income,
        timeLabel: 'Yesterday',
        titleMarkup: '<mint>+₹85,000</mint> Salary Credited',
        line1Markup: 'Free after all bills <mint>₹17,850</mint> · New cycle starts',
        route: 'smsworkbench://today',
        createdAt: nowUtc.subtract(const Duration(days: 1)),
      ),
      RichAlertCard(
        id: 'sample_summary',
        channel: AlertChannel.summary,
        timeLabel: 'Yesterday 9:00 pm',
        titleMarkup: 'Yesterday You Spent <red>−₹640</red>',
        line1Markup: '₹514 allowed. Tomorrow: ₹514.',
        route: 'smsworkbench://today',
        createdAt: nowUtc.subtract(const Duration(days: 1, hours: 3)),
      ),
    ];
  }

  static Future<int> sendSampleAlertShowcase() async {
    if (kIsWeb || !Platform.isAndroid) return 0;
    var allowed = await checkPermission();
    if (!allowed) {
      allowed = await requestPermission();
    }
    if (!allowed) return 0;
    var sent = 0;
    for (final card in buildShowcaseCards(DateTime.now().toUtc())) {
      if (await dispatchRichAlert(card)) sent++;
    }
    return sent;
  }
}
