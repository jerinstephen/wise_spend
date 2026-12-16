import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
                      trailing: AmountText(
                        b.balancePaise,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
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
}
