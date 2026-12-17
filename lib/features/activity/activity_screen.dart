import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../domain/engines/ledger_isolate_resolver.dart';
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
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final filter = ref.watch(activityFilterProvider);
    final txnsAsync = ref.watch(activityTransactionsProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));

    final hasActiveFilters =
        filter.flow != null ||
        filter.searchQuery.isNotEmpty ||
        filter.year != null ||
        filter.category != null ||
        filter.accountId != null;

    const monthsFull = [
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
    final periodYear = filter.year ?? now.year;
    final periodMonth = filter.month ?? now.month;
    final periodTitle = filter.day != null
        ? '${filter.day} ${monthsFull[periodMonth - 1]} $periodYear'
        : (filter.year != null
              ? '${monthsFull[periodMonth - 1]} $periodYear'
              : 'All Dates');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Activity',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Review transactions',
                    icon: const Icon(Icons.inbox_outlined),
                    onPressed: () => _review(context),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.tonalPill,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      tooltip: 'Search Payments',
                      icon: Icon(_showSearch ? Icons.close : Icons.search),
                      onPressed: () {
                        setState(() => _showSearch = !_showSearch);
                        if (!_showSearch && _searchController.text.isNotEmpty) {
                          _searchController.clear();
                          ref
                              .read(activityFilterProvider.notifier)
                              .update(filter.copyWith(searchQuery: ''));
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.tonalPill,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      tooltip: 'Filter By Day',
                      icon: const Icon(Icons.filter_list_rounded),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: now,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(now.year + 1),
                          helpText: 'Browse Day',
                        );
                        if (picked == null || !context.mounted) return;
                        ref
                            .read(activityFilterProvider.notifier)
                            .update(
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
                  ),
                ],
              ),
            ),
            if (_showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search Payee, Category, Or Note',
                    filled: true,
                    fillColor: colors.tonalPill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    ref
                        .read(activityFilterProvider.notifier)
                        .update(filter.copyWith(searchQuery: value));
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      if (filter.year == null) {
                        ref
                            .read(activityFilterProvider.notifier)
                            .update(
                              filter.copyWith(
                                year: now.year,
                                month: now.month,
                                clearDay: true,
                              ),
                            );
                      } else {
                        ref
                            .read(activityFilterProvider.notifier)
                            .update(filter.copyWith(clearPeriod: true));
                      }
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          periodTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, size: 18),
                      ],
                    ),
                  ),
                  if (hasActiveFilters) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        ref
                            .read(activityFilterProvider.notifier)
                            .update(const ActivityFilter());
                        WorkbenchFeedback.show(
                          context,
                          'Activity Filters Cleared',
                        );
                      },
                      child: const Text('Clear'),
                    ),
                  ],
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  _pillFilter(
                    colors,
                    label: 'All',
                    selected: filter.flow == null,
                    onTap: () => ref
                        .read(activityFilterProvider.notifier)
                        .update(filter.copyWith(clearFlow: true)),
                  ),
                  const SizedBox(width: 8),
                  _pillFilter(
                    colors,
                    label: 'Spending',
                    selected: filter.flow == FlowType.spend,
                    onTap: () => ref
                        .read(activityFilterProvider.notifier)
                        .update(filter.copyWith(flow: FlowType.spend)),
                  ),
                  const SizedBox(width: 8),
                  _pillFilter(
                    colors,
                    label: 'Money In',
                    selected: filter.flow == FlowType.income,
                    onTap: () => ref
                        .read(activityFilterProvider.notifier)
                        .update(filter.copyWith(flow: FlowType.income)),
                  ),
                  const SizedBox(width: 8),
                  _pillFilter(
                    colors,
                    label: 'Transfers',
                    selected: filter.flow == FlowType.transfer,
                    onTap: () => ref
                        .read(activityFilterProvider.notifier)
                        .update(filter.copyWith(flow: FlowType.transfer)),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.credit_card_outlined, size: 16),
                    label: const Text('CC Activity'),
                    onPressed: () => context.push('/accounts/cc-activity'),
                  ),
                ],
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

                  // Group SQL-ordered items by local calendar day for headers
                  final sections = <_DaySection>[];
                  for (final txn in items) {
                    final local = WorkbenchTime.toLocal(txn.effectiveAt, loc);
                    final key = '${local.year}-${local.month}-${local.day}';
                    if (sections.isEmpty || sections.last.key != key) {
                      sections.add(
                        _DaySection(key: key, day: local, txns: [txn]),
                      );
                    } else {
                      sections.last.txns.add(txn);
                    }
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: sections.length,
                    itemBuilder: (context, idx) {
                      final sec = sections[idx];
                      final daySpend = sec.txns
                          .where((t) => t.isEligiblePersonalSpend)
                          .fold<int>(
                            0,
                            (s, t) => s + t.effectivePersonalAmountPaise,
                          );
                      const wds = [
                        'Mon',
                        'Tue',
                        'Wed',
                        'Thu',
                        'Fri',
                        'Sat',
                        'Sun',
                      ];
                      const ms = [
                        'Jan',
                        'Feb',
                        'Mar',
                        'Apr',
                        'May',
                        'Jun',
                        'Jul',
                        'Aug',
                        'Sep',
                        'Oct',
                        'Nov',
                        'Dec',
                      ];
                      final header =
                          '${wds[sec.day.weekday - 1]} ${sec.day.day} ${ms[sec.day.month - 1]}${sec.day.year == now.year ? '' : ' ${sec.day.year}'}';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  header,
                                  style: TextStyle(
                                    color: colors.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  daySpend == 0
                                      ? '✓ No Spending'
                                      : '${MoneyFormat.formatPaise(daySpend, masked: masked)} Spent',
                                  style: TextStyle(
                                    color: daySpend == 0
                                        ? colors.mintAccent
                                        : colors.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...sec.txns.map((txn) {
                            final name = _displayPayee(txn);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: colors.tonalPill,
                                  child: Text(
                                    name.characters.first.toUpperCase(),
                                    style: TextStyle(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  {
                                    if (txn.category != 'General Spend')
                                      txn.category,
                                    if (txn.flow != FlowType.spend)
                                      txn.flow.label,
                                    if (txn.paymentMethod !=
                                        PaymentMethod.other)
                                      txn.paymentMethod.label,
                                    if (txn.category == 'General Spend' &&
                                        txn.flow == FlowType.spend &&
                                        txn.paymentMethod ==
                                            PaymentMethod.other)
                                      'Payment',
                                  }.join(' · '),
                                  style: TextStyle(color: colors.textMuted),
                                ),
                                trailing: AmountText(
                                  txn.flow == FlowType.spend
                                      ? txn.effectivePersonalAmountPaise
                                      : txn.amountPaise,
                                  useTrueMinusForPositive:
                                      txn.flow == FlowType.spend,
                                  showPlusForPositive:
                                      txn.flow == FlowType.income,
                                  debtHighlight: txn.flow == FlowType.spend,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                onTap: () => _openPaymentDetail(context, txn),
                              ),
                            );
                          }),
                        ],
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
      ),
    );
  }

  String _displayPayee(FinancialTransaction txn) {
    final raw = txn.payee.trim();
    if (txn.hasExplicitUserChoice && raw.isNotEmpty) return raw;
    final cleaned = raw.replaceAll(RegExp(r'^[._\s]+|[._\s]+$'), '');
    if (cleaned.isEmpty ||
        const {'report', 'be credited'}.contains(cleaned.toLowerCase())) {
      return txn.isDebit ? 'Outgoing payment' : 'Incoming payment';
    }
    return cleaned;
  }

  Widget _pillFilter(
    WorkbenchColors colors, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      selectedColor: colors.pinkAccent,
      backgroundColor: colors.tonalPill,
      side: BorderSide.none,
      labelStyle: TextStyle(
        color: selected ? colors.onPinkAccent : colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => onTap(),
    );
  }

  void _review(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => Consumer(
        builder: (_, watchRef, _) {
          final data = watchRef.watch(ledgerSnapshotProvider).asData?.value;
          final masked =
              watchRef.watch(preferencesProvider).asData?.value.amountsHidden ??
              false;
          if (data == null) return const LinearProgressIndicator();
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Review transactions',
                  style: Theme.of(sheet).textTheme.titleLarge,
                ),
                ListTile(
                  leading: const Icon(Icons.label_outline),
                  title: const Text('Label spending'),
                  subtitle: Text(
                    '${data.unlabelledGroups.length} groups without a label',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheet);
                    context.push('/label-spending');
                  },
                ),
                if (data.transferSuggestions.isNotEmpty)
                  _buildNeedsYouCard(
                    sheet,
                    WorkbenchColors.of(sheet),
                    data,
                    masked,
                  )
                else
                  const ListTile(title: Text('No transfers to review')),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNeedsYouCard(
    BuildContext context,
    WorkbenchColors colors,
    LedgerResolutionSnapshot snapshot,
    bool masked,
  ) {
    final suggestion = snapshot.transferSuggestions.first;
    final debitTxn = snapshot.resolvedTransactions
        .where(
          (FinancialTransaction t) => t.id == suggestion.debitTransactionId,
        )
        .firstOrNull;
    final credit = snapshot.resolvedTransactions
        .where((t) => t.id == suggestion.creditTransactionId)
        .firstOrNull;
    final payee = debitTxn == null
        ? 'Outgoing payment'
        : _displayPayee(debitTxn);
    final incoming = credit == null
        ? 'Incoming payment'
        : _displayPayee(credit);
    final date = debitTxn == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(
            WorkbenchTime.toLocal(
              debitTxn.effectiveAt,
              WorkbenchTime.istLocation(),
            ),
          );

    return Card(
      color: colors.amberSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.amberAccent.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 8, color: colors.amberAccent),
                const SizedBox(width: 8),
                Text(
                  'Possible transfers · ${snapshot.transferSuggestions.length}',
                  style: TextStyle(
                    color: colors.amberAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${MoneyFormat.formatPaise(suggestion.amountPaise, masked: masked)} · $date',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Debit · $payee\nCredit · $incoming\n\nWas this a transfer between your accounts?',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.pinkAccent,
                    foregroundColor: colors.onPinkAccent,
                  ),
                  onPressed: () async {
                    await ref
                        .read(workbenchStoreProvider)
                        .confirmTransferPair(
                          debitTransactionId: suggestion.debitTransactionId,
                          creditTransactionId: suggestion.creditTransactionId,
                        );
                    await ref.read(ledgerSnapshotProvider.notifier).refresh();
                    if (context.mounted) {
                      WorkbenchFeedback.show(
                        context,
                        'Confirmed As Own-Account Transfer',
                      );
                    }
                  },
                  child: const Text('Transfer'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.tonalPill,
                    side: BorderSide.none,
                  ),
                  onPressed: debitTxn == null
                      ? null
                      : () async {
                          await ref
                              .read(workbenchStoreProvider)
                              .saveTransactionEdit(
                                updated: debitTxn.copyWith(
                                  flow: FlowType.spend,
                                  hasExplicitUserChoice: true,
                                ),
                                previous: debitTxn,
                              );
                          await ref
                              .read(ledgerSnapshotProvider.notifier)
                              .refresh();
                          if (context.mounted) {
                            WorkbenchFeedback.show(context, 'Kept As Spending');
                          }
                        },
                  child: const Text('Spending'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.tonalPill,
                    side: BorderSide.none,
                  ),
                  onPressed: debitTxn == null
                      ? null
                      : () async {
                          await ref
                              .read(workbenchStoreProvider)
                              .saveTransactionEdit(
                                updated: debitTxn.copyWith(
                                  flow: FlowType.notMe,
                                  hasExplicitUserChoice: true,
                                ),
                                previous: debitTxn,
                              );
                          await ref
                              .read(ledgerSnapshotProvider.notifier)
                              .refresh();
                          if (context.mounted) {
                            WorkbenchFeedback.show(context, 'Marked As Not Me');
                          }
                        },
                  child: const Text('Not Me'),
                ),
              ],
            ),
          ],
        ),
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

class _DaySection {
  _DaySection({required this.key, required this.day, required this.txns});
  final String key;
  final DateTime day;
  final List<FinancialTransaction> txns;
}
