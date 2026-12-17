import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class SetYourPaceScreen extends ConsumerStatefulWidget {
  const SetYourPaceScreen({super.key});

  @override
  ConsumerState<SetYourPaceScreen> createState() => _SetYourPaceScreenState();
}

class _SetYourPaceScreenState extends ConsumerState<SetYourPaceScreen> {
  final _salaryCtrl = TextEditingController();
  DateTime? _selectedPayday;
  int _savingsProtectPaise = 0;
  bool _initializedFromPrefs = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _salaryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefsAsync = ref.watch(preferencesProvider);
    final prefs = prefsAsync.asData?.value;
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));

    if (!_initializedFromPrefs && prefs != null) {
      _initializedFromPrefs = true;
      _selectedPayday = prefs.nextPaydayAt != null
          ? WorkbenchTime.toLocal(prefs.nextPaydayAt!, loc)
          : DateTime(now.year, now.month, WorkbenchTime.daysInMonth(now.year, now.month));
      _savingsProtectPaise = prefs.savingsToProtectPaise;
      if (prefs.monthlySalaryPaise != null && prefs.monthlySalaryPaise! > 0) {
        _salaryCtrl.text = (prefs.monthlySalaryPaise! / 100).toStringAsFixed(0);
      }
    }

    final payday = _selectedPayday ??
        DateTime(now.year, now.month, WorkbenchTime.daysInMonth(now.year, now.month));
    final todayStart = WorkbenchTime.startOfDay(now);
    final paydayLocal = tzDateOnly(loc, payday);
    final days = paydayLocal.difference(todayStart).inDays.clamp(1, 365);

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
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
    final paydayLabel =
        '${weekdays[paydayLocal.weekday - 1]} ${paydayLocal.day} ${months[paydayLocal.month - 1]} ${paydayLocal.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Set Your Pace')),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final bankBal = snapshot.bankBalanceResult.combinedBalancePaise;
          final bills = snapshot.commitmentEvaluation.remainingObligationsPaise;
          final free = bankBal != null
              ? bankBal - bills - _savingsProtectPaise
              : null;
          final daily = (free != null && free > 0) ? free ~/ days : 0;
          final masked = prefs?.amountsHidden ?? false;

          final obligations = [
            ...snapshot.commitmentEvaluation.unmatchedCommitments,
            ...snapshot.commitmentEvaluation.matchedCommitments,
          ];

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Three Quick Answers Give You A Daily Amount You Can Actually Keep To.',
                      style: TextStyle(color: colors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _pickPayday(payday),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'When Is Your Next Payday?',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.tonalPill,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      paydayLabel,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'In $days Days',
                                      style: TextStyle(color: colors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Anything To Protect For Savings?',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _savingsChip(colors, '₹0', 0),
                                _savingsChip(colors, '₹2,000', 200000),
                                _savingsChip(colors, '₹5,000', 500000),
                                ChoiceChip(
                                  label: Text(
                                    (_savingsProtectPaise != 0 &&
                                            _savingsProtectPaise != 200000 &&
                                            _savingsProtectPaise != 500000)
                                        ? MoneyFormat.formatPaise(
                                            _savingsProtectPaise,
                                            masked: masked,
                                          )
                                        : 'Other',
                                  ),
                                  selected: _savingsProtectPaise != 0 &&
                                      _savingsProtectPaise != 200000 &&
                                      _savingsProtectPaise != 500000,
                                  onSelected: (_) => _promptCustomSavings(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bills Before Payday',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ticked Ones Are Set Aside From Your Pace.',
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (obligations.isEmpty)
                              Text(
                                'No Bills Or Obligations Recorded Yet.',
                                style: TextStyle(color: colors.textMuted),
                              )
                            else
                              ...obligations.map(
                                (item) => CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: item.isIncluded,
                                  activeColor: colors.mintAccent,
                                  title: Row(
                                    children: [
                                      Expanded(child: Text(item.title)),
                                      AmountText(item.amountPaise),
                                    ],
                                  ),
                                  subtitle: Text(
                                    'Due ${item.dueAt.day}/${item.dueAt.month}',
                                    style: TextStyle(color: colors.textMuted),
                                  ),
                                  onChanged: (val) async {
                                    await ref
                                        .read(workbenchStoreProvider)
                                        .saveCommitment(
                                          item.copyWith(isIncluded: val ?? true),
                                        );
                                    await ref
                                        .read(ledgerSnapshotProvider.notifier)
                                        .refresh();
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Monthly Salary (Private)',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Used Only To Calculate What You May Have Left This Month. Never Shown On Widgets.',
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _salaryCtrl,
                              obscureText: true,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Monthly Salary (₹, Optional)',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: colors.card,
                  border: Border(top: BorderSide(color: colors.hairline)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Pace',
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              bankBal == null
                                  ? 'Unavailable'
                                  : MoneyFormat.formatPaise(
                                      daily,
                                      masked: masked,
                                    ),
                              style: TextStyle(
                                color: colors.mintAccent,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (bankBal != null)
                              const Text(' A Day'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bankBal == null
                          ? 'Bank Balance Needed To Compute Daily Pace.'
                          : '${MoneyFormat.formatPaise(bankBal, masked: masked)} − ${MoneyFormat.formatPaise(bills, masked: masked)} Bills − ${MoneyFormat.formatPaise(_savingsProtectPaise, masked: masked)} Savings = ${MoneyFormat.formatPaise(free ?? 0, masked: masked)}, Spread Over $days Days',
                      style: TextStyle(color: colors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.pinkAccent,
                        foregroundColor: colors.onPinkAccent,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      onPressed: _isSaving ? null : () => _savePlan(payday),
                      child: const Text(
                        'Save Plan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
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
    );
  }

  Widget _savingsChip(WorkbenchColors colors, String label, int paise) {
    final selected = _savingsProtectPaise == paise;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: colors.pinkAccent,
      labelStyle: TextStyle(
        color: selected ? colors.onPinkAccent : colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _savingsProtectPaise = paise),
    );
  }

  DateTime tzDateOnly(dynamic loc, DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day);
  }

  Future<void> _pickPayday(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Select Next Payday',
    );
    if (picked != null && mounted) {
      setState(() => _selectedPayday = picked);
    }
  }

  Future<void> _promptCustomSavings() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Savings To Protect'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Amount (₹)',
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
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(ctrl.text);
    if (paise == null || paise < 0) {
      WorkbenchFeedback.show(
        context,
        'Enter A Valid Non-Negative Amount',
        isError: true,
      );
      return;
    }
    setState(() => _savingsProtectPaise = paise);
  }

  Future<void> _savePlan(DateTime payday) async {
    setState(() => _isSaving = true);
    try {
      await ref.read(preferencesProvider.notifier).setPaydayDate(payday);
      await ref
          .read(preferencesProvider.notifier)
          .setSavingsToProtectPaise(_savingsProtectPaise);
      final salaryRaw = _salaryCtrl.text.trim();
      final salaryPaise = salaryRaw.isNotEmpty
          ? MoneyFormat.parseRupeesToPaise(salaryRaw)
          : null;
      await ref
          .read(preferencesProvider.notifier)
          .setMonthlySalaryPaise(salaryPaise);
      if (!mounted) return;
      Navigator.of(context).pop();
      WorkbenchFeedback.show(context, 'Daily Pace Plan Saved');
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        WorkbenchFeedback.show(
          context,
          'Could Not Save Pace Plan',
          isError: true,
        );
      }
    }
  }
}
