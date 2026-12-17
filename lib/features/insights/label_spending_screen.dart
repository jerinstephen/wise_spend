import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../data/repositories/workbench_store.dart';
import '../../domain/engines/category_batch_planner.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class LabelSpendingScreen extends ConsumerStatefulWidget {
  const LabelSpendingScreen({super.key});

  @override
  ConsumerState<LabelSpendingScreen> createState() =>
      _LabelSpendingScreenState();
}

class _LabelSpendingScreenState extends ConsumerState<LabelSpendingScreen> {
  final Set<String> _skippedPayees = {};
  BatchLabelUndoToken? _lastUndo;
  bool _isBusy = false;

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final loc = WorkbenchTime.istLocation();
    final autoLabelObvious = prefs?.autoLabelObvious ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Label Spending'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Done For Now',
              style: TextStyle(color: colors.pinkAccent),
            ),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final allGroups = snapshot.unlabelledGroups;
          final visibleGroups = allGroups.where((g) {
            if (_skippedPayees.contains(g.payee)) return false;
            if (autoLabelObvious && g.isHighConfidence) return false;
            return true;
          }).toList(growable: false);

          final totalGroups = allGroups.length;
          final doneCount = totalGroups - visibleGroups.length;
          final currentIndex =
              visibleGroups.isEmpty ? totalGroups : (doneCount + 1);
          final progress = totalGroups > 0
              ? (currentIndex / totalGroups).clamp(0.0, 1.0)
              : 1.0;

          if (visibleGroups.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Icon(
                    Icons.check_circle_outline,
                    size: 56,
                    color: colors.mintAccent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'All Payee Groups Reviewed',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    autoLabelObvious
                        ? 'No Ambiguous Payee Groups Remain. Toggle Auto-Label Off To Review High-Confidence Matches Manually.'
                        : 'Every Spend Payee Has A Clean Category Label.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.textMuted),
                  ),
                  const Spacer(),
                  if (_lastUndo != null) _buildUndoBar(colors),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.pinkAccent,
                      foregroundColor: colors.onPinkAccent,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back To Workbench'),
                  ),
                ],
              ),
            );
          }

          final group = visibleGroups.first;
          final alternates = _alternateChips(group.suggestedCategory);
          final masked = prefs?.amountsHidden ?? false;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Group $currentIndex Of $totalGroups',
                          style: TextStyle(color: colors.textMuted, fontSize: 13),
                        ),
                        Text(
                          'Biggest First',
                          style: TextStyle(color: colors.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: colors.tonalPill,
                        valueColor: AlwaysStoppedAnimation(colors.pinkAccent),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: colors.tonalPill,
                                  child: Text(
                                    group.payee.isNotEmpty
                                        ? group.payee[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      color: colors.pinkAccent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        group.payee,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${group.paymentCount} Payments · About ${masked ? '••••' : MoneyFormat.formatPaise(group.averagePaise)} Each',
                                        style: TextStyle(
                                          color: colors.textMuted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                AmountText(
                                  group.totalPaise,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Latest',
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...group.latestEntries.map((entry) {
                              final local = WorkbenchTime.toLocal(
                                entry.effectiveAt,
                                loc,
                              );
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
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${local.day} ${months[local.month - 1]}',
                                      style: TextStyle(color: colors.textMuted),
                                    ),
                                    AmountText(entry.amountPaise),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 14),
                            Text(
                              'Is This ${group.suggestedCategory}?',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              group.guessReason,
                              style: TextStyle(color: colors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.pinkAccent,
                        foregroundColor: colors.onPinkAccent,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      onPressed: _isBusy
                          ? null
                          : () => _applyLabel(group, group.suggestedCategory),
                      child: Text(
                        'Yes, ${group.suggestedCategory} · Label All ${group.paymentCount}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ...alternates.map(
                          (cat) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: colors.tonalPill,
                                  side: BorderSide.none,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: _isBusy
                                    ? null
                                    : () => _applyLabel(group, cat),
                                child: Text(
                                  cat,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: colors.tonalPill,
                              side: BorderSide.none,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: _isBusy
                                ? null
                                : () => _pickOtherCategory(group),
                            child: const Text('Other…'),
                          ),
                        ),
                        TextButton(
                          onPressed: _isBusy
                              ? null
                              : () {
                                  setState(
                                    () => _skippedPayees.add(group.payee),
                                  );
                                },
                          child: const Text('Skip'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: SwitchListTile(
                        value: autoLabelObvious,
                        activeThumbColor: colors.mintAccent,
                        title: const Text('Auto-Label The Obvious Ones'),
                        subtitle: Text(
                          'Only Ask Me About Groups It Is Unsure Of.',
                          style: TextStyle(color: colors.textMuted),
                        ),
                        onChanged: (val) async {
                          await ref
                              .read(preferencesProvider.notifier)
                              .setAutoLabelObvious(val);
                          if (val && mounted) {
                            await _autoApplyObviousGroups(allGroups);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              if (_lastUndo != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _buildUndoBar(colors),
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

  Widget _buildUndoBar(WorkbenchColors colors) {
    final token = _lastUndo!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.tonalPill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.hairline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${token.payee} → ${token.newCategory}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: _isBusy ? null : _undoLastLabel,
            child: Text(
              'Undo',
              style: TextStyle(
                color: colors.pinkAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _alternateChips(String suggested) {
    const candidates = ['Groceries', 'Shopping', 'Food', 'Transport'];
    return candidates.where((c) => c != suggested).take(2).toList();
  }

  Future<void> _applyLabel(
    UnlabelledPayeeGroup group,
    String category,
  ) async {
    setState(() => _isBusy = true);
    try {
      final token = await ref.read(workbenchStoreProvider).batchLabelPayee(
            payee: group.payee,
            category: category,
            flow: FlowType.spend,
          );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      ref.invalidate(top10SpendsProvider);
      ref.invalidate(activityTransactionsProvider);
      if (!mounted) return;
      setState(() {
        _lastUndo = token;
        _isBusy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      WorkbenchFeedback.show(
        context,
        'Failed To Label Payee Group',
        isError: true,
      );
    }
  }

  Future<void> _autoApplyObviousGroups(
    List<UnlabelledPayeeGroup> groups,
  ) async {
    final obvious = groups.where((g) => g.isHighConfidence).toList();
    if (obvious.isEmpty) {
      WorkbenchFeedback.show(context, 'Auto-Label Enabled');
      return;
    }
    setState(() => _isBusy = true);
    try {
      final store = ref.read(workbenchStoreProvider);
      BatchLabelUndoToken? last;
      for (final g in obvious) {
        last = await store.batchLabelPayee(
          payee: g.payee,
          category: g.suggestedCategory,
          flow: FlowType.spend,
        );
      }
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      ref.invalidate(top10SpendsProvider);
      ref.invalidate(activityTransactionsProvider);
      if (!mounted) return;
      setState(() {
        _lastUndo = last;
        _isBusy = false;
      });
      WorkbenchFeedback.show(
        context,
        'Auto-Labelled ${obvious.length} Obvious Payee Groups',
      );
    } catch (_) {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _undoLastLabel() async {
    final token = _lastUndo;
    if (token == null) return;
    setState(() => _isBusy = true);
    try {
      await ref.read(workbenchStoreProvider).restoreBatchLabelUndo(token);
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      ref.invalidate(top10SpendsProvider);
      ref.invalidate(activityTransactionsProvider);
      if (!mounted) return;
      setState(() {
        _lastUndo = null;
        _isBusy = false;
      });
      WorkbenchFeedback.show(context, 'Reverted ${token.payee} Label');
    } catch (_) {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _pickOtherCategory(UnlabelledPayeeGroup group) async {
    final prefs = ref.read(preferencesProvider).asData?.value;
    final allCats = {
      ...CategoryBatchPlanner.defaultCategories,
      ...(prefs?.customCategories ?? const <String>[]),
    }.toList();

    final picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Choose Category',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: () async {
                    final custom = await _createCustomCategoryDialog(ctx);
                    if (custom != null && ctx.mounted) {
                      Navigator.pop(ctx, custom);
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('New'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allCats
                  .map(
                    (c) => ActionChip(
                      label: Text(c),
                      onPressed: () => Navigator.pop(ctx, c),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      await _applyLabel(group, picked);
    }
  }

  Future<String?> _createCustomCategoryDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Category Name',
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
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    final name = ctrl.text.trim();
    if (name.isEmpty) return null;
    await ref.read(preferencesProvider.notifier).addCustomCategory(name);
    return name;
  }
}
