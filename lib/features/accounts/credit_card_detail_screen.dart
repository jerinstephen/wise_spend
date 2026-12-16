import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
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
      appBar: AppBar(title: const Text('Credit Card Details')),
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
              Text(
                '${detail.card.name} (••${detail.card.last4})',
                style: Theme.of(context).textTheme.headlineSmall,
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
                'Payment Scenarios',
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
                      subtitle: Text(r.note.isEmpty ? 'Confirmed Repayment' : r.note),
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
}
