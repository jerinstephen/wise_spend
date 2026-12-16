import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/time_utils.dart';
import '../../providers/workbench_providers.dart';
import '../activity/payment_detail_sheet.dart';
import '../shared/workbench_widgets.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final selectedMonth = ref.watch(insightsMonthProvider);
    final top10Async = ref.watch(top10SpendsProvider);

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

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          snapshotAsync.when(
            skipLoadingOnReload: true,
            data: (snapshot) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SummaryMetricCard(
                  title: 'Current Month Personal Spending',
                  subtitle:
                      '${snapshot.categoryBreakdown.length} Active Categories',
                  child: AmountText(
                    snapshot.monthlySpendPaise,
                    useTrueMinusForPositive: true,
                    debtHighlight: snapshot.monthlySpendPaise > 0,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Category Breakdown',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (snapshot.categoryBreakdown.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No Category Spend Recorded Yet.'),
                    ),
                  )
                else
                  ...snapshot.categoryBreakdown.entries.map(
                    (entry) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(entry.key),
                        trailing: AmountText(
                          entry.value,
                          useTrueMinusForPositive: true,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text('Summary Unavailable'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Top 10 Spends',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Previous Month',
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  ref.read(insightsMonthProvider.notifier).previousMonth();
                },
              ),
              Text(
                monthLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              IconButton(
                tooltip: 'Next Month',
                icon: const Icon(Icons.chevron_right),
                onPressed: isCurrentMonth
                    ? null
                    : () {
                        ref.read(insightsMonthProvider.notifier).nextMonth();
                      },
              ),
            ],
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
                            style: Theme.of(context).textTheme.bodyMedium,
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
    );
  }
}
