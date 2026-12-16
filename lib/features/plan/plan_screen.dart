import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../domain/models/financial_models.dart';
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
          final budgets = prefs?.categoryBudgetsPaise ?? const {};

          // Payday planning math using integer paise division
          final paydayUtc = prefs?.nextPaydayAt;
          final paydayLocal = paydayUtc != null
              ? WorkbenchTime.startOfDay(WorkbenchTime.toLocal(paydayUtc, loc))
              : null;
          final todayStart = WorkbenchTime.startOfDay(now);
          final daysToPayday = paydayLocal != null
              ? (paydayLocal.difference(todayStart).inDays).clamp(1, 365)
              : null;
          final dailySafePaise = (daysToPayday != null &&
                  comm.afterCommitmentsPaise != null &&
                  comm.afterCommitmentsPaise! > 0)
              ? comm.afterCommitmentsPaise! ~/ daysToPayday
              : null;

          final categories = {
            ...snapshot.categoryBreakdown.keys,
            ...budgets.keys,
          }.toList()
            ..sort();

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
                title: 'Payday Planning',
                subtitle: paydayLocal == null
                    ? 'Set Your Next Payday To Calculate Daily Safe Pace'
                    : '$daysToPayday Days Until ${paydayLocal.day}/${paydayLocal.month}/${paydayLocal.year}',
                trailing: TextButton(
                  onPressed: () => _pickPayday(context, ref, paydayLocal ?? now),
                  child: Text(paydayLocal == null ? 'Set Payday' : 'Change'),
                ),
                child: dailySafePaise != null
                    ? Row(
                        children: [
                          AmountText(
                            dailySafePaise,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Text(' / Day Safe Pace'),
                        ],
                      )
                    : Text(
                        paydayLocal == null
                            ? 'Payday Not Configured'
                            : 'Daily Pace Unavailable',
                        style: Theme.of(context).textTheme.titleMedium,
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Category Budgets',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _setCategoryBudgetDialog(context, ref),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Set Budget'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (categories.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Category Spending Or Budgets Recorded This Month.'),
                  ),
                )
              else
                ...categories.map((cat) {
                  final spent = snapshot.categoryBreakdown[cat] ?? 0;
                  final limit = budgets[cat];
                  final ratio = (limit != null && limit > 0)
                      ? (spent / limit).clamp(0.0, 1.0)
                      : null;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  cat,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                              AmountText(
                                spent,
                                useTrueMinusForPositive: true,
                              ),
                              if (limit != null) ...[
                                const Text(' / '),
                                AmountText(limit),
                              ],
                            ],
                          ),
                          if (ratio != null) ...[
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: prefs?.amountsHidden == true ? 0 : ratio,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Bills & Reminders',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _addReminderDialog(context, ref),
                    child: const Text('Add Reminder'),
                  ),
                ],
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(
                    '${comm.unmatchedCommitments.length} Active Bills · ${comm.overdueCommitments.length} Overdue',
                  ),
                  subtitle: const Text(
                    'Reminders Never Mark A Payment As Posted Without Matching Evidence.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/deductions'),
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

  Future<void> _pickPayday(
    BuildContext context,
    WidgetRef ref,
    DateTime initial,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 1),
      lastDate: DateTime(initial.year + 2),
      helpText: 'Select Next Payday',
    );
    if (picked == null || !context.mounted) return;
    await ref.read(preferencesProvider.notifier).setPaydayDate(picked);
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Next Payday Updated');
    }
  }

  Future<void> _setCategoryBudgetDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    var category = 'Food & Dining';
    final amountCtrl = TextEditingController();
    const categories = [
      'Food & Dining',
      'Groceries',
      'Transport',
      'Bills & Utilities',
      'Shopping',
      'Health',
      'Entertainment',
      'General Spend',
    ];

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Set Category Budget'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => category = v ?? category),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Monthly Target (₹, 0 Removes)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save Budget'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(amountCtrl.text) ?? 0;
    await ref
        .read(preferencesProvider.notifier)
        .setCategoryBudget(category, paise);
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Category Budget Updated');
    }
  }

  Future<void> _addReminderDialog(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Payment Reminder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Reminder Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Expected Amount (₹)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save Reminder'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(amountCtrl.text);
    final title = titleCtrl.text.trim();
    if (paise == null || paise <= 0 || title.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter Valid Reminder Title And Amount',
        isError: true,
      );
      return;
    }
    final now = ref.read(clockProvider).now().toUtc();
    await ref.read(workbenchStoreProvider).saveCommitment(
          CommitmentItem(
            id: 'rem_${now.microsecondsSinceEpoch}',
            title: title,
            amountPaise: paise,
            dueAt: now.add(const Duration(days: 5)),
            category: 'Bills & Utilities',
            isIncluded: false,
            isReminderOnly: true,
          ),
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(
        context,
        'Reminder Added (Does Not Mark Payment Posted)',
      );
    }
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
