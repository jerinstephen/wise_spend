import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final loc = WorkbenchTime.istLocation();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          if (filter.flow != null ||
              filter.searchQuery.isNotEmpty ||
              filter.year != null)
            TextButton(
              onPressed: () {
                _searchController.clear();
                ref.read(activityFilterProvider.notifier).update(
                      const ActivityFilter(),
                    );
                WorkbenchFeedback.show(context, 'Activity Filters Cleared');
              },
              child: const Text('Clear Filters'),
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
          Expanded(
            child: txnsAsync.when(
              skipLoadingOnReload: true,
              data: (items) {
                if (items.isEmpty) {
                  final hasFilter = filter.flow != null ||
                      filter.searchQuery.isNotEmpty ||
                      filter.year != null;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        hasFilter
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
                              showPlusForPositive:
                                  txn.flow == FlowType.income,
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
