import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../data/database/workbench_database.dart';
import '../../domain/engines/category_batch_planner.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class PaymentDetailSheet extends ConsumerStatefulWidget {
  const PaymentDetailSheet({super.key, required this.transaction});

  final FinancialTransaction transaction;

  @override
  ConsumerState<PaymentDetailSheet> createState() => _PaymentDetailSheetState();
}

class _PaymentDetailSheetState extends ConsumerState<PaymentDetailSheet> {
  late FlowType _flow;
  late String _category;
  late final TextEditingController _vendorController;
  late final TextEditingController _noteController;
  late final TextEditingController _tagsController;
  late final TextEditingController _splitController;
  bool _applyPayeeRule = false;
  bool _saveAsKnownVendor = false;
  bool _markMonthlyCommitment = false;
  bool _showSplitField = false;
  int? _matchingPayeeCount;
  bool _isSaving = false;
  SourceArchiveRow? _archive;

  @override
  void initState() {
    super.initState();
    _flow = widget.transaction.flow;
    _category = widget.transaction.category;
    _vendorController = TextEditingController(text: widget.transaction.payee);
    _noteController = TextEditingController(text: widget.transaction.note);
    _tagsController =
        TextEditingController(text: widget.transaction.tags.join(', '));
    _splitController = TextEditingController(
      text: widget.transaction.personalSharePaise != null
          ? (widget.transaction.personalSharePaise! / 100).toStringAsFixed(2)
          : '',
    );
    _showSplitField = widget.transaction.personalSharePaise != null;
    _loadSupportingDetails();
  }

  Future<void> _loadSupportingDetails() async {
    final store = ref.read(workbenchStoreProvider);
    final db = ref.read(databaseProvider);
    final archiveFuture =
        store.findSourceArchive(widget.transaction.sourceRecordId);
    final countFuture = db.countMatchingPayee(widget.transaction.payee);
    final archive = await archiveFuture;
    final count = await countFuture;
    if (!mounted) return;
    setState(() {
      _archive = archive;
      _matchingPayeeCount = count;
    });
  }

  @override
  void dispose() {
    _vendorController.dispose();
    _noteController.dispose();
    _tagsController.dispose();
    _splitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final note = _noteController.text.trim();
    final tags = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    final splitText = _splitController.text.trim();
    int? personalSharePaise;
    if (splitText.isNotEmpty) {
      personalSharePaise = MoneyFormat.parseRupeesToPaise(splitText);
      if (personalSharePaise == null ||
          personalSharePaise < 0 ||
          personalSharePaise > widget.transaction.amountPaise) {
        setState(() => _isSaving = false);
        WorkbenchFeedback.show(
          context,
          'Personal Share Must Be Between ₹0 And Full Payment Amount',
          isError: true,
        );
        return;
      }
    }

    final previous = widget.transaction;
    final vendorName = _vendorController.text.trim().isNotEmpty
        ? _vendorController.text.trim()
        : previous.payee;
    final updated = previous.copyWith(
      payee: vendorName,
      flow: _flow,
      category: _category,
      note: note,
      tags: tags,
      personalSharePaise: personalSharePaise,
      clearPersonalShare: splitText.isEmpty,
      hasExplicitUserChoice: true,
    );

    try {
      final store = ref.read(workbenchStoreProvider);
      await store.saveTransactionEdit(updated: updated, previous: previous);

      var ruleAffected = 0;
      if (_applyPayeeRule) {
        ruleAffected = await store.applyPayeeRule(
          payeePattern: previous.payee,
          category: _category,
          flow: _flow,
        );
      }

      if (_saveAsKnownVendor || _markMonthlyCommitment) {
        final localDate = WorkbenchTime.toLocal(
          previous.effectiveAt,
          WorkbenchTime.istLocation(),
        );
        await store.saveVendorEntry(
          rawPayeeOrKey: previous.payee,
          displayName: vendorName,
          category: _category,
          flow: _flow,
          isMonthlyCommitment: _markMonthlyCommitment,
          defaultDueDay: localDate.day,
          typicalAmountPaise: previous.amountPaise,
        );
      }

      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      ref.invalidate(top10SpendsProvider);
      ref.invalidate(activityTransactionsProvider);

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.hideCurrentSnackBar();
      final statusText = _markMonthlyCommitment
          ? 'Saved Vendor & Every Month Commitment'
          : (_saveAsKnownVendor
              ? 'Saved Vendor Mapping'
              : (_applyPayeeRule
                  ? 'Saved Changes & Applied Rule To $ruleAffected Matching Payments'
                  : 'Payment Changes Saved'));
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(statusText),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await store.saveTransactionEdit(updated: previous);
              await ref.read(ledgerSnapshotProvider.notifier).refresh();
              ref.invalidate(top10SpendsProvider);
              ref.invalidate(activityTransactionsProvider);
            },
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      WorkbenchFeedback.show(
        context,
        'Failed To Save Payment Changes',
        isError: true,
        actionLabel: 'Retry',
        onAction: _save,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final loc = WorkbenchTime.istLocation();
    final local = WorkbenchTime.toLocal(widget.transaction.effectiveAt, loc);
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

    final allCategories = {
      ...CategoryBatchPlanner.defaultCategories,
      ...(prefs?.customCategories ?? const <String>[]),
      _category,
    }.toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    'Payment',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Hero Payment Card (Page 5)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.transaction.isDebit ? 'Sent To' : 'Received From',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.transaction.payee,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    AmountText(
                      widget.transaction.effectivePersonalAmountPaise,
                      useTrueMinusForPositive: false,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.transaction.paymentMethod.label} · ${local.day} ${months[local.month - 1]}, ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(color: colors.textMuted, fontSize: 13),
                    ),
                    if (widget.transaction.personalSharePaise != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Full Payment: ',
                            style: TextStyle(
                              color: colors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          AmountText(widget.transaction.amountPaise),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'What Was This?',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _flowSegment(colors, 'Spending', FlowType.spend),
                const SizedBox(width: 8),
                _flowSegment(colors, 'Transfer', FlowType.transfer),
                const SizedBox(width: 8),
                _flowSegment(colors, 'Not Me', FlowType.notMe),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Category',
                  style: TextStyle(
                    color: colors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Now: $_category',
                  style: TextStyle(
                    color: colors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...allCategories.map(
                  (c) => ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    selectedColor: colors.pinkAccent,
                    labelStyle: TextStyle(
                      color:
                          _category == c ? colors.onPinkAccent : colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _category = c),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: const Text('New'),
                  onPressed: _createCustomCategory,
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _vendorController,
              decoration: InputDecoration(
                labelText: 'Vendor Name',
                hintText: 'Normalized Vendor Or Merchant Name',
                filled: true,
                fillColor: colors.tonalPill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Note',
                hintText: 'Add A Note Or Trip Tag',
                filled: true,
                fillColor: colors.tonalPill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _tagsController,
              decoration: InputDecoration(
                labelText: 'Tags (Comma Separated)',
                filled: true,
                fillColor: colors.tonalPill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                value: _applyPayeeRule,
                activeThumbColor: colors.mintAccent,
                onChanged: (val) => setState(() => _applyPayeeRule = val),
                title: Text('Remember For ${widget.transaction.payee}'),
                subtitle: Text(
                  _matchingPayeeCount == null
                      ? 'Applies To Unedited Matching Payments. Explicit Edits On Other Payments Are Preserved.'
                      : 'Applies To $_matchingPayeeCount Other Unedited Payments. Explicit Edits Are Preserved.',
                  style: TextStyle(color: colors.textMuted, fontSize: 12.5),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _saveAsKnownVendor,
                    activeThumbColor: colors.mintAccent,
                    onChanged: (val) => setState(() => _saveAsKnownVendor = val),
                    title: const Text('Mark As Known Vendor'),
                    subtitle: Text(
                      'Saves Normalized Name & Category To Offline Vendor Database',
                      style: TextStyle(color: colors.textMuted, fontSize: 12.5),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _markMonthlyCommitment,
                    activeThumbColor: colors.pinkAccent,
                    onChanged: (val) => setState(() {
                      _markMonthlyCommitment = val;
                      if (val) _saveAsKnownVendor = true;
                    }),
                    title: const Text('Mark As Every Month Commitment'),
                    subtitle: Text(
                      'Adds Recurring Monthly EMI / Bill & Sends Due Reminders',
                      style: TextStyle(color: colors.textMuted, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () =>
                          setState(() => _showSplitField = !_showSplitField),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.dashboard_customize_outlined,
                              color: colors.pinkAccent,
                              size: 20,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Split By Share',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).pop();
                        context.push('/trips');
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.group_outlined,
                              color: colors.pinkAccent,
                              size: 20,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Split With People',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_showSplitField) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _splitController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Personal Share Split (₹, Blank For Full Amount)',
                  filled: true,
                  fillColor: colors.tonalPill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
            if (_archive != null) ...[
              const SizedBox(height: 10),
              Card(
                child: ExpansionTile(
                  title: Text(
                    'Original SMS · ${_archive!.sender}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Text(
                        _archive!.body,
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed:
                      _isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.pinkAccent,
                    foregroundColor: colors.onPinkAccent,
                  ),
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Changes'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _flowSegment(
    WorkbenchColors colors,
    String label,
    FlowType target,
  ) {
    final selected = _flow == target;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? colors.tonalPill : colors.card,
          side: BorderSide(
            color: selected ? colors.amberAccent : colors.hairline,
            width: selected ? 1.4 : 0.8,
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => setState(() => _flow = target),
        child: Text(
          label,
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Future<void> _createCustomCategory() async {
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
    if (ok != true || !mounted) return;
    final name = ctrl.text.trim();
    if (name.isEmpty) return;
    await ref.read(preferencesProvider.notifier).addCustomCategory(name);
    if (mounted) {
      setState(() => _category = name);
      WorkbenchFeedback.show(context, 'Category "$name" Added');
    }
  }
}
