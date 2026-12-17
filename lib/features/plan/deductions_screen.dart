import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    final prefs = ref.watch(preferencesProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deductions'),
        actions: [
          IconButton(
            tooltip: 'Notification Alerts',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/alerts'),
          ),
          IconButton(
            tooltip: 'Add Obligation',
            icon: const Icon(Icons.add),
            onPressed: () => _addOrEditCommitmentDialog(context, ref),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final eval = snapshot.commitmentEvaluation;
          final masked = prefs?.amountsHidden ?? false;
          final coveredCardIds = {
            for (final c in eval.unmatchedCommitments)
              if (c.cardAccountId != null) c.cardAccountId!,
          };
          final cardObligations = snapshot.cardDetails
              .where(
                (d) =>
                    !coveredCardIds.contains(d.card.id) &&
                    d.deductionsLiabilityPaise > 0,
              )
              .toList(growable: false);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SummaryMetricCard(
                title: 'After Commitments',
                subtitle: eval.isShortfall
                    ? 'Shortfall — Obligations & Card Liability Exceed Bank Balance'
                    : 'Bank Balance Less Obligations & Card Liability (${masked ? '₹ ••••••' : MoneyFormat.formatPaise(eval.cardLiabilityPaise)})',
                child: AmountText(
                  eval.afterCommitmentsPaise,
                  debtHighlight: eval.isShortfall,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              if (eval.leftForMonthPaise != null) ...[
                const SizedBox(height: 12),
                SummaryMetricCard(
                  title: 'What You May Have Left This Month',
                  subtitle: 'After EMIs, Loans, Commitments & Card Liability',
                  child: AmountText(
                    eval.leftForMonthPaise,
                    debtHighlight: eval.leftForMonthPaise! < 0,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _sectionHeader(context, 'Included Obligations'),
              if (eval.unmatchedCommitments.isEmpty && cardObligations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No Remaining Included Obligations.'),
                )
              else ...[
                ...eval.unmatchedCommitments.map(
                  (c) => _commitmentTile(
                    context,
                    ref,
                    c,
                    snapshot.resolvedTransactions,
                    status: 'Included',
                  ),
                ),
                ...cardObligations.map(
                  (d) {
                    final dueLabel = d.card.dueDay != null
                        ? 'Due Day ${d.card.dueDay}'
                        : 'Cycle Close ${d.cycleWindow.nextCloseDate.day}/${d.cycleWindow.nextCloseDate.month}';
                    final totalDiff =
                        d.totalOutstandingPaise != d.deductionsLiabilityPaise
                            ? ' · Total ${MoneyFormat.formatPaise(d.totalOutstandingPaise, masked: masked)}'
                            : '';
                    return Card(
                      margin: const EdgeInsets.only(top: 8),
                      child: ListTile(
                        leading: const Icon(Icons.credit_card_outlined),
                        title: Text(
                          '${d.card.name} ••${d.card.last4} · Credit Card Outstanding',
                        ),
                        subtitle: Text(
                          'Included · $dueLabel$totalDiff',
                        ),
                        trailing: AmountText(
                          d.deductionsLiabilityPaise,
                          debtHighlight: true,
                        ),
                        onTap: () =>
                            context.push('/accounts/card/${d.card.id}'),
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 16),
              _sectionHeader(context, 'Matched Payments'),
              if (eval.matchedCommitments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No Matched Payments Yet.'),
                )
              else
                ...eval.matchedCommitments.map(
                  (c) => _commitmentTile(
                    context,
                    ref,
                    c,
                    snapshot.resolvedTransactions,
                    status: 'Matched',
                  ),
                ),
              if (eval.overdueCommitments.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionHeader(context, 'Overdue Items'),
                ...eval.overdueCommitments.map(
                  (c) => _commitmentTile(
                    context,
                    ref,
                    c,
                    snapshot.resolvedTransactions,
                    status: 'Overdue',
                  ),
                ),
              ],
              if (eval.uncertainCommitments.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionHeader(context, 'Uncertain Matches'),
                ...eval.uncertainCommitments.map(
                  (c) => _commitmentTile(
                    context,
                    ref,
                    c,
                    snapshot.resolvedTransactions,
                    status: 'Uncertain',
                  ),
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
    CommitmentItem item,
    List<FinancialTransaction> txns, {
    required String status,
  }) {
    final loc = WorkbenchTime.istLocation();
    final due = WorkbenchTime.toLocal(item.dueAt, loc);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        title: Text(item.title),
        subtitle: Text(
          '$status · ${item.frequency.label} · Due ${due.day}/${due.month}/${due.year}${item.isEstimate ? ' · Estimate' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AmountText(item.amountPaise),
            PopupMenuButton<String>(
              tooltip: 'Obligation Actions',
              onSelected: (action) async {
                final store = ref.read(workbenchStoreProvider);
                switch (action) {
                  case 'toggle':
                    await store.saveCommitment(
                      item.copyWith(isIncluded: !item.isIncluded),
                    );
                    await ref.read(ledgerSnapshotProvider.notifier).refresh();
                    if (context.mounted) {
                      WorkbenchFeedback.show(
                        context,
                        !item.isIncluded
                            ? 'Obligation Included'
                            : 'Obligation Excluded',
                      );
                    }
                  case 'match':
                    await _matchPaymentDialog(context, ref, item, txns);
                  case 'unmatch':
                    await store.saveCommitment(
                      item.copyWith(
                        clearMatchedTransaction: true,
                        isUncertainMatch: false,
                      ),
                    );
                    await ref.read(ledgerSnapshotProvider.notifier).refresh();
                    if (context.mounted) {
                      WorkbenchFeedback.show(context, 'Payment Match Cleared');
                    }
                  case 'edit':
                    await _addOrEditCommitmentDialog(
                      context,
                      ref,
                      existing: item,
                    );
                  case 'delete':
                    await store.deleteCommitment(item.id);
                    await ref.read(ledgerSnapshotProvider.notifier).refresh();
                    if (context.mounted) {
                      WorkbenchFeedback.show(context, 'Obligation Deleted');
                    }
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(
                    item.isIncluded ? 'Exclude From Safe Spend' : 'Include In Safe Spend',
                  ),
                ),
                const PopupMenuItem(
                  value: 'match',
                  child: Text('Match To Payment'),
                ),
                if (item.matchedTransactionId != null || item.isUncertainMatch)
                  const PopupMenuItem(
                    value: 'unmatch',
                    child: Text('Clear Match / Uncertain Flag'),
                  ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit Obligation'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete Obligation'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _matchPaymentDialog(
    BuildContext context,
    WidgetRef ref,
    CommitmentItem item,
    List<FinancialTransaction> txns,
  ) async {
    final eligible = txns
        .where((t) => !t.isDuplicate && t.isDebit)
        .take(20)
        .toList(growable: false);
    if (eligible.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'No Eligible Debit Payments Available To Match',
        isError: true,
      );
      return;
    }

    final selected = await showDialog<FinancialTransaction>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Match "${item.title}"'),
        children: eligible
            .map(
              (t) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, t),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(t.payee)),
                    AmountText(t.amountPaise),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected == null || !context.mounted) return;
    await ref.read(workbenchStoreProvider).matchAndRollCommitment(
          item: item,
          transactionId: selected.id,
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(
        context,
        item.frequency == CommitmentFrequency.monthly
            ? 'Matched & Scheduled Next Month EMI'
            : 'Matched Obligation To ${selected.payee}',
      );
    }
  }

  Future<void> _addOrEditCommitmentDialog(
    BuildContext context,
    WidgetRef ref, {
    CommitmentItem? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null ? (existing.amountPaise / 100).toStringAsFixed(0) : '',
    );
    var isEstimate = existing?.isEstimate ?? false;
    var frequency = existing?.frequency ?? CommitmentFrequency.once;
    var category = existing?.category ?? 'Loan & EMI';
    var dueAt = existing?.dueAt ??
        ref.read(clockProvider).now().toUtc().add(const Duration(days: 7));

    const categories = [
      'Loan & EMI',
      'Bills & Utilities',
      'Vendor & Inventory',
      'Rent & Housing',
      'Other Commitment',
    ];
    if (!categories.contains(category)) {
      category = categories.first;
    }

    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: Text(existing == null ? 'Add Commitment' : 'Edit Commitment'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Obligation Title (E.g. Car Loan EMI, Vendor)',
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
                  const Text(
                    'Frequency',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: CommitmentFrequency.values.map((f) {
                      return ChoiceChip(
                        label: Text(f.label),
                        selected: frequency == f,
                        onSelected: (_) => setState(() => frequency = f),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => category = v ?? categories.first),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_outlined, size: 18),
                    title: const Text('Due Date'),
                    trailing: Text(
                      '${dueAt.day}/${dueAt.month}/${dueAt.year}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dueAt,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                        helpText: 'Select Due Date',
                      );
                      if (picked != null) {
                        setState(() {
                          dueAt = DateTime.utc(
                            picked.year,
                            picked.month,
                            picked.day,
                            12,
                          );
                        });
                      }
                    },
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isEstimate,
                    onChanged: (v) => setState(() => isEstimate = v ?? false),
                    title: const Text('Estimated Amount'),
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
              id: existing?.id ?? 'comm_${now.microsecondsSinceEpoch}',
              title: title,
              amountPaise: paise,
              dueAt: dueAt,
              category: category,
              accountId: existing?.accountId,
              cardAccountId: existing?.cardAccountId,
              isIncluded: existing?.isIncluded ?? true,
              matchedTransactionId: existing?.matchedTransactionId,
              isReminderOnly: existing?.isReminderOnly ?? false,
              isEstimate: isEstimate,
              isUncertainMatch: existing?.isUncertainMatch ?? false,
              frequency: frequency,
            ),
          );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Commitment Saved');
      }
    } finally {
      titleCtrl.dispose();
      amountCtrl.dispose();
    }
  }
}
