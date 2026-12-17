import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../activity/payment_detail_sheet.dart';
import '../shared/workbench_widgets.dart';

class CcActivityScreen extends ConsumerStatefulWidget {
  const CcActivityScreen({super.key, this.initialCardId});

  final String? initialCardId;

  @override
  ConsumerState<CcActivityScreen> createState() => _CcActivityScreenState();
}

class _CcActivityScreenState extends ConsumerState<CcActivityScreen> {
  final _searchCtrl = TextEditingController();
  bool _showSearch = false;
  String? _selectedCardId;
  FlowType? _flowFilter;
  int? _year;
  int? _month;
  int? _day;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedCardId = widget.initialCardId;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;
    final db = ref.watch(databaseProvider);
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));

    DateTime? start;
    DateTime? end;
    if (_year != null && _month != null && _day != null) {
      start = tz.TZDateTime(loc, _year!, _month!, _day!).toUtc();
      end = tz.TZDateTime(loc, _year!, _month!, _day! + 1).toUtc();
    } else if (_year != null && _month != null) {
      start = WorkbenchTime.startOfMonth(loc, _year!, _month!).toUtc();
      end = WorkbenchTime.nextMonthStart(loc, _year!, _month!).toUtc();
    }

    final hasFilters = _selectedCardId != null ||
        _flowFilter != null ||
        _year != null ||
        _searchQuery.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CC Activity'),
        actions: [
          IconButton(
            tooltip: 'Search Card Payments',
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch && _searchQuery.isNotEmpty) {
                  _searchCtrl.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
          IconButton(
            tooltip: 'Filter By Day',
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: DateTime(2020),
                lastDate: DateTime(now.year + 1),
                helpText: 'Browse Card Day',
              );
              if (picked == null || !context.mounted) return;
              setState(() {
                _year = picked.year;
                _month = picked.month;
                _day = picked.day;
              });
              WorkbenchFeedback.show(
                context,
                'Showing ${picked.day}/${picked.month}/${picked.year}',
              );
            },
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final visibleCards = snapshot.cardDetails
              .map((d) => d.card)
              .toList(growable: false);
          final visibleCardIds = visibleCards.map((c) => c.id).toList();
          if (visibleCardIds.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No Visible Credit Cards Configured Yet.'),
              ),
            );
          }
          final activeCardId = (_selectedCardId != null &&
                  visibleCardIds.contains(_selectedCardId))
              ? _selectedCardId
              : null;
          final cardMap = {for (final c in visibleCards) c.id: c};

          return Column(
            children: [
              if (_showSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: TextField(
                    controller: _searchCtrl,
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
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: FutureBuilder<int>(
                  future: db.queryCreditCardActivitySpendPaise(
                    visibleCardIds: visibleCardIds,
                    cardAccountId: activeCardId,
                    startInclusive: start,
                    endExclusive: end,
                    searchQuery: _searchQuery,
                  ),
                  builder: (context, sumSnap) {
                    return SummaryMetricCard(
                      title: activeCardId != null
                          ? '${cardMap[activeCardId]!.name} Spend'
                          : 'Total Credit Card Spend',
                      subtitle: _day != null
                          ? 'Selected Day · $_day/$_month/$_year'
                          : (_year != null
                              ? 'Selected Month · $_month/$_year'
                              : 'All Dates · ${visibleCards.length} Visible Cards'),
                      trailing: hasFilters
                          ? TextButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _selectedCardId = null;
                                  _flowFilter = null;
                                  _year = null;
                                  _month = null;
                                  _day = null;
                                  _searchQuery = '';
                                });
                                WorkbenchFeedback.show(
                                  context,
                                  'CC Activity Filters Cleared',
                                );
                              },
                              child: const Text('Clear'),
                            )
                          : null,
                      child: AmountText(
                        sumSnap.data ?? 0,
                        debtHighlight: (sumSnap.data ?? 0) > 0,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    );
                  },
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    _chip(
                      colors,
                      label: 'All Cards',
                      selected: activeCardId == null,
                      onTap: () => setState(() => _selectedCardId = null),
                    ),
                    const SizedBox(width: 8),
                    ...visibleCards.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _chip(
                          colors,
                          label: '${c.institution} ••${c.last4}',
                          selected: activeCardId == c.id,
                          onTap: () => setState(() => _selectedCardId = c.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    _chip(
                      colors,
                      label: 'All',
                      selected: _flowFilter == null,
                      onTap: () => setState(() => _flowFilter = null),
                    ),
                    const SizedBox(width: 8),
                    _chip(
                      colors,
                      label: 'Spending',
                      selected: _flowFilter == FlowType.spend,
                      onTap: () => setState(() => _flowFilter = FlowType.spend),
                    ),
                    const SizedBox(width: 8),
                    _chip(
                      colors,
                      label: 'Repayments',
                      selected: _flowFilter == FlowType.repayment,
                      onTap: () =>
                          setState(() => _flowFilter = FlowType.repayment),
                    ),
                    const SizedBox(width: 8),
                    _chip(
                      colors,
                      label: 'Excluded',
                      selected: _flowFilter == FlowType.excluded,
                      onTap: () =>
                          setState(() => _flowFilter = FlowType.excluded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<FinancialTransaction>>(
                  future: db.queryCreditCardActivity(
                    visibleCardIds: visibleCardIds,
                    cardAccountId: activeCardId,
                    startInclusive: start,
                    endExclusive: end,
                    searchQuery: _searchQuery,
                    flow: _flowFilter,
                    limit: 50,
                  ),
                  builder: (context, listSnap) {
                    if (!listSnap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final items = listSnap.data!;
                    if (items.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            hasFilters
                                ? 'No Matching Card Spending For Selected Filters.'
                                : 'No Credit Card Spending Recorded Yet.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    final sections = <_CcDaySection>[];
                    for (final txn in items) {
                      final local =
                          WorkbenchTime.toLocal(txn.effectiveAt, loc);
                      final key = '${local.year}-${local.month}-${local.day}';
                      if (sections.isEmpty || sections.last.key != key) {
                        sections.add(
                          _CcDaySection(key: key, day: local, txns: [txn]),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                        ? '✓ No Card Spend'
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
                              final card = cardMap[txn.accountId] ??
                                  cardMap[txn.linkedAccountId];
                              final cardTag = card != null
                                  ? ' ••${card.last4}'
                                  : (txn.isCardFundedUpi ? ' · Card UPI' : '');
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: colors.tonalPill,
                                    child: Text(
                                      txn.payee.isNotEmpty
                                          ? txn.payee.characters.first
                                              .toUpperCase()
                                          : 'C',
                                      style: TextStyle(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    txn.payee,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${txn.category} · ${txn.flow.label}$cardTag',
                                    style: TextStyle(
                                      color: colors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  trailing: AmountText(
                                    txn.effectivePersonalAmountPaise,
                                    useTrueMinusForPositive:
                                        txn.isEligiblePersonalSpend,
                                    showPlusForPositive: !txn.isDebit,
                                    debtHighlight: txn.isEligiblePersonalSpend,
                                  ),
                                  onTap: () => showModalBottomSheet<void>(
                                    context: context,
                                    useRootNavigator: true,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (_) =>
                                        PaymentDetailSheet(transaction: txn),
                                  ),
                                ),
                              );
                            }),
                          ],
                        );
                      },
                    );
                  },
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

  Widget _chip(
    WorkbenchColors colors, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: colors.pinkAccent,
      labelStyle: TextStyle(
        color: selected ? colors.onPinkAccent : colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _CcDaySection {
  _CcDaySection({required this.key, required this.day, required this.txns});
  final String key;
  final DateTime day;
  final List<FinancialTransaction> txns;
}
