import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../domain/engines/ledger_isolate_resolver.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../mindful/before_you_buy_sheet.dart';
import '../shared/workbench_widgets.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  bool _autoTriggered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerAutoSmsSync();
    });
  }

  Future<void> _triggerAutoSmsSync() async {
    if (_autoTriggered || !mounted) return;
    _autoTriggered = true;
    final state = await ref
        .read(smsSyncControllerProvider.notifier)
        .ensurePermissionAndSync();
    if (!mounted) return;
    if (state.permissionStatus == SmsPermissionStatus.denied &&
        state.statusMessage != null) {
      WorkbenchFeedback.show(context, state.statusMessage!, isError: true);
    } else if (state.permissionStatus == SmsPermissionStatus.granted &&
        state.lastImportedCount > 0 &&
        state.statusMessage != null) {
      WorkbenchFeedback.show(context, state.statusMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final smsState = ref.watch(smsSyncControllerProvider);
    final caps = ref.watch(flavorCapabilitiesProvider).asData?.value;
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final dateHeader =
        '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';

    return Scaffold(
      body: SafeArea(
        child: snapshotAsync.when(
          skipLoadingOnReload: true,
          data: (snapshot) {
            final masked = prefs?.amountsHidden ?? false;
            final pace = snapshot.dailyPaceSummary;
            final bankRes = snapshot.bankBalanceResult;
            final primaryBank = bankRes.perAccount
                .where((b) => b.balancePaise != null)
                .firstOrNull;
            final comm = snapshot.commitmentEvaluation;
            final isEmpty = snapshot.resolvedTransactions.isEmpty &&
                bankRes.perAccount.isEmpty;

            final syncTime = prefs?.lastSyncAt != null
                ? _formatTime(prefs!.lastSyncAt!)
                : null;
            final bankStrip = bankRes.combinedBalancePaise != null
                ? '${MoneyFormat.formatPaise(bankRes.combinedBalancePaise!, masked: masked)} In ${primaryBank?.account.name ?? 'Bank'}${primaryBank != null ? ' ••${primaryBank.account.last4}' : ''}${syncTime != null ? ' · From SMS, $syncTime' : ''}'
                : (smsState.isSyncing
                    ? 'Reading Mobile SMS Messages...'
                    : 'Bank Balance Unavailable');

            final dailyPacePaise = pace?.dailyPacePaise;
            final spentTodayPaise = pace?.spentTodayPaise ?? 0;
            final leftTodayPaise = pace?.leftTodayPaise;
            final ringProgress = (dailyPacePaise != null && dailyPacePaise > 0)
                ? ((leftTodayPaise ?? 0) / dailyPacePaise).clamp(0.0, 1.0)
                : 0.0;

            return RefreshIndicator(
              onRefresh: () async {
                if (caps?.supportsPhoneSms ?? false) {
                  final res = await ref
                      .read(smsSyncControllerProvider.notifier)
                      .ensurePermissionAndSync(forceRequestIfDenied: true);
                  if (context.mounted && res.statusMessage != null) {
                    WorkbenchFeedback.show(
                      context,
                      res.statusMessage!,
                      isError:
                          res.permissionStatus == SmsPermissionStatus.denied,
                    );
                  }
                } else {
                  await ref.read(ledgerSnapshotProvider.notifier).refresh();
                  if (context.mounted) {
                    WorkbenchFeedback.show(context, 'Ledger Refreshed');
                  }
                }
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateHeader,
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Today',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      _circleIconButton(
                        colors,
                        tooltip: 'Deductions & Attention',
                        icon: Icons.notifications_none_rounded,
                        badge: comm.overdueCommitments.isNotEmpty ||
                            snapshot.transferSuggestions.isNotEmpty,
                        onPressed: () => context.push('/deductions'),
                      ),
                      const SizedBox(width: 8),
                      _circleIconButton(
                        colors,
                        tooltip: 'Add Manual Entry',
                        icon: Icons.add,
                        onPressed: () => _showAddManualDialog(context, ref),
                      ),
                      const SizedBox(width: 8),
                      _circleIconButton(
                        colors,
                        tooltip: 'Settings',
                        icon: Icons.tune_rounded,
                        onPressed: () => context.push('/settings'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => context.push('/accounts'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              bankStrip,
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: colors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (smsState.isSyncing)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  if (smsState.permissionStatus == SmsPermissionStatus.denied)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        color: colors.amberSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: colors.amberAccent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SMS Permission Needed',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Allow SMS Access To Read Bank, Card, And UPI Messages Automatically. Manual Entries And File Imports Stay Available.',
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: colors.pinkAccent,
                                      foregroundColor: colors.onPinkAccent,
                                    ),
                                    onPressed: () async {
                                      final res = await ref
                                          .read(smsSyncControllerProvider
                                              .notifier)
                                          .ensurePermissionAndSync(
                                            forceRequestIfDenied: true,
                                          );
                                      if (context.mounted &&
                                          res.statusMessage != null) {
                                        WorkbenchFeedback.show(
                                          context,
                                          res.statusMessage!,
                                          isError: res.permissionStatus ==
                                              SmsPermissionStatus.denied,
                                        );
                                      }
                                    },
                                    child: const Text('Grant SMS Permission'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () =>
                                        _showAddManualDialog(context, ref),
                                    child: const Text('Add Manual Entry'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (isEmpty &&
                      smsState.permissionStatus != SmsPermissionStatus.denied)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                smsState.isSyncing
                                    ? 'Reading Mobile SMS Messages'
                                    : 'No Financial Messages Found Yet',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                (caps?.supportsPhoneSms ?? false)
                                    ? 'SMS Workbench Reads Your Mobile SMS Automatically. You Can Also Add A Manual Entry Or Import XML/CSV In Settings.'
                                    : 'Add A Manual Entry Or Import Supported XML Or CSV Files In Settings.',
                                style: TextStyle(color: colors.textMuted),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (caps?.supportsPhoneSms ?? false)
                                    FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: colors.pinkAccent,
                                        foregroundColor: colors.onPinkAccent,
                                      ),
                                      onPressed: smsState.isSyncing
                                          ? null
                                          : () async {
                                              final res = await ref
                                                  .read(smsSyncControllerProvider
                                                      .notifier)
                                                  .ensurePermissionAndSync(
                                                    forceRequestIfDenied: true,
                                                  );
                                              if (context.mounted &&
                                                  res.statusMessage != null) {
                                                WorkbenchFeedback.show(
                                                  context,
                                                  res.statusMessage!,
                                                  isError: res
                                                          .permissionStatus ==
                                                      SmsPermissionStatus
                                                          .denied,
                                                );
                                              }
                                            },
                                      child: const Text('Sync Mobile SMS'),
                                    ),
                                  OutlinedButton(
                                    onPressed: () =>
                                        _showAddManualDialog(context, ref),
                                    child: const Text('Add Manual Entry'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  // Today's Pace Ring Card (Page 1)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 124,
                                height: 124,
                                child: CustomPaint(
                                  painter: _PaceRingPainter(
                                    progress: masked ? 0.0 : ringProgress,
                                    trackColor: colors.tonalPill,
                                    activeColor: (leftTodayPaise ?? 0) < 0
                                        ? colors.debtRed
                                        : colors.mintAccent,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            AmountText(
                                              leftTodayPaise,
                                              debtHighlight:
                                                  (leftTodayPaise ?? 0) < 0,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            Text(
                                              'Left Today',
                                              style: TextStyle(
                                                color: colors.textMuted,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Today's Pace",
                                      style: TextStyle(
                                        color: colors.textMuted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    AmountText(
                                      dailyPacePaise,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${MoneyFormat.formatPaise(spentTodayPaise, masked: masked)} Spent So Far',
                                      style: TextStyle(color: colors.textMuted),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '✓ ${MoneyFormat.formatPaise(pace?.spentYesterdayPaise ?? 0, masked: masked)} Spent Yesterday',
                                      style: TextStyle(
                                        color: colors.mintAccent,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 28),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  pace?.freeToSpendPaise != null
                                      ? '${MoneyFormat.formatPaise(pace!.freeToSpendPaise!, masked: masked)} Free After Commitments, Spread Over ${pace.daysToPayday} Days To Payday'
                                      : 'Set Your Next Payday To Spread Remaining Cash Across Days',
                                  style: TextStyle(
                                    color: colors.textMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => context.push('/set-pace'),
                                child: Text(
                                  'Edit',
                                  style: TextStyle(
                                    color: colors.pinkAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Needs You inline triage card (Page 1)
                  if (snapshot.transferSuggestions.isNotEmpty) ...[
                    _buildNeedsYouCard(context, colors, snapshot, masked),
                    const SizedBox(height: 12),
                  ],
                  // Thinking Of Buying Something? Blush Pink Banner (Page 1 -> Page 2)
                  Material(
                    color: colors.pinkAccent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        showModalBottomSheet<void>(
                          context: context,
                          useRootNavigator: true,
                          isScrollControlled: true,
                          useSafeArea: true,
                          backgroundColor: colors.card,
                          builder: (_) => const BeforeYouBuySheet(),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.schedule_outlined,
                              color: colors.onPinkAccent,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Thinking Of Buying Something?',
                                    style: TextStyle(
                                      color: colors.onPinkAccent,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    "Check It Against Today's Pace First",
                                    style: TextStyle(
                                      color: colors.onPinkAccent
                                          .withValues(alpha: 0.8),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: colors.onPinkAccent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Upcoming Commitment / EMI Row (Page 1)
                  if (comm.unmatchedCommitments.isNotEmpty ||
                      comm.cardLiabilityPaise > 0) ...[
                    Card(
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.tonalPill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.calendar_today_outlined,
                            size: 20,
                            color: colors.pinkAccent,
                          ),
                        ),
                        title: Text(
                          comm.unmatchedCommitments.isNotEmpty
                              ? '${comm.unmatchedCommitments.first.title} · ${MoneyFormat.formatPaise(comm.unmatchedCommitments.first.amountPaise, masked: masked)}'
                              : 'Card Liability · ${MoneyFormat.formatPaise(comm.cardLiabilityPaise, masked: masked)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          comm.unmatchedCommitments.isNotEmpty
                              ? 'Due ${comm.unmatchedCommitments.first.dueAt.day}/${comm.unmatchedCommitments.first.dueAt.month} · Set Aside In Plan'
                              : 'Included In Safe To Spend',
                          style: TextStyle(color: colors.textMuted),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: colors.textMuted,
                        ),
                        onTap: () => context.push('/deductions'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Quick Metrics Row (Preserves Bank Balance & Today Card/UPI visibility)
                  Row(
                    children: [
                      Expanded(
                        child: SummaryMetricCard(
                          title: 'Today Card & UPI',
                          onTap: () => context.go('/activity'),
                          child: AmountText(
                            snapshot.todayBreakdown.combinedPaise,
                            useTrueMinusForPositive: true,
                            debtHighlight:
                                snapshot.todayBreakdown.combinedPaise > 0,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryMetricCard(
                          title: 'After Commitments',
                          onTap: () => context.push('/deductions'),
                          child: AmountText(
                            comm.afterCommitmentsPaise,
                            debtHighlight: comm.isShortfall,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.account_balance_outlined,
                            size: 18),
                        label: const Text('Accounts & Cards'),
                        onPressed: () => context.push('/accounts'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.label_outline, size: 18),
                        label: Text(
                          'Label Spending (${snapshot.unlabelledGroups.length})',
                        ),
                        onPressed: () => context.push('/label-spending'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.group_outlined, size: 18),
                        label: const Text('Trips & Splits'),
                        onPressed: () => context.push('/trips'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.psychology_outlined, size: 18),
                        label: const Text('Mindful Spending'),
                        onPressed: () => context.push('/mindful'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Unable To Load Today Summary'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () =>
                      ref.read(ledgerSnapshotProvider.notifier).refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNeedsYouCard(
    BuildContext context,
    WorkbenchColors colors,
    LedgerResolutionSnapshot snapshot,
    bool masked,
  ) {
    final suggestion = snapshot.transferSuggestions.first;
    final debitTxn = snapshot.resolvedTransactions
        .where((FinancialTransaction t) => t.id == suggestion.debitTransactionId)
        .firstOrNull;
    final payee = debitTxn?.payee ?? 'Transfer Match';

    return Card(
      color: colors.amberSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.amberAccent.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 8, color: colors.amberAccent),
                const SizedBox(width: 8),
                Text(
                  'Needs You · ${snapshot.transferSuggestions.length}',
                  style: TextStyle(
                    color: colors.amberAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${MoneyFormat.formatPaise(suggestion.amountPaise, masked: masked)} Sent To $payee',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Matching Credit Arrived Across Accounts. Was This A Transfer Rather Than Spending?',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.pinkAccent,
                    foregroundColor: colors.onPinkAccent,
                  ),
                  onPressed: () async {
                    await ref.read(workbenchStoreProvider).confirmTransferPair(
                          debitTransactionId: suggestion.debitTransactionId,
                          creditTransactionId: suggestion.creditTransactionId,
                        );
                    await ref.read(ledgerSnapshotProvider.notifier).refresh();
                    if (context.mounted) {
                      WorkbenchFeedback.show(
                        context,
                        'Confirmed As Own-Account Transfer',
                      );
                    }
                  },
                  child: const Text('Transfer'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.tonalPill,
                    side: BorderSide.none,
                  ),
                  onPressed: debitTxn == null
                      ? null
                      : () async {
                          await ref
                              .read(workbenchStoreProvider)
                              .saveTransactionEdit(
                                updated: debitTxn.copyWith(
                                  flow: FlowType.spend,
                                  hasExplicitUserChoice: true,
                                ),
                                previous: debitTxn,
                              );
                          await ref
                              .read(ledgerSnapshotProvider.notifier)
                              .refresh();
                          if (context.mounted) {
                            WorkbenchFeedback.show(
                              context,
                              'Kept As Spending',
                            );
                          }
                        },
                  child: const Text('Spending'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.tonalPill,
                    side: BorderSide.none,
                  ),
                  onPressed: debitTxn == null
                      ? null
                      : () async {
                          await ref
                              .read(workbenchStoreProvider)
                              .saveTransactionEdit(
                                updated: debitTxn.copyWith(
                                  flow: FlowType.notMe,
                                  hasExplicitUserChoice: true,
                                ),
                                previous: debitTxn,
                              );
                          await ref
                              .read(ledgerSnapshotProvider.notifier)
                              .refresh();
                          if (context.mounted) {
                            WorkbenchFeedback.show(
                              context,
                              'Marked As Not Me',
                            );
                          }
                        },
                  child: const Text('Not Me'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleIconButton(
    WorkbenchColors colors, {
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
    bool badge = false,
  }) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: colors.tonalPill,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            tooltip: tooltip,
            icon: Icon(icon, size: 20),
            onPressed: onPressed,
          ),
        ),
        if (badge)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: colors.amberAccent,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showAddManualDialog(BuildContext context, WidgetRef ref) async {
    final payeeCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var flow = FlowType.spend;
    var method = PaymentMethod.upi;
    const category = 'General Spend';

    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: const Text('Add Manual Entry'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: payeeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Payee Or Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount (₹)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<FlowType>(
                    initialValue: flow,
                    decoration: const InputDecoration(
                      labelText: 'Flow',
                      border: OutlineInputBorder(),
                    ),
                    items: FlowType.values
                        .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                        .toList(),
                    onChanged: (v) => setState(() => flow = v ?? FlowType.spend),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentMethod>(
                    initialValue: method,
                    decoration: const InputDecoration(
                      labelText: 'Payment Method',
                      border: OutlineInputBorder(),
                    ),
                    items: PaymentMethod.values
                        .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => method = v ?? PaymentMethod.upi),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Note (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save Entry'),
              ),
            ],
          ),
        ),
      );

      if (saved != true || !context.mounted) return;
      final paise = MoneyFormat.parseRupeesToPaise(amountCtrl.text);
      final payee = payeeCtrl.text.trim();
      if (paise == null || paise <= 0 || payee.isEmpty) {
        WorkbenchFeedback.show(
          context,
          'Enter A Valid Payee And Positive Amount',
          isError: true,
        );
        return;
      }

      final store = ref.read(workbenchStoreProvider);
      final accounts = await store.getAccounts();
      final targetAccount =
          accounts.isNotEmpty ? accounts.first.id : 'acct_default_bank';
      if (accounts.isEmpty) {
        await store.addOrUpdateAccount(
          const AccountRecord(
            id: 'acct_default_bank',
            name: 'Primary Bank',
            institution: 'Manual',
            last4: '0000',
            kind: AccountKind.bank,
          ),
        );
      }

      final now = ref.read(clockProvider).now().toUtc();
      final txn = FinancialTransaction(
        id: 'txn_manual_${now.microsecondsSinceEpoch}',
        fingerprint: 'manual_${now.microsecondsSinceEpoch}_${payee.hashCode}',
        accountId: targetAccount,
        flow: flow,
        amountPaise: paise,
        isDebit: flow != FlowType.income,
        paymentMethod: method,
        category: flow == FlowType.income ? 'Income' : category,
        payee: payee,
        note: noteCtrl.text.trim(),
        effectiveAt: now,
        hasExplicitUserChoice: true,
      );

      await store.addManualTransaction(txn);
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Manual Entry Saved');
      }
    } finally {
      payeeCtrl.dispose();
      amountCtrl.dispose();
      noteCtrl.dispose();
    }
  }

  String _formatTime(DateTime utc) {
    final loc = WorkbenchTime.istLocation();
    final local = WorkbenchTime.toLocal(utc, loc);
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class _PaceRingPainter extends CustomPainter {
  const _PaceRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 8;
    const stroke = 10.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PaceRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
