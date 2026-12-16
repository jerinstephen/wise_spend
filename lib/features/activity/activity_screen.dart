import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';
import 'payment_detail_sheet.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(activityFilterProvider);
    final txnsAsync = ref.watch(activityTransactionsProvider);
    final snapshot = ref.watch(ledgerSnapshotProvider).asData?.value;
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));

    final hasActiveFilters = filter.flow != null ||
        filter.searchQuery.isNotEmpty ||
        filter.year != null ||
        filter.category != null ||
        filter.accountId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Filter By Day',
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: DateTime(2020),
                lastDate: DateTime(now.year + 1),
                helpText: 'Browse Day',
              );
              if (picked == null || !context.mounted) return;
              ref.read(activityFilterProvider.notifier).update(
                    filter.copyWith(
                      year: picked.year,
                      month: picked.month,
                      day: picked.day,
                    ),
                  );
              WorkbenchFeedback.show(
                context,
                'Showing ${picked.day}/${picked.month}/${picked.year}',
              );
            },
          ),
          if (hasActiveFilters)
            TextButton(
              onPressed: () {
                _searchController.clear();
                ref.read(activityFilterProvider.notifier).update(
                      const ActivityFilter(),
                    );
                WorkbenchFeedback.show(context, 'Activity Filters Cleared');
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search Payee, Category, Or Note',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                ref.read(activityFilterProvider.notifier).update(
                      filter.copyWith(searchQuery: value),
                    );
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Dates'),
                  selected: filter.year == null,
                  onSelected: (_) {
                    ref.read(activityFilterProvider.notifier).update(
                          filter.copyWith(clearPeriod: true),
                        );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Today'),
                  selected: filter.year == now.year &&
                      filter.month == now.month &&
                      filter.day == now.day,
                  onSelected: (_) {
                    ref.read(activityFilterProvider.notifier).update(
                          filter.copyWith(
                            year: now.year,
                            month: now.month,
                            day: now.day,
                          ),
                        );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('This Month'),
                  selected: filter.year == now.year &&
                      filter.month == now.month &&
                      filter.day == null,
                  onSelected: (_) {
                    ref.read(activityFilterProvider.notifier).update(
                          filter.copyWith(
                            year: now.year,
                            month: now.month,
                            clearDay: true,
                          ),
                        );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('All Flows'),
                  selected: filter.flow == null,
                  onSelected: (_) {
                    ref.read(activityFilterProvider.notifier).update(
                          filter.copyWith(clearFlow: true),
                        );
                  },
                ),
                const SizedBox(width: 8),
                ...FlowType.values.map(
                  (flow) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(flow.label),
                      selected: filter.flow == flow,
                      onSelected: (_) {
                        ref.read(activityFilterProvider.notifier).update(
                              filter.copyWith(flow: flow),
                            );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (snapshot != null && snapshot.transferSuggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.swap_horiz),
                  title: Text(
                    'Possible Transfer (${MoneyFormat.formatPaise(snapshot.transferSuggestions.first.amountPaise)})',
                  ),
                  subtitle: const Text(
                    'Matching Debit & Credit Found Across Accounts',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () async {
                      final s = snapshot.transferSuggestions.first;
                      await ref
                          .read(workbenchStoreProvider)
                          .confirmTransferPair(
                            debitTransactionId: s.debitTransactionId,
                            creditTransactionId: s.creditTransactionId,
                          );
                      await ref.read(ledgerSnapshotProvider.notifier).refresh();
                      ref.invalidate(activityTransactionsProvider);
                      if (context.mounted) {
                        WorkbenchFeedback.show(
                          context,
                          'Confirmed Own-Account Transfer',
                        );
                      }
                    },
                    child: const Text('Confirm'),
                  ),
                ),
              ),
            ),
          Expanded(
            child: txnsAsync.when(
              skipLoadingOnReload: true,
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        hasActiveFilters
                            ? 'No Matching Payments Found For Selected Filters.'
                            : 'No Payments Recorded Yet.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final txn = items[index];
                    final local = WorkbenchTime.toLocal(txn.effectiveAt, loc);
                    final dateLabel =
                        '${local.day}/${local.month}/${local.year}';

                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        title: Text(txn.payee),
                        subtitle: Text(
                          '${txn.category} · ${txn.flow.label} · ${txn.paymentMethod.label} · $dateLabel',
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AmountText(
                              txn.flow == FlowType.spend
                                  ? txn.effectivePersonalAmountPaise
                                  : txn.amountPaise,
                              useTrueMinusForPositive:
                                  txn.flow == FlowType.spend,
                              showPlusForPositive: txn.flow == FlowType.income,
                              debtHighlight: txn.flow == FlowType.spend,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (txn.isDuplicate)
                              Text(
                                'Duplicate',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                          ],
                        ),
                        onTap: () => _openPaymentDetail(context, txn),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Activity Data Unavailable'),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () =>
                          ref.invalidate(activityTransactionsProvider),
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

  void _openPaymentDetail(BuildContext context, FinancialTransaction txn) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PaymentDetailSheet(transaction: txn),
    );
  }
}
