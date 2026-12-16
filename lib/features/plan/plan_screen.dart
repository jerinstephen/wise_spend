import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/deductions'),
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Deductions'),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final monthlyLimit = prefs?.monthlyLimitPaise ?? 2500000;
          final monthlySpend = snapshot.monthlySpendPaise;
          final progress = monthlyLimit > 0
              ? (monthlySpend / monthlyLimit).clamp(0.0, 1.0)
              : 0.0;
          final comm = snapshot.commitmentEvaluation;
          final weekly = snapshot.weeklyAllowance;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Period: ${months[now.month - 1]} ${now.year}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 12),
              SummaryMetricCard(
                title: 'Monthly Spending Pace',
                subtitle:
                    'Reserved Commitments: ${prefs?.amountsHidden == true ? '••••' : MoneyFormat.formatPaise(comm.remainingObligationsPaise)}',
                trailing: TextButton(
                  onPressed: () => _editLimitDialog(
                    context,
                    ref,
                    title: 'Set Monthly Limit',
                    currentPaise: monthlyLimit,
                    onSave: (p) => ref
                        .read(preferencesProvider.notifier)
                        .setMonthlyLimitPaise(p),
                  ),
                  child: const Text('Edit Limit'),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AmountText(
                          monthlySpend,
                          useTrueMinusForPositive: true,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        AmountText(
                          monthlyLimit,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: prefs?.amountsHidden == true ? 0 : progress,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SummaryMetricCard(
                title: 'Safe To Spend (After Commitments)',
                subtitle: comm.combinedBankBalancePaise == null
                    ? 'Unavailable Until A Bank Balance Is Available'
                    : 'Combined Bank Cash Less ${comm.unmatchedCommitments.length} Included Obligations',
                onTap: () => context.push('/deductions'),
                child: AmountText(
                  comm.afterCommitmentsPaise,
                  debtHighlight: comm.isShortfall,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 12),
              SummaryMetricCard(
                title: 'Weekly Allowance',
                subtitle: 'Resets Every Monday With No Carryover',
                trailing: TextButton(
                  onPressed: () => _editLimitDialog(
                    context,
                    ref,
                    title: 'Set Weekly Allowance',
                    currentPaise: weekly.weeklyLimitPaise,
                    onSave: (p) => ref
                        .read(preferencesProvider.notifier)
                        .setWeeklyLimitPaise(p),
                  ),
                  child: const Text('Edit Weekly'),
                ),
                child: AmountText(
                  weekly.remainingPaise,
                  debtHighlight: weekly.remainingPaise < 0,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Category Spending This Month',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (snapshot.categoryBreakdown.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Category Spending Recorded This Month.'),
                  ),
                )
              else
                ...snapshot.categoryBreakdown.entries.map(
                  (e) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(e.key),
                      trailing: AmountText(
                        e.value,
                        useTrueMinusForPositive: true,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: FilledButton(
            onPressed: () => ref.read(ledgerSnapshotProvider.notifier).refresh(),
            child: const Text('Retry'),
          ),
        ),
      ),
    );
  }

  Future<void> _editLimitDialog(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required int currentPaise,
    required Future<void> Function(int) onSave,
  }) async {
    final ctrl = TextEditingController(text: (currentPaise ~/ 100).toString());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Limit Amount (₹)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save Limit'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(ctrl.text);
    if (paise == null || paise < 0) {
      WorkbenchFeedback.show(context, 'Enter A Valid Limit Amount', isError: true);
      return;
    }
    await onSave(paise);
    if (context.mounted) {
      WorkbenchFeedback.show(context, '$title Updated');
    }
  }
}
