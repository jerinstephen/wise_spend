import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/workbench_theme.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class VendorDirectoryScreen extends ConsumerStatefulWidget {
  const VendorDirectoryScreen({super.key});

  @override
  ConsumerState<VendorDirectoryScreen> createState() =>
      _VendorDirectoryScreenState();
}

class _VendorDirectoryScreenState extends ConsumerState<VendorDirectoryScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _monthlyOnly = false;
  int _reloadTick = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendors & Recurring'),
        actions: [
          IconButton(
            tooltip: 'Add Known Vendor',
            icon: const Icon(Icons.add),
            onPressed: () => _addOrEditVendorDialog(context),
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: ref.read(workbenchStoreProvider).ensureVendorSeeded(),
        builder: (context, seedSnap) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search Vendors, Subscriptions, Or EMIs',
                    filled: true,
                    fillColor: colors.tonalPill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All Vendors'),
                      selected: !_monthlyOnly,
                      onSelected: (_) => setState(() => _monthlyOnly = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Monthly Commitments'),
                      selected: _monthlyOnly,
                      onSelected: (_) => setState(() => _monthlyOnly = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<VendorEntry>>(
                  key: ValueKey('$_query|$_monthlyOnly|$_reloadTick'),
                  future: db.searchVendors(
                    query: _query,
                    monthlyOnly: _monthlyOnly,
                    limit: 60,
                  ),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final list = snap.data!;
                    if (list.isEmpty) {
                      return const Center(
                        child: Text('No Matching Vendors Found.'),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: list.length,
                      itemBuilder: (context, idx) {
                        final v = list[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: colors.tonalPill,
                              child: Icon(
                                v.isMonthlyCommitment
                                    ? Icons.event_repeat_rounded
                                    : Icons.storefront_outlined,
                                size: 20,
                                color: v.isMonthlyCommitment
                                    ? colors.mintAccent
                                    : colors.textMuted,
                              ),
                            ),
                            title: Text(v.name),
                            subtitle: Text(
                              '${v.category} · ${v.isMonthlyCommitment ? 'Monthly Commitment' : 'Vendor Rule'}',
                            ),
                            trailing: Switch(
                              value: v.isMonthlyCommitment,
                              activeThumbColor: colors.mintAccent,
                              onChanged: (val) => _toggleVendorMonthly(v, val),
                            ),
                            onTap: () => _addOrEditVendorDialog(context, existing: v),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleVendorMonthly(VendorEntry v, bool enabled) async {
    int? amountPaise;
    int? dueDay = v.defaultDueDay ?? 5;
    if (enabled) {
      final res = await _promptMonthlyDetails(v.name, initialDay: dueDay);
      if (res == null) return;
      amountPaise = res.amountPaise;
      dueDay = res.dueDay;
    }

    await ref.read(workbenchStoreProvider).saveVendorEntry(
          rawPayeeOrKey: v.aliasKey,
          displayName: v.name,
          category: v.category,
          flow: v.flow,
          isMonthlyCommitment: enabled,
          defaultDueDay: dueDay,
          typicalAmountPaise: amountPaise,
        );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (mounted) {
      setState(() => _reloadTick++);
      WorkbenchFeedback.show(
        context,
        enabled
            ? '${v.name} Marked As Every Month Commitment'
            : '${v.name} Monthly Flag Removed',
      );
    }
  }

  Future<({int amountPaise, int dueDay})?> _promptMonthlyDetails(
    String name, {
    int initialDay = 5,
  }) async {
    final amtCtrl = TextEditingController();
    final dayCtrl = TextEditingController(text: initialDay.toString());
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('$name Monthly EMI / Bill'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amtCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Monthly Amount (₹)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dayCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Usual Due Day (1–31)',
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
              child: const Text('Save Monthly'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return null;
      final paise = MoneyFormat.parseRupeesToPaise(amtCtrl.text);
      final day = (int.tryParse(dayCtrl.text.trim()) ?? initialDay).clamp(1, 31);
      if (paise == null || paise <= 0) {
        WorkbenchFeedback.show(
          context,
          'Enter A Positive Monthly Amount',
          isError: true,
        );
        return null;
      }
      return (amountPaise: paise, dueDay: day);
    } finally {
      amtCtrl.dispose();
      dayCtrl.dispose();
    }
  }

  Future<void> _addOrEditVendorDialog(
    BuildContext context, {
    VendorEntry? existing,
  }) async {
    final keyCtrl = TextEditingController(text: existing?.aliasKey ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var category = existing?.category ?? 'Loan & EMI';
    var monthly = existing?.isMonthlyCommitment ?? false;
    final amtCtrl = TextEditingController();
    final dayCtrl =
        TextEditingController(text: (existing?.defaultDueDay ?? 5).toString());

    const categories = [
      'Loan & EMI',
      'Utilities',
      'Subscriptions',
      'Food & Dining',
      'Groceries',
      'Health',
      'Shopping',
      'Transport',
      'Insurance',
      'Card Repayments',
      'General Spend',
    ];
    if (!categories.contains(category)) {
      category = categories.first;
    }

    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: Text(existing == null ? 'Add Known Vendor' : 'Edit Vendor'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Vendor Display Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (existing == null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: keyCtrl,
                        decoration: const InputDecoration(
                          labelText: 'SMS Match Text / VPA (Optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => category = v ?? categories.first),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: monthly,
                    onChanged: (v) => setState(() => monthly = v ?? false),
                    title: const Text('Every Month Commitment'),
                  ),
                  if (monthly) ...[
                    TextField(
                      controller: amtCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Monthly Amount (₹)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: dayCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Due Day Of Month (1–31)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save Vendor'),
              ),
            ],
          ),
        ),
      );

      if (ok != true || !context.mounted) return;
      final name = nameCtrl.text.trim();
      final matchRaw = keyCtrl.text.trim().isNotEmpty ? keyCtrl.text : name;
      if (name.isEmpty) {
        WorkbenchFeedback.show(
          context,
          'Enter A Vendor Name',
          isError: true,
        );
        return;
      }
      final paise = amtCtrl.text.trim().isNotEmpty
          ? MoneyFormat.parseRupeesToPaise(amtCtrl.text)
          : null;
      final day = (int.tryParse(dayCtrl.text.trim()) ?? 5).clamp(1, 31);

      await ref.read(workbenchStoreProvider).saveVendorEntry(
            rawPayeeOrKey: existing?.aliasKey ?? matchRaw,
            displayName: name,
            category: category,
            flow: category == 'Card Repayments'
                ? FlowType.repayment
                : FlowType.spend,
            isMonthlyCommitment: monthly,
            defaultDueDay: day,
            typicalAmountPaise: paise,
          );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (mounted) {
        setState(() => _reloadTick++);
      }
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Vendor "$name" Saved');
      }
    } finally {
      keyCtrl.dispose();
      nameCtrl.dispose();
      amtCtrl.dispose();
      dayCtrl.dispose();
    }
  }
}
