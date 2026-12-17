import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/workbench_theme.dart';
import '../../data/notifications/bill_reminder_service.dart';
import '../../domain/models/alert_models.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../activity/payment_detail_sheet.dart';
import '../shared/workbench_widgets.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  bool _showShowcase = false;
  final Set<String> _dismissedIds = {};

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = WorkbenchColors.of(context);
    final liveCards = ref.watch(alertCenterCardsProvider);
    final snapshot = ref.watch(ledgerSnapshotProvider).asData?.value;

    final cards = (_showShowcase || liveCards.isEmpty
            ? BillReminderService.buildShowcaseCards(DateTime.now().toUtc())
            : liveCards)
        .where((c) => !_dismissedIds.contains(c.id))
        .toList(growable: false);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111214) : colors.canvas,
      appBar: AppBar(
        title: const Text('Notification Alerts'),
        actions: [
          IconButton(
            tooltip: _showShowcase ? 'Show Live Alerts' : 'Preview All 6 Styles',
            icon: Icon(
              _showShowcase ? Icons.sensors : Icons.view_agenda_outlined,
            ),
            onPressed: () {
              setState(() {
                _showShowcase = !_showShowcase;
                _dismissedIds.clear();
              });
            },
          ),
          IconButton(
            tooltip: 'Send To Android Shade',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () async {
              final count = await BillReminderService.sendSampleAlertShowcase();
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  count > 0
                      ? 'Sent $count Styled Alerts To Android Shade'
                      : 'Allow Notification Permission To Preview In Shade',
                  isError: count == 0,
                );
              }
            },
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final card = cards[index];
          return _RichAlertCardTile(
            card: card,
            isDark: isDark,
            onAction: (action) => _handleAction(context, card, action, snapshot),
          );
        },
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    RichAlertCard card,
    AlertActionItem action,
    dynamic snapshot,
  ) async {
    switch (action.type) {
      case 'copyOtp':
        await Clipboard.setData(ClipboardData(text: action.value));
        if (context.mounted) {
          WorkbenchFeedback.show(context, 'Code Copied To Clipboard');
        }
        setState(() => _dismissedIds.add(card.id));
        return;

      case 'dismiss':
        ref.read(liveAlertFeedProvider.notifier).dismiss(card.id);
        setState(() => _dismissedIds.add(card.id));
        if (context.mounted) {
          WorkbenchFeedback.show(context, 'Notification Dismissed');
        }
        return;

      case 'markNotSpend':
        if (card.transactionId != null && snapshot != null) {
          final txn = (snapshot.resolvedTransactions as List<FinancialTransaction>)
              .where((t) => t.id == card.transactionId)
              .firstOrNull;
          if (txn != null) {
            await ref.read(workbenchStoreProvider).saveTransactionEdit(
                  updated: txn.copyWith(
                    flow: FlowType.excluded,
                    hasExplicitUserChoice: true,
                  ),
                  previous: txn,
                );
            await ref.read(ledgerSnapshotProvider.notifier).refresh();
            if (context.mounted) {
              WorkbenchFeedback.show(context, 'Marked As Not A Spend');
            }
          }
        }
        setState(() => _dismissedIds.add(card.id));
        return;

      default:
        if (action.label == 'Change Category' &&
            card.transactionId != null &&
            snapshot != null) {
          final txn = (snapshot.resolvedTransactions as List<FinancialTransaction>)
              .where((t) => t.id == card.transactionId)
              .firstOrNull;
          if (txn != null && context.mounted) {
            await showModalBottomSheet<void>(
              context: context,
              useRootNavigator: true,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => PaymentDetailSheet(transaction: txn),
            );
            return;
          }
        }
        final uri = Uri.tryParse(action.value);
        if (uri != null && uri.scheme == 'smsworkbench') {
          final path = uri.path.isNotEmpty
              ? '/${uri.host}${uri.path}'
              : '/${uri.host}';
          if (context.mounted) context.push(path);
        }
    }
  }
}

class _RichAlertCardTile extends StatelessWidget {
  const _RichAlertCardTile({
    required this.card,
    required this.isDark,
    required this.onAction,
  });

  final RichAlertCard card;
  final bool isDark;
  final void Function(AlertActionItem action) onAction;

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final badge = _badgeStyle(card.channel);
    final cardBg = isDark ? const Color(0xFF1E2022) : colors.card;
    final cardBorder = isDark ? const Color(0xFF2E3033) : colors.hairline;
    final primaryText = isDark ? const Color(0xFFF4EFF6) : colors.textPrimary;
    final secondaryText = isDark ? const Color(0xFFC4C7C5) : colors.textMuted;
    final headerText = isDark ? const Color(0xFFA29BA9) : colors.textMuted;
    final coralColor = isDark ? const Color(0xFFF28B82) : colors.debtRed;
    final mintColor = isDark ? const Color(0xFF81C995) : colors.mintAccent;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: badge.bg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  badge.glyph,
                  style: TextStyle(
                    color: badge.fg,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'SMS Workbench · ${card.channel.label} · ${card.timeLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: headerText,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _MarkupRichText(
            markup: card.titleMarkup,
            baseStyle: TextStyle(
              color: primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
            coralColor: coralColor,
            mintColor: mintColor,
          ),
          const SizedBox(height: 4),
          _MarkupRichText(
            markup: card.line1Markup,
            baseStyle: TextStyle(
              color: secondaryText,
              fontSize: 13.5,
              height: 1.38,
            ),
            coralColor: coralColor,
            mintColor: mintColor,
          ),
          if (card.line2Markup != null && card.line2Markup!.isNotEmpty) ...[
            const SizedBox(height: 2),
            _MarkupRichText(
              markup: card.line2Markup!,
              baseStyle: TextStyle(
                color: secondaryText,
                fontSize: 13.5,
                height: 1.38,
              ),
              coralColor: coralColor,
              mintColor: mintColor,
            ),
          ],
          if (card.actions.isNotEmpty) ...[
            const SizedBox(height: 11),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final action in card.actions)
                  Material(
                    color: action.isPrimaryMint
                        ? const Color(0xFF81C995)
                        : (isDark
                            ? const Color(0xFF323437)
                            : colors.tonalPill),
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => onAction(action),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        child: Text(
                          action.label,
                          style: TextStyle(
                            color: action.isPrimaryMint
                                ? const Color(0xFF0A2A15)
                                : (isDark
                                    ? const Color(0xFFE8EAED)
                                    : colors.textPrimary),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  ({Color bg, Color fg, String glyph}) _badgeStyle(AlertChannel channel) {
    return switch (channel) {
      AlertChannel.spend => (
        bg: const Color(0xFFF28B82),
        fg: const Color(0xFF2D0B0A),
        glyph: '₹',
      ),
      AlertChannel.otp => (
        bg: const Color(0xFFF3C873),
        fg: const Color(0xFF2C1D04),
        glyph: '#',
      ),
      AlertChannel.limit => (
        bg: const Color(0xFFE59F68),
        fg: const Color(0xFF2D1605),
        glyph: '!',
      ),
      AlertChannel.bills => (
        bg: const Color(0xFFE88B84),
        fg: const Color(0xFF2E0C0A),
        glyph: '□',
      ),
      AlertChannel.income => (
        bg: const Color(0xFF81C995),
        fg: const Color(0xFF082914),
        glyph: '+',
      ),
      AlertChannel.summary => (
        bg: const Color(0xFF9CE2CD),
        fg: const Color(0xFF082921),
        glyph: 'Σ',
      ),
    };
  }
}

class _MarkupRichText extends StatelessWidget {
  const _MarkupRichText({
    required this.markup,
    required this.baseStyle,
    required this.coralColor,
    required this.mintColor,
  });

  final String markup;
  final TextStyle baseStyle;
  final Color coralColor;
  final Color mintColor;

  static final RegExp _tagRegex = RegExp(r'<(red|mint)>(.*?)</\1>');

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var index = 0;
    for (final match in _tagRegex.allMatches(markup)) {
      if (match.start > index) {
        spans.add(TextSpan(text: markup.substring(index, match.start)));
      }
      final tag = match.group(1);
      final text = match.group(2) ?? '';
      spans.add(
        TextSpan(
          text: text,
          style: baseStyle.copyWith(
            color: tag == 'mint' ? mintColor : coralColor,
          ),
        ),
      );
      index = match.end;
    }
    if (index < markup.length) {
      spans.add(TextSpan(text: markup.substring(index)));
    }
    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
    );
  }
}
