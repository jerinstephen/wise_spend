import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../domain/engines/category_batch_planner.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  String _selectedLimitCategory = 'Food';
  int _stepperPaise = 200000; // ₹2,000 default starter stepper

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));
    const shortMonths = [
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

    return Scaffold(
      body: SafeArea(
        child: snapshotAsync.when(
          skipLoadingOnReload: true,
          data: (snapshot) {
            final comm = snapshot.commitmentEvaluation;
            final weekly = snapshot.weeklyAllowance;
            final pace = snapshot.dailyPaceSummary;
            final budgets = prefs?.categoryBudgetsPaise ?? const {};

            final bankCash = snapshot.bankBalanceResult.combinedBalancePaise;
            final bills = comm.remainingObligationsPaise;
            final savings = prefs?.savingsToProtectPaise ?? 0;
            final freeToSpend = pace?.freeToSpendPaise;
            final dailyPace = pace?.dailyPacePaise ?? 0;
            final daysToPayday = pace?.daysToPayday ?? 1;
            final paydayDate = pace?.nextPaydayDate ?? now;

            final totalAlloc = (bankCash != null && bankCash > 0)
                ? bankCash
                : 1;
            final billsFlex = ((bills / totalAlloc) * 1000).round().clamp(
              0,
              1000,
            );
            final savingsFlex = ((savings / totalAlloc) * 1000).round().clamp(
              0,
              1000,
            );
            final freeFlex =
                ((freeToSpend != null && freeToSpend > 0
                            ? freeToSpend / totalAlloc
                            : 0.0) *
                        1000)
                    .round()
                    .clamp(0, 1000);

            final upcoming = [
              ...comm.unmatchedCommitments,
              ...comm.overdueCommitments,
            ];
            final coveredCardIds = {
              for (final c in comm.unmatchedCommitments)
                if (c.cardAccountId != null) c.cardAccountId!,
            };
            final cardObligations = snapshot.cardDetails
                .where(
                  (d) =>
                      !coveredCardIds.contains(d.card.id) &&
                      d.deductionsLiabilityPaise > 0,
                )
                .toList(growable: false);

            final catList = {
              ...CategoryBatchPlanner.defaultCategories,
              ...(prefs?.customCategories ?? const <String>[]),
            }.toList();
            if (!catList.contains(_selectedLimitCategory)) {
              _selectedLimitCategory = catList.first;
            }
            final spentInSelected =
                snapshot.categoryBreakdown[_selectedLimitCategory] ??
                (snapshot.categoryBreakdown['Food & Dining'] ?? 0);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Plan',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$daysToPayday Days To Payday · ${paydayDate.day} ${shortMonths[paydayDate.month - 1]}',
                            style: TextStyle(color: colors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => context.push('/deductions'),
                      icon: const Icon(Icons.fact_check_outlined, size: 18),
                      label: const Text('Deductions'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Until Payday Allocation Card (Page 6)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bankCash != null
                              ? 'Bank balance · ${MoneyFormat.formatPaise(bankCash, masked: masked)}'
                              : 'Payday Allocation',
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: SizedBox(
                            height: 10,
                            child: Row(
                              children: [
                                if (billsFlex > 0)
                                  Expanded(
                                    flex: billsFlex,
                                    child: Container(
                                      color: colors.lavenderAccent,
                                    ),
                                  ),
                                if (savingsFlex > 0)
                                  Expanded(
                                    flex: savingsFlex,
                                    child: Container(color: colors.pinkAccent),
                                  ),
                                Expanded(
                                  flex: freeFlex > 0 ? freeFlex : 1,
                                  child: Container(
                                    color: bankCash == null
                                        ? colors.tonalPill
                                        : colors.mintAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _allocRow(
                          dotColor: colors.lavenderAccent,
                          label: 'Bills And EMIs',
                          trailing: AmountText(bills),
                        ),
                        if (comm.cardLiabilityPaise > 0) ...[
                          const SizedBox(height: 6),
                          _allocRow(
                            dotColor: colors.debtRed,
                            label: 'CC Outstanding Included',
                            trailing: AmountText(
                              comm.cardLiabilityPaise,
                              debtHighlight: true,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.circle_outlined,
                              size: 12,
                              color: colors.textMuted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Savings To Protect',
                                style: TextStyle(color: colors.textMuted),
                              ),
                            ),
                            if (savings == 0)
                              InkWell(
                                onTap: () => context.push('/set-pace'),
                                child: Text(
                                  'Add',
                                  style: TextStyle(
                                    color: colors.pinkAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            else
                              AmountText(savings),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _allocRow(
                          dotColor: colors.mintAccent,
                          label: 'Free To Spend',
                          trailing: AmountText(
                            freeToSpend,
                            debtHighlight: comm.isShortfall,
                          ),
                        ),
                        const Divider(height: 24),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              bankCash != null
                                  ? "That's ${MoneyFormat.formatPaise(dailyPace, masked: masked)} A Day"
                                  : 'Add a balance to see your daily pace',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push('/set-pace'),
                              child: Text(
                                'Edit Plan',
                                style: TextStyle(
                                  color: colors.pinkAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // What You May Have Left This Month (Salary hidden!)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: colors.mintAccent,
                    ),
                    title: const Text(
                      'What You May Have Left This Month',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      comm.leftForMonthPaise != null
                          ? 'After EMIs, Loans, Commitments & Card Liability'
                          : 'Set Private Monthly Salary In Plan To View',
                      style: TextStyle(color: colors.textMuted, fontSize: 12.5),
                    ),
                    trailing: comm.leftForMonthPaise != null
                        ? AmountText(
                            comm.leftForMonthPaise,
                            debtHighlight: comm.leftForMonthPaise! < 0,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          )
                        : Text(
                            'Set Salary',
                            style: TextStyle(
                              color: colors.pinkAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                    onTap: () => context.push(
                      comm.leftForMonthPaise != null
                          ? '/deductions'
                          : '/set-pace',
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Coming Up (Page 6)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Coming Up',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Wrap(
                      spacing: 4,
                      children: [
                        TextButton(
                          onPressed: () => context.push('/deductions'),
                          child: Text(
                            '+ Add Commitment',
                            style: TextStyle(
                              color: colors.mintAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _addReminderDialog(context, ref),
                          child: Text(
                            '+ Add Reminder',
                            style: TextStyle(
                              color: colors.pinkAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (upcoming.isEmpty && cardObligations.isEmpty)
                  Card(
                    child: ListTile(
                      title: const Text('No Upcoming Bills Or Reminders'),
                      subtitle: Text(
                        'Reminders Never Mark A Payment As Posted Without Matching Evidence.',
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ),
                  )
                else ...[
                  ...upcoming.take(3).map((item) {
                    final due = WorkbenchTime.toLocal(item.dueAt, loc);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.tonalPill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                shortMonths[due.month - 1].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9,
                                  color: colors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${due.day}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        title: Text(
                          '${item.title} · ${MoneyFormat.formatPaise(item.amountPaise, masked: masked)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          item.isIncluded
                              ? '✓ Set Aside · Due ${due.day} ${shortMonths[due.month - 1]}'
                              : 'Reminder Only',
                          style: TextStyle(
                            color: item.isIncluded
                                ? colors.mintAccent
                                : colors.textMuted,
                          ),
                        ),
                        onTap: () => context.push('/deductions'),
                      ),
                    );
                  }),
                  ...cardObligations.map((d) {
                    final closeDate = d.cycleWindow.nextCloseDate;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.tonalPill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                shortMonths[closeDate.month - 1].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9,
                                  color: colors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${d.card.dueDay ?? closeDate.day}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        title: Text(
                          '${d.card.name} ••${d.card.last4} · ${MoneyFormat.formatPaise(d.deductionsLiabilityPaise, masked: masked)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '✓ CC Outstanding Included In Obligations',
                          style: TextStyle(color: colors.mintAccent),
                        ),
                        onTap: () =>
                            context.push('/accounts/card/${d.card.id}'),
                      ),
                    );
                  }),
                ],
                if (snapshot.recurringForecasts.any((f) => !f.alreadyCommitted)) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Upcoming Bills & EMIs (Detected)',
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/accounts/vendors'),
                        child: const Text('Vendors'),
                      ),
                    ],
                  ),
                  ...snapshot.recurringForecasts
                      .where((f) => !f.alreadyCommitted)
                      .take(4)
                      .map((f) {
                    final due = WorkbenchTime.toLocal(f.expectedDueAt, loc);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.tonalPill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                shortMonths[due.month - 1].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9,
                                  color: colors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${due.day}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        title: Text(
                          '${f.title} · ${MoneyFormat.formatPaise(f.estimatedPaise, masked: masked)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          f.sourceTag,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                        trailing: FilledButton(
                          onPressed: () async {
                            final store = ref.read(workbenchStoreProvider);
                            await store.saveVendorEntry(
                              rawPayeeOrKey: f.vendorKey,
                              displayName: f.title,
                              category: f.category,
                              flow: FlowType.spend,
                              isMonthlyCommitment: true,
                              defaultDueDay: due.day,
                              typicalAmountPaise: f.estimatedPaise,
                            );
                            await ref
                                .read(ledgerSnapshotProvider.notifier)
                                .refresh();
                            if (context.mounted) {
                              WorkbenchFeedback.show(
                                context,
                                'Added ${f.title} As Monthly Commitment',
                              );
                            }
                          },
                          child: const Text('Add'),
                        ),
                      ),
                    );
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Expected Detected Payments',
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AmountText(
                          snapshot.recurringForecasts
                              .where((f) => !f.alreadyCommitted)
                              .fold<int>(0, (s, f) => s + f.estimatedPaise),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                // Monthly Limits Stepper Card (Page 6)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Monthly Limits',
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Set a category limit',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choose a category and set a monthly spending limit.',
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colors.tonalPill,
                              child: Text(
                                _selectedLimitCategory[0].toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DropdownButton<String>(
                                    value: _selectedLimitCategory,
                                    isExpanded: true,
                                    underline: const SizedBox.shrink(),
                                    items: catList
                                        .map(
                                          (c) => DropdownMenuItem(
                                            value: c,
                                            child: Text(
                                              c,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() {
                                          _selectedLimitCategory = v;
                                          _stepperPaise = budgets[v] ?? 200000;
                                        });
                                      }
                                    },
                                  ),
                                  Text(
                                    '${MoneyFormat.formatPaise(spentInSelected, masked: masked)} spent this month',
                                    style: TextStyle(
                                      color: colors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: 'Decrease Limit',
                              style: IconButton.styleFrom(
                                backgroundColor: colors.tonalPill,
                              ),
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                setState(() {
                                  _stepperPaise = (_stepperPaise - 50000).clamp(
                                    50000,
                                    10000000,
                                  );
                                });
                              },
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  MoneyFormat.formatPaise(
                                    _stepperPaise,
                                    masked: masked,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Increase Limit',
                              style: IconButton.styleFrom(
                                backgroundColor: colors.tonalPill,
                              ),
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                setState(() {
                                  _stepperPaise = (_stepperPaise + 50000).clamp(
                                    50000,
                                    10000000,
                                  );
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.pinkAccent,
                            foregroundColor: colors.onPinkAccent,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () async {
                            await ref
                                .read(preferencesProvider.notifier)
                                .setCategoryBudget(
                                  _selectedLimitCategory,
                                  _stepperPaise,
                                );
                            if (context.mounted) {
                              WorkbenchFeedback.show(
                                context,
                                '$_selectedLimitCategory Limit Set',
                              );
                            }
                          },
                          child: Text(
                            'Set $_selectedLimitCategory Limit',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (budgets.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ...budgets.entries.map((e) {
                    final spent = snapshot.categoryBreakdown[e.key] ?? 0;
                    final ratio = e.value > 0
                        ? (spent / e.value).clamp(0.0, 1.0)
                        : 0.0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(e.key)),
                                AmountText(spent),
                                const Text(' / '),
                                AmountText(e.value),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: masked ? 0 : ratio,
                              color: colors.pinkAccent,
                              backgroundColor: colors.tonalPill,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 12),
                SummaryMetricCard(
                  title: 'Weekly Allowance (Resets Monday)',
                  subtitle: 'No Carryover Across Weeks',
                  child: AmountText(
                    weekly.remainingPaise,
                    debtHighlight: weekly.remainingPaise < 0,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: FilledButton(
              onPressed: () =>
                  ref.read(ledgerSnapshotProvider.notifier).refresh(),
              child: const Text('Retry'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _allocRow({
    required Color dotColor,
    required String label,
    required Widget trailing,
  }) {
    return Row(
      children: [
        Icon(Icons.circle, size: 10, color: dotColor),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        trailing,
      ],
    );
  }

  Future<void> _addReminderDialog(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Payment Reminder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Reminder Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Expected Amount (₹)',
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
            child: const Text('Save Reminder'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(amountCtrl.text);
    final title = titleCtrl.text.trim();
    if (paise == null || paise <= 0 || title.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter Valid Reminder Title And Amount',
        isError: true,
      );
      return;
    }
    final now = ref.read(clockProvider).now().toUtc();
    await ref
        .read(workbenchStoreProvider)
        .saveCommitment(
          CommitmentItem(
            id: 'rem_${now.microsecondsSinceEpoch}',
            title: title,
            amountPaise: paise,
            dueAt: now.add(const Duration(days: 5)),
            category: 'Bills & Utilities',
            isIncluded: false,
            isReminderOnly: true,
          ),
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(
        context,
        'Reminder Added (Does Not Mark Payment Posted)',
      );
    }
  }
}
