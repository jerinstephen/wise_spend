import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class DeductionsScreen extends ConsumerWidget {
  const DeductionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deductions'),
        actions: [
          IconButton(
            tooltip: 'Add Obligation',
            icon: const Icon(Icons.add),
            onPressed: () => _addCommitmentDialog(context, ref),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final eval = snapshot.commitmentEvaluation;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SummaryMetricCard(
                title: 'After Commitments',
                subtitle: eval.isShortfall
                    ? 'Shortfall — Obligations Exceed Bank Balance'
                    : 'Bank Balance Less Unmatched Included Obligations',
                child: AmountText(
                  eval.afterCommitmentsPaise,
                  debtHighlight: eval.isShortfall,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              _sectionHeader(context, 'Included Obligations'),
              if (eval.unmatchedCommitments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No Remaining Included Obligations.'),
                )
              else
                ...eval.unmatchedCommitments.map(
                  (c) => _commitmentTile(context, ref, c, status: 'Included'),
                ),
              const SizedBox(height: 16),
              _sectionHeader(context, 'Matched Payments'),
              if (eval.matchedCommitments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No Matched Payments Yet.'),
                )
              else
                ...eval.matchedCommitments.map(
                  (c) => _commitmentTile(context, ref, c, status: 'Matched'),
                ),
              if (eval.overdueCommitments.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionHeader(context, 'Overdue Items'),
                ...eval.overdueCommitments.map(
                  (c) => _commitmentTile(context, ref, c, status: 'Overdue'),
                ),
              ],
              if (eval.uncertainCommitments.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionHeader(context, 'Uncertain Matches'),
                ...eval.uncertainCommitments.map(
                  (c) => _commitmentTile(context, ref, c, status: 'Uncertain'),
                ),
              ],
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

  Widget _sectionHeader(BuildContext context, String text) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }

  Widget _commitmentTile(
    BuildContext context,
    WidgetRef ref,
    CommitmentItem item, {
    required String status,
  }) {
    final loc = WorkbenchTime.istLocation();
    final due = WorkbenchTime.toLocal(item.dueAt, loc);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        title: Text(item.title),
        subtitle: Text(
          '$status · Due ${due.day}/${due.month}/${due.year}${item.isEstimate ? ' · Estimate' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmountText(item.amountPaise),
            IconButton(
              tooltip: item.isIncluded ? 'Exclude' : 'Include',
              icon: Icon(
                item.isIncluded
                    ? Icons.check_box
                    : Icons.check_box_outline_blank,
              ),
              onPressed: () async {
                final updated = CommitmentItem(
                  id: item.id,
                  title: item.title,
                  amountPaise: item.amountPaise,
                  dueAt: item.dueAt,
                  category: item.category,
                  accountId: item.accountId,
                  cardAccountId: item.cardAccountId,
                  isIncluded: !item.isIncluded,
                  matchedTransactionId: item.matchedTransactionId,
                  isReminderOnly: item.isReminderOnly,
                  isEstimate: item.isEstimate,
                  isUncertainMatch: item.isUncertainMatch,
                );
                await ref.read(workbenchStoreProvider).saveCommitment(updated);
                await ref.read(ledgerSnapshotProvider.notifier).refresh();
                if (context.mounted) {
                  WorkbenchFeedback.show(
                    context,
                    updated.isIncluded
                        ? 'Obligation Included In Safe To Spend'
                        : 'Obligation Excluded From Safe To Spend',
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addCommitmentDialog(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    var isEstimate = false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Commitment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Obligation Title',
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
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: isEstimate,
                onChanged: (v) => setState(() => isEstimate = v ?? false),
                title: const Text('Estimated Amount'),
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
              child: const Text('Save Commitment'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(amountCtrl.text);
    final title = titleCtrl.text.trim();
    if (paise == null || paise <= 0 || title.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter Valid Title And Amount',
        isError: true,
      );
      return;
    }

    final now = ref.read(clockProvider).now().toUtc();
    await ref.read(workbenchStoreProvider).saveCommitment(
          CommitmentItem(
            id: 'comm_${now.microsecondsSinceEpoch}',
            title: title,
            amountPaise: paise,
            dueAt: now.add(const Duration(days: 7)),
            category: 'Bills & Utilities',
            isEstimate: isEstimate,
          ),
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Commitment Saved');
    }
  }
}
