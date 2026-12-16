import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../data/database/workbench_database.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

const List<String> _workbenchCategories = [
  'Food & Dining',
  'Groceries',
  'Transport',
  'Bills & Utilities',
  'Shopping',
  'Health',
  'Entertainment',
  'Transfers',
  'Card Repayments',
  'Income',
  'General Spend',
];

class PaymentDetailSheet extends ConsumerStatefulWidget {
  const PaymentDetailSheet({super.key, required this.transaction});

  final FinancialTransaction transaction;

  @override
  ConsumerState<PaymentDetailSheet> createState() => _PaymentDetailSheetState();
}

class _PaymentDetailSheetState extends ConsumerState<PaymentDetailSheet> {
  late FlowType _flow;
  late String _category;
  late final TextEditingController _noteController;
  late final TextEditingController _tagsController;
  late final TextEditingController _splitController;
  bool _applyPayeeRule = false;
  int? _matchingPayeeCount;
  bool _isSaving = false;
  SourceArchiveRow? _archive;

  @override
  void initState() {
    super.initState();
    _flow = widget.transaction.flow;
    _category = widget.transaction.category;
    _noteController = TextEditingController(text: widget.transaction.note);
    _tagsController = TextEditingController(
      text: widget.transaction.tags.join(', '),
    );
    _splitController = TextEditingController(
      text: widget.transaction.personalSharePaise != null
          ? (widget.transaction.personalSharePaise! / 100).toStringAsFixed(2)
          : '',
    );
    _loadSupportingDetails();
  }

  Future<void> _loadSupportingDetails() async {
    final store = ref.read(workbenchStoreProvider);
    final db = ref.read(databaseProvider);
    final archiveFuture = store.findSourceArchive(
      widget.transaction.sourceRecordId,
    );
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
    _noteController.dispose();
    _tagsController.dispose();
    _splitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return; // Avoid duplicate submissions.
    setState(() => _isSaving = true);

    // Capture form values synchronously before background writes.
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
    final updated = previous.copyWith(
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

      // Invalidate affected providers and refresh ledger + widget.
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      ref.invalidate(top10SpendsProvider);
      ref.invalidate(activityTransactionsProvider);

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            _applyPayeeRule
                ? 'Saved Changes & Applied Rule To $ruleAffected Matching Payments'
                : 'Payment Changes Saved',
          ),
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
    final loc = WorkbenchTime.istLocation();
    final local = WorkbenchTime.toLocal(widget.transaction.effectiveAt, loc);
    final categories = _workbenchCategories.contains(_category)
        ? _workbenchCategories
        : [_category, ..._workbenchCategories];

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.transaction.payee,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                AmountText(
                  widget.transaction.effectivePersonalAmountPaise,
                  useTrueMinusForPositive:
                      widget.transaction.flow == FlowType.spend,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.transaction.paymentMethod.label} · ${local.day}/${local.month}/${local.year} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (widget.transaction.personalSharePaise != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text('Full Payment: '),
                  AmountText(widget.transaction.amountPaise),
                ],
              ),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<FlowType>(
              initialValue: _flow,
              decoration: const InputDecoration(
                labelText: 'Classification Flow',
                border: OutlineInputBorder(),
              ),
              items: FlowType.values
                  .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _flow = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _splitController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Personal Share Split (₹, Blank For Full Amount)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags (Comma Separated)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _applyPayeeRule,
              onChanged: (val) => setState(() => _applyPayeeRule = val),
              title: Text('Remember Rule For "${widget.transaction.payee}"'),
              subtitle: Text(
                _matchingPayeeCount == null
                    ? 'Applies Category And Flow To Future And Unedited Payments For This Payee. Explicit Edits On Other Payments Are Preserved.'
                    : 'Applies To $_matchingPayeeCount Unedited Matching Payments And Future Entries. Explicit Edits On Other Payments Are Preserved.',
              ),
            ),
            if (_archive != null) ...[
              const SizedBox(height: 8),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Original Source Message'),
                subtitle: Text(
                  '${_archive!.sourceType.toUpperCase()} · ${_archive!.sender}',
                ),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                    ),
                    child: Text(_archive!.body),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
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
}
