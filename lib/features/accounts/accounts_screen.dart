import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            tooltip: 'Add Account Or Card',
            icon: const Icon(Icons.add),
            onPressed: () => _addAccountDialog(context, ref),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final banks = snapshot.bankBalanceResult.perAccount;
          final cards = snapshot.cardDetails;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SummaryMetricCard(
                title: 'Combined Bank Cash',
                subtitle: snapshot.bankBalanceResult.usedManualFallback
                    ? 'Using Manual Balance Fallback'
                    : 'Reconciled From Latest Observations',
                child: AmountText(
                  snapshot.bankBalanceResult.combinedBalancePaise,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bank Accounts',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (banks.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Bank Accounts Configured Yet.'),
                  ),
                )
              else
                ...banks.map(
                  (b) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.account_balance_outlined),
                      title: Text('${b.account.name} · ••${b.account.last4}'),
                      subtitle: Text(
                        b.latestObservation != null
                            ? '${b.appliedMovementsCount} Later Movements Reconciled'
                            : (b.usedManualFallback
                                ? 'Manual Balance Fallback'
                                : 'No Balance Observation'),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AmountText(
                            b.balancePaise,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          IconButton(
                            tooltip: 'Record Balance Observation',
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () =>
                                _recordBalanceDialog(context, ref, b.account),
                          ),
                        ],
                      ),
                      onTap: () {
                        ref.read(activityFilterProvider.notifier).update(
                              ActivityFilter(accountId: b.account.id),
                            );
                        context.go('/activity');
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Credit Cards',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (cards.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Credit Cards Configured Yet.'),
                  ),
                )
              else
                ...cards.map(
                  (c) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.credit_card_outlined),
                      title: Text('${c.card.name} · ••${c.card.last4}'),
                      subtitle: Text(
                        'Close Day ${c.card.statementCloseDay} · Bill In ${c.cycleWindow.billInLabel}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AmountText(
                            c.statementRemainingPaise + c.unbilledChargesPaise,
                            debtHighlight: true,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Statement + Unbilled',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      onTap: () => context.push('/accounts/card/${c.card.id}'),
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

  Future<void> _addAccountDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final instCtrl = TextEditingController();
    final last4Ctrl = TextEditingController();
    final limitOrBalCtrl = TextEditingController();
    var kind = AccountKind.bank;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Account Or Card'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<AccountKind>(
                  initialValue: kind,
                  decoration: const InputDecoration(
                    labelText: 'Account Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: AccountKind.bank,
                      child: Text('Bank Account'),
                    ),
                    DropdownMenuItem(
                      value: AccountKind.creditCard,
                      child: Text('Credit Card'),
                    ),
                  ],
                  onChanged: (v) => setState(() => kind = v ?? AccountKind.bank),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Account Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: instCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Bank Or Issuer',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: last4Ctrl,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Last 4 Digits',
                    border: OutlineInputBorder(),
                  ),
                ),
                TextField(
                  controller: limitOrBalCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: kind == AccountKind.creditCard
                        ? 'Credit Limit (₹, Optional)'
                        : 'Manual Balance Fallback (₹, Optional)',
                    border: const OutlineInputBorder(),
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
              child: const Text('Save Account'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final name = nameCtrl.text.trim();
    final inst = instCtrl.text.trim();
    final last4 = last4Ctrl.text.trim().padLeft(4, '0');
    if (name.isEmpty || inst.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter Account Name And Institution',
        isError: true,
      );
      return;
    }
    final amountPaise = limitOrBalCtrl.text.trim().isNotEmpty
        ? MoneyFormat.parseRupeesToPaise(limitOrBalCtrl.text)
        : null;
    final now = ref.read(clockProvider).now().toUtc();
    await ref.read(workbenchStoreProvider).addOrUpdateAccount(
          AccountRecord(
            id: 'acct_${now.microsecondsSinceEpoch}',
            name: name,
            institution: inst,
            last4: last4,
            kind: kind,
            manualBalancePaise:
                kind == AccountKind.bank ? amountPaise : null,
            creditLimitPaise:
                kind == AccountKind.creditCard ? amountPaise : null,
          ),
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Account "$name" Added');
    }
  }

  Future<void> _recordBalanceDialog(
    BuildContext context,
    WidgetRef ref,
    AccountRecord account,
  ) async {
    final balCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update ${account.name} Balance'),
        content: TextField(
          controller: balCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Observed Balance (₹)',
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
            child: const Text('Save Observation'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(balCtrl.text);
    if (paise == null || paise < 0) {
      WorkbenchFeedback.show(
        context,
        'Enter A Valid Non-Negative Balance',
        isError: true,
      );
      return;
    }
    final now = ref.read(clockProvider).now().toUtc();
    await ref.read(workbenchStoreProvider).addBalanceObservation(
          BalanceObservation(
            id: 'obs_manual_${now.microsecondsSinceEpoch}',
            accountId: account.id,
            observedAt: now,
            balancePaise: paise,
          ),
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Balance Observation Recorded');
    }
  }
}
