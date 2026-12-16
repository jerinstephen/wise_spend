import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../data/database/workbench_database.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

final waitingListProvider =
    FutureProvider.autoDispose<List<WaitingListItemRow>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.waitingListItems).get();
});

final savingsGoalsProvider =
    FutureProvider.autoDispose<List<SavingsGoalRow>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.savingsGoals).get();
});

class MindfulScreen extends ConsumerWidget {
  const MindfulScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waitAsync = ref.watch(waitingListProvider);
    final goalsAsync = ref.watch(savingsGoalsProvider);
    final snapshot = ref.watch(ledgerSnapshotProvider).asData?.value;

    final recurringCounts = <String, ({int count, int totalPaise})>{};
    if (snapshot != null) {
      for (final t in snapshot.resolvedTransactions) {
        if (!t.isEligiblePersonalSpend) continue;
        final cur = recurringCounts[t.payee];
        recurringCounts[t.payee] = (
          count: (cur?.count ?? 0) + 1,
          totalPaise: (cur?.totalPaise ?? 0) + t.effectivePersonalAmountPaise,
        );
      }
    }
    final recurringPayees =
        recurringCounts.entries.where((e) => e.value.count >= 2).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mindful Spending')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Check Before You Buy',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Compare A Potential Purchase Against Your Safe-To-Spend Balance And Weekly Allowance. Waiting-List Decisions Never Create Bank Movements.',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            _checkBeforeYouBuyDialog(context, ref, snapshot),
                        icon: const Icon(Icons.balance_outlined),
                        label: const Text('Check Purchase Impact'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _addWaitingItemDialog(context, ref),
                        icon: const Icon(Icons.hourglass_bottom),
                        label: const Text('Add To Waiting List'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Waiting List',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          waitAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Your Waiting List Is Empty.'),
                  ),
                );
              }
              return Column(
                children: items
                    .map(
                      (item) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(item.title),
                          subtitle: Text('${item.status} · ${item.reason}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AmountText(item.pricePaise),
                              IconButton(
                                tooltip: 'Mark Skipped',
                                icon: const Icon(Icons.check_circle_outline),
                                onPressed: () async {
                                  final db = ref.read(databaseProvider);
                                  await db
                                      .into(db.waitingListItems)
                                      .insertOnConflictUpdate(
                                        WaitingListItemsCompanion(
                                          id: Value(item.id),
                                          title: Value(item.title),
                                          pricePaise: Value(item.pricePaise),
                                          reason: Value(item.reason),
                                          status: const Value('SKIPPED'),
                                          createdAt: Value(item.createdAt),
                                          remindAt: Value(item.remindAt),
                                        ),
                                      );
                                  ref.invalidate(waitingListProvider);
                                  if (context.mounted) {
                                    WorkbenchFeedback.show(
                                      context,
                                      'Marked As Skipped (No Bank Movement Created)',
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const Text('Could Not Load Waiting List'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Savings Goals',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () => _addGoalDialog(context, ref),
                child: const Text('New Goal'),
              ),
            ],
          ),
          goalsAsync.when(
            data: (goals) {
              if (goals.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Savings Goals Configured.'),
                  ),
                );
              }
              return Column(
                children: goals.map((g) {
                  final progress = g.targetPaise > 0
                      ? (g.savedPaise / g.targetPaise).clamp(0.0, 1.0)
                      : 0.0;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  g.title,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                              Row(
                                children: [
                                  AmountText(g.savedPaise),
                                  const Text(' / '),
                                  AmountText(g.targetPaise),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: progress),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () =>
                                  _contributeGoalDialog(context, ref, g),
                              child: const Text('Add Contribution'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const Text('Could Not Load Savings Goals'),
          ),
          const SizedBox(height: 16),
          Text(
            'Recurring Spending Review',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (recurringPayees.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No Repeat Payees Flagged Yet.'),
              ),
            )
          else
            ...recurringPayees.map(
              (entry) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(entry.key),
                  subtitle: Text('${entry.value.count} Payments'),
                  trailing: AmountText(
                    entry.value.totalPaise,
                    useTrueMinusForPositive: true,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _checkBeforeYouBuyDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic snapshot,
  ) async {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final paise = MoneyFormat.parseRupeesToPaise(priceCtrl.text) ?? 0;
          final int? afterCommit =
              snapshot?.commitmentEvaluation.afterCommitmentsPaise as int?;
          final int? weeklyLeft =
              snapshot?.weeklyAllowance.remainingPaise as int?;
          final afterSafe =
              afterCommit != null ? afterCommit - paise : null;
          final afterWeekly =
              weeklyLeft != null ? weeklyLeft - paise : null;

          return AlertDialog(
            title: const Text('Check Before You Buy'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Item Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Price (₹)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  if (paise > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Safe To Spend After:'),
                        AmountText(
                          afterSafe,
                          debtHighlight: afterSafe != null && afterSafe < 0,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Weekly Left After:'),
                        AmountText(
                          afterWeekly,
                          debtHighlight:
                              afterWeekly != null && afterWeekly < 0,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'skip'),
                child: const Text('Skip'),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, 'wait'),
                child: const Text('Wait 72 Hours'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'buy'),
                child: const Text('Record Purchase'),
              ),
            ],
          );
        },
      ),
    );

    if (choice == null || !context.mounted) return;
    final title = titleCtrl.text.trim();
    final paise = MoneyFormat.parseRupeesToPaise(priceCtrl.text);
    if (title.isEmpty || paise == null || paise <= 0) {
      WorkbenchFeedback.show(
        context,
        'Enter A Valid Item And Price',
        isError: true,
      );
      return;
    }

    final now = ref.read(clockProvider).now().toUtc();
    if (choice == 'wait' || choice == 'skip') {
      final db = ref.read(databaseProvider);
      await db.into(db.waitingListItems).insert(
            WaitingListItemsCompanion(
              id: Value('wait_${now.microsecondsSinceEpoch}'),
              title: Value(title),
              pricePaise: Value(paise),
              reason: Value(
                choice == 'skip'
                    ? 'Skipped In Check Before You Buy'
                    : '72-Hour Cooling Off',
              ),
              status: Value(choice == 'skip' ? 'SKIPPED' : 'WAITING'),
              createdAt: Value(now),
              remindAt: Value(now.add(const Duration(days: 3))),
            ),
          );
      ref.invalidate(waitingListProvider);
      if (context.mounted) {
        WorkbenchFeedback.show(
          context,
          choice == 'skip'
              ? 'Purchase Skipped (No Bank Movement Created)'
              : 'Saved To Waiting List (No Bank Movement Created)',
        );
      }
      return;
    }

    if (choice == 'buy') {
      final store = ref.read(workbenchStoreProvider);
      final accounts = await store.getAccounts();
      final acctId =
          accounts.isNotEmpty ? accounts.first.id : 'acct_default_bank';
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'txn_cbyb_${now.microsecondsSinceEpoch}',
          fingerprint: 'cbyb_${now.microsecondsSinceEpoch}_${title.hashCode}',
          accountId: acctId,
          flow: FlowType.spend,
          amountPaise: paise,
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'Shopping',
          payee: title,
          note: 'Approved Via Check Before You Buy',
          effectiveAt: now,
          hasExplicitUserChoice: true,
        ),
      );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Purchase Recorded');
      }
    }
  }

  Future<void> _contributeGoalDialog(
    BuildContext context,
    WidgetRef ref,
    SavingsGoalRow goal,
  ) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add To ${goal.title}'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Contribution Amount (₹)',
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
            child: const Text('Add Amount'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final addPaise = MoneyFormat.parseRupeesToPaise(ctrl.text);
    if (addPaise == null || addPaise <= 0) {
      WorkbenchFeedback.show(
        context,
        'Enter A Positive Contribution Amount',
        isError: true,
      );
      return;
    }
    final db = ref.read(databaseProvider);
    await db.into(db.savingsGoals).insertOnConflictUpdate(
          SavingsGoalsCompanion(
            id: Value(goal.id),
            title: Value(goal.title),
            targetPaise: Value(goal.targetPaise),
            savedPaise: Value(goal.savedPaise + addPaise),
            targetDate: Value(goal.targetDate),
          ),
        );
    ref.invalidate(savingsGoalsProvider);
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Savings Goal Updated');
    }
  }

  Future<void> _addWaitingItemDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add To Waiting List'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Estimated Price (₹)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Cooling-Off Note',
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
            child: const Text('Save To Waiting List'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(priceCtrl.text);
    final title = titleCtrl.text.trim();
    if (paise == null || paise <= 0 || title.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter Valid Item Name And Price',
        isError: true,
      );
      return;
    }
    final now = ref.read(clockProvider).now().toUtc();
    final db = ref.read(databaseProvider);
    await db.into(db.waitingListItems).insert(
          WaitingListItemsCompanion(
            id: Value('wait_${now.microsecondsSinceEpoch}'),
            title: Value(title),
            pricePaise: Value(paise),
            reason: Value(reasonCtrl.text.trim()),
            status: const Value('WAITING'),
            createdAt: Value(now),
            remindAt: Value(now.add(const Duration(days: 3))),
          ),
        );
    ref.invalidate(waitingListProvider);
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Saved To Waiting List');
    }
  }

  Future<void> _addGoalDialog(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Savings Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Goal Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Target Amount (₹)',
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
            child: const Text('Save Goal'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(targetCtrl.text);
    final title = titleCtrl.text.trim();
    if (paise == null || paise <= 0 || title.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter Valid Goal Name And Target',
        isError: true,
      );
      return;
    }
    final now = ref.read(clockProvider).now().toUtc();
    final db = ref.read(databaseProvider);
    await db.into(db.savingsGoals).insert(
          SavingsGoalsCompanion(
            id: Value('goal_${now.microsecondsSinceEpoch}'),
            title: Value(title),
            targetPaise: Value(paise),
            savedPaise: const Value(0),
          ),
        );
    ref.invalidate(savingsGoalsProvider);
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Savings Goal Created');
    }
  }
}
