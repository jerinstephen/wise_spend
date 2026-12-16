import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  bool _autoTriggered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerAutoSmsSync();
    });
  }

  Future<void> _triggerAutoSmsSync() async {
    if (_autoTriggered || !mounted) return;
    _autoTriggered = true;
    final state = await ref
        .read(smsSyncControllerProvider.notifier)
        .ensurePermissionAndSync();
    if (!mounted) return;
    if (state.permissionStatus == SmsPermissionStatus.denied &&
        state.statusMessage != null) {
      WorkbenchFeedback.show(context, state.statusMessage!, isError: true);
    } else if (state.permissionStatus == SmsPermissionStatus.granted &&
        state.lastImportedCount > 0 &&
        state.statusMessage != null) {
      WorkbenchFeedback.show(context, state.statusMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefsAsync = ref.watch(preferencesProvider);
    final smsState = ref.watch(smsSyncControllerProvider);
    final caps = ref.watch(flavorCapabilitiesProvider).asData?.value;
    final prefs = prefsAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          if (caps?.supportsPhoneSms ?? false)
            IconButton(
              tooltip: 'Sync Mobile SMS',
              icon: smsState.isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              onPressed: smsState.isSyncing
                  ? null
                  : () async {
                      final res = await ref
                          .read(smsSyncControllerProvider.notifier)
                          .ensurePermissionAndSync(forceRequestIfDenied: true);
                      if (context.mounted && res.statusMessage != null) {
                        WorkbenchFeedback.show(
                          context,
                          res.statusMessage!,
                          isError: res.permissionStatus ==
                              SmsPermissionStatus.denied,
                        );
                      }
                    },
            ),
          IconButton(
            tooltip:
                prefs?.amountsHidden == true ? 'Show Amounts' : 'Hide Amounts',
            icon: Icon(
              prefs?.amountsHidden == true
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
            onPressed: () async {
              final next = !(prefs?.amountsHidden ?? false);
              await ref
                  .read(preferencesProvider.notifier)
                  .toggleAmountsHidden(next);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  next ? 'Amounts Hidden Across Screens' : 'Amounts Visible',
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Add Manual Entry',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddManualDialog(context, ref),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final isEmpty = snapshot.resolvedTransactions.isEmpty &&
              snapshot.bankBalanceResult.perAccount.isEmpty;

          final freshnessText = prefs?.lastSyncAt != null
              ? 'Mobile SMS Synced ${_formatDateTime(prefs!.lastSyncAt!)}'
              : (smsState.isSyncing
                  ? 'Reading Mobile SMS Messages...'
                  : 'Local Ledger Ready');

          final weekly = snapshot.weeklyAllowance;
          final comm = snapshot.commitmentEvaluation;

          return RefreshIndicator(
            onRefresh: () async {
              if (caps?.supportsPhoneSms ?? false) {
                final res = await ref
                    .read(smsSyncControllerProvider.notifier)
                    .ensurePermissionAndSync(forceRequestIfDenied: true);
                if (context.mounted && res.statusMessage != null) {
                  WorkbenchFeedback.show(
                    context,
                    res.statusMessage!,
                    isError:
                        res.permissionStatus == SmsPermissionStatus.denied,
                  );
                }
              } else {
                await ref.read(ledgerSnapshotProvider.notifier).refresh();
                if (context.mounted) {
                  WorkbenchFeedback.show(context, 'Ledger Refreshed');
                }
              }
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  freshnessText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                if (smsState.permissionStatus == SmsPermissionStatus.denied)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SMS Permission Needed',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Allow SMS Access To Read Bank, Card, And UPI Messages Automatically. Manual Entries And File Imports Stay Available.',
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton(
                                onPressed: () async {
                                  final res = await ref
                                      .read(smsSyncControllerProvider.notifier)
                                      .ensurePermissionAndSync(
                                        forceRequestIfDenied: true,
                                      );
                                  if (context.mounted &&
                                      res.statusMessage != null) {
                                    WorkbenchFeedback.show(
                                      context,
                                      res.statusMessage!,
                                      isError: res.permissionStatus ==
                                          SmsPermissionStatus.denied,
                                    );
                                  }
                                },
                                child: const Text('Grant SMS Permission'),
                              ),
                              OutlinedButton(
                                onPressed: () =>
                                    _showAddManualDialog(context, ref),
                                child: const Text('Add Manual Entry'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else if (isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            smsState.isSyncing
                                ? 'Reading Mobile SMS Messages'
                                : 'No Financial Messages Found Yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            (caps?.supportsPhoneSms ?? false)
                                ? 'SMS Workbench Reads Your Mobile SMS Automatically. You Can Also Add A Manual Entry Or Import XML/CSV In Settings.'
                                : 'Add A Manual Entry Or Import Supported XML Or CSV Files In Settings.',
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (caps?.supportsPhoneSms ?? false)
                                FilledButton(
                                  onPressed: smsState.isSyncing
                                      ? null
                                      : () async {
                                          final res = await ref
                                              .read(smsSyncControllerProvider
                                                  .notifier)
                                              .ensurePermissionAndSync(
                                                forceRequestIfDenied: true,
                                              );
                                          if (context.mounted &&
                                              res.statusMessage != null) {
                                            WorkbenchFeedback.show(
                                              context,
                                              res.statusMessage!,
                                              isError: res.permissionStatus ==
                                                  SmsPermissionStatus.denied,
                                            );
                                          }
                                        },
                                  child: const Text('Sync Mobile SMS'),
                                ),
                              OutlinedButton(
                                onPressed: () =>
                                    _showAddManualDialog(context, ref),
                                child: const Text('Add Manual Entry'),
                              ),
                              OutlinedButton(
                                onPressed: () => context.push('/settings'),
                                child: const Text('Import CSV Or XML'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                if (isEmpty ||
                    smsState.permissionStatus == SmsPermissionStatus.denied)
                  const SizedBox(height: 12),
                SummaryMetricCard(
                  title: 'Today Card & UPI Spend',
                  subtitle:
                      'Month Personal Spend: ${prefs?.amountsHidden == true ? '••••' : MoneyFormat.formatPaise(snapshot.monthlySpendPaise, useTrueMinusForPositive: true)}',
                  onTap: () => context.go('/activity'),
                  child: AmountText(
                    snapshot.todayBreakdown.combinedPaise,
                    useTrueMinusForPositive: true,
                    debtHighlight: snapshot.todayBreakdown.combinedPaise > 0,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SummaryMetricCard(
                        title: 'Bank Balance',
                        subtitle: snapshot.bankBalanceResult.usedManualFallback
                            ? 'Manual Fallback'
                            : 'Latest Observed + Later Movements',
                        onTap: () => context.push('/accounts'),
                        child: AmountText(
                          snapshot.bankBalanceResult.combinedBalancePaise,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryMetricCard(
                        title: 'After Commitments',
                        subtitle: comm.isShortfall
                            ? 'Shortfall Detected'
                            : '${comm.unmatchedCommitments.length} Obligations Remaining',
                        onTap: () => context.push('/deductions'),
                        child: AmountText(
                          comm.afterCommitmentsPaise,
                          debtHighlight: comm.isShortfall,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SummaryMetricCard(
                  title: 'Weekly Allowance (Resets Monday)',
                  subtitle:
                      'Limit ${prefs?.amountsHidden == true ? '••••' : MoneyFormat.formatPaise(weekly.weeklyLimitPaise)} · Spent ${prefs?.amountsHidden == true ? '••••' : MoneyFormat.formatPaise(weekly.spentThisWeekPaise)}',
                  onTap: () => context.go('/plan'),
                  child: AmountText(
                    weekly.remainingPaise,
                    debtHighlight: weekly.remainingPaise < 0,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 16),
                if (snapshot.transferSuggestions.isNotEmpty ||
                    comm.overdueCommitments.isNotEmpty ||
                    comm.uncertainCommitments.isNotEmpty) ...[
                  Text(
                    'Items Needing Attention',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (snapshot.transferSuggestions.isNotEmpty)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.swap_horiz),
                        title: Text(
                          '${snapshot.transferSuggestions.length} Possible Own-Account Transfer',
                        ),
                        subtitle: const Text(
                          'Review Matching Debit And Credit Entries In Activity.',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/activity'),
                      ),
                    ),
                  if (comm.overdueCommitments.isNotEmpty ||
                      comm.uncertainCommitments.isNotEmpty)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.warning_amber_rounded),
                        title: Text(
                          '${comm.overdueCommitments.length} Overdue · ${comm.uncertainCommitments.length} Uncertain Matches',
                        ),
                        subtitle:
                            const Text('Inspect Commitments In Deductions.'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/deductions'),
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
                Text(
                  'Workspaces & Tools',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar:
                          const Icon(Icons.account_balance_outlined, size: 18),
                      label: const Text('Accounts & Cards'),
                      onPressed: () => context.push('/accounts'),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.checklist_outlined, size: 18),
                      label: const Text('Deductions'),
                      onPressed: () => context.push('/deductions'),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.group_outlined, size: 18),
                      label: const Text('Trips & Splits'),
                      onPressed: () => context.push('/trips'),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.psychology_outlined, size: 18),
                      label: const Text('Mindful Spending'),
                      onPressed: () => context.push('/mindful'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Unable To Load Today Summary'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () =>
                      ref.read(ledgerSnapshotProvider.notifier).refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddManualDialog(BuildContext context, WidgetRef ref) async {
    final payeeCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var flow = FlowType.spend;
    var method = PaymentMethod.upi;
    const category = 'General Spend';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Manual Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: payeeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Payee Or Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount (₹)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<FlowType>(
                  initialValue: flow,
                  decoration: const InputDecoration(
                    labelText: 'Flow',
                    border: OutlineInputBorder(),
                  ),
                  items: FlowType.values
                      .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                      .toList(),
                  onChanged: (v) => setState(() => flow = v ?? FlowType.spend),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<PaymentMethod>(
                  initialValue: method,
                  decoration: const InputDecoration(
                    labelText: 'Payment Method',
                    border: OutlineInputBorder(),
                  ),
                  items: PaymentMethod.values
                      .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => method = v ?? PaymentMethod.upi),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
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
              child: const Text('Save Entry'),
            ),
          ],
        ),
      ),
    );

    if (saved != true || !context.mounted) return;
    final paise = MoneyFormat.parseRupeesToPaise(amountCtrl.text);
    final payee = payeeCtrl.text.trim();
    if (paise == null || paise <= 0 || payee.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter A Valid Payee And Positive Amount',
        isError: true,
      );
      return;
    }

    final store = ref.read(workbenchStoreProvider);
    final accounts = await store.getAccounts();
    final targetAccount =
        accounts.isNotEmpty ? accounts.first.id : 'acct_default_bank';
    if (accounts.isEmpty) {
      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'acct_default_bank',
          name: 'Primary Bank',
          institution: 'Manual',
          last4: '0000',
          kind: AccountKind.bank,
        ),
      );
    }

    final now = ref.read(clockProvider).now().toUtc();
    final txn = FinancialTransaction(
      id: 'txn_manual_${now.microsecondsSinceEpoch}',
      fingerprint: 'manual_${now.microsecondsSinceEpoch}_${payee.hashCode}',
      accountId: targetAccount,
      flow: flow,
      amountPaise: paise,
      isDebit: flow != FlowType.income,
      paymentMethod: method,
      category: flow == FlowType.income ? 'Income' : category,
      payee: payee,
      note: noteCtrl.text.trim(),
      effectiveAt: now,
      hasExplicitUserChoice: true,
    );

    await store.addManualTransaction(txn);
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Manual Entry Saved');
    }
  }

  String _formatDateTime(DateTime utc) {
    final loc = WorkbenchTime.istLocation();
    final local = WorkbenchTime.toLocal(utc, loc);
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month} $hh:$mm';
  }
}
