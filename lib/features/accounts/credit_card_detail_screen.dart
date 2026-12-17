import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class CreditCardDetailScreen extends ConsumerWidget {
  const CreditCardDetailScreen({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Credit Card Details'),
        actions: [
          IconButton(
            tooltip: 'CC Activity',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () =>
                context.push('/accounts/cc-activity?cardId=$cardId'),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final detail = snapshot.cardDetails
              .where((d) => d.card.id == cardId)
              .firstOrNull;
          if (detail == null) {
            return const Center(child: Text('Credit Card Not Found.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${detail.card.name} (••${detail.card.last4})',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _editCardSettingsDialog(
                      context,
                      ref,
                      detail.card,
                    ),
                    child: const Text('Edit Settings'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SummaryMetricCard(
                      title: 'Statement Remaining',
                      subtitle: detail.latestStatement == null
                          ? 'No Statement Recorded'
                          : 'Confirmed Repayments Deducted',
                      trailing: TextButton(
                        onPressed: () => _addStatementDialog(
                          context,
                          ref,
                          detail.card,
                          detail.cycleWindow,
                        ),
                        child: const Text('Add'),
                      ),
                      child: AmountText(
                        detail.statementRemainingPaise,
                        debtHighlight: detail.statementRemainingPaise > 0,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryMetricCard(
                      title: 'Unbilled Charges',
                      subtitle: 'Closes In ${detail.cycleWindow.billInLabel}',
                      child: AmountText(
                        detail.unbilledChargesPaise,
                        debtHighlight: detail.unbilledChargesPaise > 0,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SummaryMetricCard(
                title: detail.latestStatement?.isEmiOffer == true
                    ? 'Estimated outstanding · SMS bill quote'
                    : 'Total Card Outstanding',
                subtitle: prefs?.amountsHidden == true
                    ? 'Limit •••• · Deductions Liability ••••'
                    : (detail.effectiveCreditLimitPaise != null
                        ? 'Limit ${MoneyFormat.formatPaise(detail.effectiveCreditLimitPaise!)} · Deductions Liability ${MoneyFormat.formatPaise(detail.deductionsLiabilityPaise)}'
                        : 'Deductions Liability ${MoneyFormat.formatPaise(detail.deductionsLiabilityPaise)}'),
                child: AmountText(
                  detail.totalOutstandingPaise,
                  debtHighlight: detail.totalOutstandingPaise > 0,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 12),
              SummaryMetricCard(
                title: 'Available Credit',
                subtitle: detail.missingLimitSetting
                    ? 'Missing Credit Limit Setting'
                    : 'Separate From Bank Cash',
                child: AmountText(
                  detail.availableCreditPaise,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Cycle Plan & Payment Scenarios',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...detail.scenarios.map(
                (s) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(s.label),
                    subtitle: Text(
                      s.missingAprSetting
                          ? 'Missing APR Setting — Cannot Estimate Interest'
                          : 'Estimated Monthly Interest: ${prefs?.amountsHidden == true ? '••••' : MoneyFormat.formatPaise(s.estimatedInterestPaise ?? 0)}',
                    ),
                    trailing: AmountText(s.payPaise),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Repayment History',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (detail.repaymentHistory.isEmpty)
                const Text('No Confirmed Card Repayments Yet.')
              else
                ...detail.repaymentHistory.map(
                  (r) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(r.payee),
                      subtitle:
                          Text(r.note.isEmpty ? 'Confirmed Repayment' : r.note),
                      trailing: AmountText(r.amountPaise),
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

  Future<void> _editCardSettingsDialog(
    BuildContext context,
    WidgetRef ref,
    AccountRecord card,
  ) async {
    final limitCtrl = TextEditingController(
      text: card.creditLimitPaise != null
          ? (card.creditLimitPaise! / 100).toStringAsFixed(0)
          : '',
    );
    final closeDayCtrl = TextEditingController(
      text: (card.statementCloseDay > 0 ? card.statementCloseDay : 19)
          .toString(),
    );
    final aprCtrl = TextEditingController(
      text: card.aprBps != null ? (card.aprBps! / 100).toStringAsFixed(2) : '',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Card Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: limitCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Credit Limit (₹)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: closeDayCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Statement Close Day (1–31)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: aprCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Annual Interest Rate (% APR, Optional)',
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
            child: const Text('Save Card'),
          ),
        ],
      ),
    );

    if (ok != true || !context.mounted) return;
    final limitPaise = limitCtrl.text.trim().isNotEmpty
        ? MoneyFormat.parseRupeesToPaise(limitCtrl.text)
        : null;
    final fallbackDay =
        card.statementCloseDay > 0 ? card.statementCloseDay : 19;
    final closeDay =
        (int.tryParse(closeDayCtrl.text.trim()) ?? fallbackDay)
            .clamp(1, 31);
    final aprBps = aprCtrl.text.trim().isNotEmpty
        ? MoneyFormat.parseRupeesToPaise(aprCtrl.text)
        : null;

    await ref.read(workbenchStoreProvider).addOrUpdateAccount(
          AccountRecord(
            id: card.id,
            name: card.name,
            institution: card.institution,
            last4: card.last4,
            kind: card.kind,
            creditLimitPaise: limitPaise,
            statementCloseDay: closeDay,
            dueDay: card.dueDay,
            aprBps: aprBps,
            isIncluded: card.isIncluded,
          ),
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Card Settings Updated');
    }
  }

  Future<void> _addStatementDialog(
    BuildContext context,
    WidgetRef ref,
    AccountRecord card,
    dynamic window,
  ) async {
    final balCtrl = TextEditingController();
    final minCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Record Card Statement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: balCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Statement Balance (₹)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Minimum Due (₹)',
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
            child: const Text('Save Statement'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final balPaise = MoneyFormat.parseRupeesToPaise(balCtrl.text);
    final minPaise = MoneyFormat.parseRupeesToPaise(minCtrl.text) ?? 0;
    if (balPaise == null || balPaise < 0) {
      WorkbenchFeedback.show(
        context,
        'Enter A Valid Statement Balance',
        isError: true,
      );
      return;
    }

    final now = ref.read(clockProvider).now().toUtc();
    await ref.read(workbenchStoreProvider).saveCardStatement(
          CardStatement(
            id: 'stmt_${now.microsecondsSinceEpoch}',
            cardAccountId: card.id,
            cycleStart: window.previousCloseDate.toUtc().subtract(
                  const Duration(days: 30),
                ),
            cycleClose: window.previousCloseDate.toUtc(),
            dueDate: window.previousCloseDate.toUtc().add(
                  const Duration(days: 18),
                ),
            statementBalancePaise: balPaise,
            minimumDuePaise: minPaise,
            aprBps: card.aprBps,
          ),
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Card Statement Saved');
    }
  }
}
