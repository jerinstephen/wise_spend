import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../providers/workbench_providers.dart';
import '../activity/payment_detail_sheet.dart';
import '../shared/workbench_widgets.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final selectedMonth = ref.watch(insightsMonthProvider);
    final top10Async = ref.watch(top10SpendsProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;

    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));
    final isCurrentMonth = selectedMonth.year > now.year ||
        (selectedMonth.year == now.year && selectedMonth.month >= now.month);

    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final monthLabel =
        '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}';

    final barColors = [
      colors.lavenderAccent,
      colors.pinkAccent,
      colors.mintAccent,
      colors.amberAccent,
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Insights',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: colors.tonalPill,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Previous Month',
                        icon: const Icon(Icons.chevron_left, size: 18),
                        onPressed: () => ref
                            .read(insightsMonthProvider.notifier)
                            .previousMonth(),
                      ),
                      Text(
                        monthLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Next Month',
                        icon: const Icon(Icons.chevron_right, size: 18),
                        onPressed: isCurrentMonth
                            ? null
                            : () => ref
                                .read(insightsMonthProvider.notifier)
                                .nextMonth(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            snapshotAsync.when(
              skipLoadingOnReload: true,
              data: (snapshot) {
                final lp = snapshot.monthlyLabelProgress;
                final maxCat = snapshot.categoryBreakdown.values.isNotEmpty
                    ? snapshot.categoryBreakdown.values.first
                    : 1;
                final smsPaymentCount = snapshot.resolvedTransactions
                    .where((t) => t.isEligiblePersonalSpend)
                    .length;
                final subMonthly =
                    snapshot.categoryBreakdown['Subscriptions'] ?? 0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Spent This Month',
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AmountText(
                              snapshot.monthlySpendPaise,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$smsPaymentCount Payments From Ledger',
                              style: TextStyle(color: colors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (lp.unlabelledPercent > 0 &&
                        snapshot.unlabelledGroups.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Card(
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
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${lp.unlabelledPercent}% Of This Month Sits In Generic Spend, Which Does Not Tell You Much.',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: lp.labelledPercent / 100.0,
                                        minHeight: 6,
                                        backgroundColor: colors.tonalPill,
                                        valueColor: AlwaysStoppedAnimation(
                                          colors.amberAccent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${lp.labelledPercent}% Labelled',
                                    style: TextStyle(
                                      color: colors.amberAccent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: colors.amberAccent,
                                  foregroundColor: const Color(0xFF221806),
                                  minimumSize: const Size.fromHeight(46),
                                ),
                                onPressed: () =>
                                    context.push('/label-spending'),
                                child: const Text(
                                  'Label The Biggest Groups',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Where It Went',
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (snapshot.categoryBreakdown.isEmpty)
                              Text(
                                'No Category Spend Recorded Yet.',
                                style: TextStyle(color: colors.textMuted),
                              )
                            else
                              ...snapshot.categoryBreakdown.entries
                                  .toList()
                                  .asMap()
                                  .entries
                                  .map((indexed) {
                                final idx = indexed.key;
                                final entry = indexed.value;
                                final color =
                                    barColors[idx % barColors.length];
                                final ratio = maxCat > 0
                                    ? (entry.value / maxCat).clamp(0.0, 1.0)
                                    : 0.0;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            entry.key,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          AmountText(entry.value),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(99),
                                        child: LinearProgressIndicator(
                                          value: masked ? 0 : ratio,
                                          minHeight: 7,
                                          backgroundColor: colors.tonalPill,
                                          valueColor:
                                              AlwaysStoppedAnimation(color),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                    if (subMonthly > 0) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colors.tonalPill,
                            child: Icon(
                              Icons.autorenew,
                              color: colors.mintAccent,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            '${MoneyFormat.formatPaise(subMonthly, masked: masked)} A Month Is ${MoneyFormat.formatPaise(subMonthly * 12, masked: masked)} A Year.',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Worth A Look At Your Subscriptions?',
                            style: TextStyle(color: colors.textMuted),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('Summary Unavailable'),
            ),
            const SizedBox(height: 18),
            Text(
              'Top 10 Spends · $monthLabel',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            top10Async.when(
              skipLoadingOnReload: true,
              data: (rows) {
                if (rows.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('No Eligible Payments In $monthLabel.'),
                    ),
                  );
                }
                return Card(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 40,
                              child: Text(
                                'Day',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Payee',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ),
                            Text(
                              'Personal',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      ...rows.map(
                        (row) => ListTile(
                          dense: true,
                          leading: SizedBox(
                            width: 32,
                            child: Text(
                              row.dayOfMonth.toString().padLeft(2, '0'),
                            ),
                          ),
                          title: Text(row.payee),
                          subtitle: Text(row.transaction.category),
                          trailing: AmountText(
                            row.personalAmountPaise,
                            useTrueMinusForPositive: true,
                            debtHighlight: true,
                          ),
                          onTap: () {
                            showModalBottomSheet<void>(
                              context: context,
                              useRootNavigator: true,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (_) => PaymentDetailSheet(
                                transaction: row.transaction,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Failed To Load Top 10 Spends'),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: () => ref.invalidate(top10SpendsProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
