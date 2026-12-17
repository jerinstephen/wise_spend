import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../domain/engines/bank_balances.dart';
import '../../domain/engines/card_billing_summary.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';
import 'balance_history_screen.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  final Set<String> _expandedBankIds = <String>{};
  final Set<String> _expandedCardIds = <String>{};

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            tooltip: masked ? 'Show Balances' : 'Hide Balances',
            icon: Icon(
              masked
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () async {
              await ref
                  .read(preferencesProvider.notifier)
                  .toggleAmountsHidden(!masked);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  !masked ? 'Balances Hidden' : 'Balances Visible',
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Balance History',
            icon: const Icon(Icons.show_chart_rounded),
            onPressed: () => context.push('/accounts/balance-history'),
          ),
          IconButton(
            tooltip: 'Add Account Or Card',
            icon: const Icon(Icons.add),
            onPressed: () => _addAccountDialog(context, ref),
          ),
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final banks = snapshot.bankBalanceResult.perAccount;
          final cards = snapshot.cardDetails;
          final hiddenCards = snapshot.hiddenCards;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SummaryMetricCard(
                title: 'Combined Bank Cash',
                subtitle: masked
                    ? 'Balances Hidden — Tap Eye To Show'
                    : (snapshot.bankBalanceResult.usedManualFallback
                          ? 'Includes Manual Balance Override'
                          : 'Reconciled From Latest SMS Observations'),
                trailing: TextButton(
                  onPressed: () async {
                    await ref
                        .read(preferencesProvider.notifier)
                        .toggleAmountsHidden(!masked);
                    if (context.mounted) {
                      WorkbenchFeedback.show(
                        context,
                        !masked ? 'Balances Hidden' : 'Balances Visible',
                      );
                    }
                  },
                  child: Text(masked ? 'Show Balances' : 'Hide Balances'),
                ),
                child: AmountText(
                  snapshot.bankBalanceResult.combinedBalancePaise,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Bank Accounts',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (banks.isNotEmpty)
                    TextButton(
                      onPressed: () =>
                          context.push('/accounts/balance-history'),
                      child: const Text('Balance History'),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              if (snapshot.hiddenBanks.isNotEmpty)
                OutlinedButton.icon(
                  icon: const Icon(Icons.visibility_outlined),
                  label: Text(
                    'Restore hidden accounts (${snapshot.hiddenBanks.length})',
                  ),
                  onPressed: () => _showRestoreHiddenCardsSheet(
                    context,
                    ref,
                    snapshot.hiddenBanks,
                  ),
                ),
              if (banks.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Bank Accounts Configured Yet.'),
                  ),
                )
              else
                ...banks.map(
                  (b) => _buildBankCard(
                    context: context,
                    colors: colors,
                    summary: b,
                    masked: masked,
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Credit Card Center',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/accounts/cc-activity'),
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('CC Activity'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (cards.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Visible Credit Cards.'),
                  ),
                )
              else
                ...cards.map(
                  (c) => _buildCreditCard(
                    context: context,
                    colors: colors,
                    detail: c,
                    masked: masked,
                  ),
                ),
              if (hiddenCards.isNotEmpty) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      _showRestoreHiddenCardsSheet(context, ref, hiddenCards),
                  icon: const Icon(Icons.visibility_outlined),
                  label: Text('Restore Hidden Cards (${hiddenCards.length})'),
                ),
              ],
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

  Widget _buildBankCard({
    required BuildContext context,
    required WorkbenchColors colors,
    required AccountBalanceSummary summary,
    required bool masked,
  }) {
    final account = summary.account;
    final expanded = !masked && _expandedBankIds.contains(account.id);
    final delta = summary.changeSincePreviousReportPaise;
    final report = summary.latestObservation;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${account.name} · ••${account.last4}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        summary.usedNewerManualOverride
                            ? 'Manual Balance Override Active'
                            : (summary.latestObservation != null
                                  ? '${summary.appliedMovementsCount} Later Movements Reconciled'
                                  : (summary.usedManualFallback
                                        ? 'Manual Balance Fallback'
                                        : 'No Balance Observation')),
                        style: TextStyle(color: colors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Account options',
                  onSelected: (_) => _hideCard(context, ref, account),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'hide',
                      child: Text('Hide account from bank totals'),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: AmountText(
                    summary.balancePaise,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Update Manual Balance',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _recordBalanceDialog(context, ref, account),
                ),
              ],
            ),
            if (!masked) ...[
              if (report != null)
                Text(
                  'Bank reported ${MoneyFormat.formatPaise(report.balancePaise)} · '
                  '${MaterialLocalizations.of(context).formatMediumDate(WorkbenchTime.toLocal(report.observedAt, WorkbenchTime.istLocation()))}',
                  style: TextStyle(color: colors.textMuted, fontSize: 13),
                ),
              if (delta != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Since Previous Report: ${MoneyFormat.formatPaise(delta, showPlusForPositive: true)}',
                  style: TextStyle(
                    color: delta >= 0 ? colors.mintAccent : colors.debtRed,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (summary.balanceHistory.length >= 2) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: BalanceSparklinePainter(
                      points: summary.balanceHistory
                          .map((o) => o.balancePaise.toDouble())
                          .toList(growable: false),
                      lineColor: colors.mintAccent,
                      fillColor: colors.mintAccent.withValues(alpha: 0.14),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        if (expanded) {
                          _expandedBankIds.remove(account.id);
                        } else {
                          _expandedBankIds.add(account.id);
                        }
                      });
                    },
                    icon: Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                    ),
                    label: const Text('Balance & Transaction History'),
                  ),
                  TextButton(
                    onPressed: () => context.push(
                      '/accounts/balance-history?accountId=${account.id}',
                    ),
                    child: const Text('Open Chart'),
                  ),
                ],
              ),
              if (expanded) ...[
                const Divider(height: 16),
                if (summary.balanceHistory.isEmpty &&
                    summary.matchedTransactions.isEmpty)
                  Text(
                    'No History Recorded Yet.',
                    style: TextStyle(color: colors.textMuted, fontSize: 12.5),
                  )
                else ...[
                  if (summary.balanceHistory.isNotEmpty) ...[
                    Text(
                      'Recent Balance Reports',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    ...summary.balanceHistory.reversed.take(4).map((obs) {
                      final local = WorkbenchTime.toLocal(
                        obs.observedAt,
                        WorkbenchTime.istLocation(),
                      );
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${local.day}/${local.month}/${local.year}',
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              MoneyFormat.formatPaise(obs.balancePaise),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  if (summary.matchedTransactions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Matched Transactions',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    ...summary.matchedTransactions
                        .take(4)
                        .map(
                          (t) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.payee,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ),
                                AmountText(
                                  t.amountPaise,
                                  useTrueMinusForPositive: t.isDebit,
                                  showPlusForPositive: !t.isDebit,
                                  debtHighlight: t.isDebit,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCreditCard({
    required BuildContext context,
    required WorkbenchColors colors,
    required CardBillingDetail detail,
    required bool masked,
  }) {
    final card = detail.card;
    final expanded = !masked && _expandedCardIds.contains(card.id);
    final closeDayLabel = card.statementCloseDay > 0
        ? 'Close Day ${card.statementCloseDay}'
        : 'Default Close Day 19';
    final billingPeriod =
        '${detail.cycleWindow.cycleStart.day}/${detail.cycleWindow.cycleStart.month} – ${detail.cycleWindow.nextCloseDate.day}/${detail.cycleWindow.nextCloseDate.month} · $closeDayLabel';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.credit_card_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${card.name} · ••${card.last4}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Credit Card · $billingPeriod',
                        style: TextStyle(color: colors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AmountText(
                      detail.unbilledChargesPaise,
                      debtHighlight: detail.unbilledChargesPaise > 0,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Cycle Spend',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
            if (!masked) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.tonalPill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daily Cycle Allowance',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    AmountText(
                      detail.dailyCycleAllowancePaise,
                      unavailableLabel: 'Set Card Limit',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    if (expanded) {
                      _expandedCardIds.remove(card.id);
                    } else {
                      _expandedCardIds.add(card.id);
                    }
                  });
                },
                icon: Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                ),
                label: Text(
                  expanded ? 'Hide Card Details' : 'Show Card Details',
                ),
              ),
              if (expanded) ...[
                const Divider(height: 14),
                _detailRow(
                  'Reported Outstanding',
                  detail.latestReportedOutstandingPaise,
                ),
                _detailRow(
                  'Statement',
                  detail.latestStatement?.statementBalancePaise,
                ),
                _detailRow(
                  'Paid Since Statement',
                  detail.confirmedRepaymentsPaise,
                ),
                _detailRow(
                  'Estimated Bill Remaining',
                  detail.statementRemainingPaise,
                ),
                _detailRow(
                  'Estimated Available Credit',
                  detail.availableCreditPaise,
                ),
                _detailRow(
                  'Last Bank-Reported Credit',
                  detail.lastReportedAvailableCreditPaise,
                ),
                if (detail.statementAnchoredUnbilledPaise != null)
                  _detailRow(
                    'Unbilled Since Statement Cutoff',
                    detail.statementAnchoredUnbilledPaise,
                  ),
                const SizedBox(height: 8),
                Text(
                  'Repayment History (${detail.repaymentHistory.length})',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                if (detail.repaymentHistory.isEmpty)
                  Text(
                    'No Repayments Recorded Yet.',
                    style: TextStyle(color: colors.textMuted, fontSize: 12),
                  )
                else
                  ...detail.repaymentHistory
                      .take(3)
                      .map(
                        (r) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  r.payee,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                              Text(
                                MoneyFormat.formatPaise(r.amountPaise),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                const SizedBox(height: 8),
                Text(
                  'Card Activity (${detail.cardActivity.length})',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                if (detail.cardActivity.isEmpty)
                  Text(
                    'No Card Activity Yet.',
                    style: TextStyle(color: colors.textMuted, fontSize: 12),
                  )
                else
                  ...detail.cardActivity
                      .take(4)
                      .map(
                        (t) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  t.payee,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                              Text(
                                MoneyFormat.formatPaise(t.amountPaise),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ],
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton(
                  onPressed: () => context.push('/accounts/card/${card.id}'),
                  child: const Text('Card Detail'),
                ),
                OutlinedButton(
                  onPressed: () => _editBillingCycleDialog(context, ref, card),
                  child: const Text('Billing Cycle'),
                ),
                OutlinedButton(
                  onPressed: () => _hideCard(context, ref, card),
                  child: const Text('Hide Card'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, int? paise) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5)),
          Text(
            paise != null ? MoneyFormat.formatPaise(paise) : 'Unavailable',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Future<void> _hideCard(
    BuildContext context,
    WidgetRef ref,
    AccountRecord card,
  ) async {
    final store = ref.read(workbenchStoreProvider);
    await store.setAccountIncluded(card.id, false);
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (!context.mounted) return;
    WorkbenchFeedback.show(
      context,
      '${card.name} Hidden',
      actionLabel: 'Undo',
      onAction: () async {
        await store.setAccountIncluded(card.id, true);
        await ref.read(ledgerSnapshotProvider.notifier).refresh();
      },
    );
  }

  Future<void> _showRestoreHiddenCardsSheet(
    BuildContext context,
    WidgetRef ref,
    List<AccountRecord> hiddenCards,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hiddenCards.first.kind == AccountKind.bank
                    ? 'Restore hidden accounts'
                    : 'Restore Hidden Cards',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...hiddenCards.map(
                (card) => ListTile(
                  leading: Icon(
                    card.kind == AccountKind.bank
                        ? Icons.account_balance_outlined
                        : Icons.credit_card_outlined,
                  ),
                  title: Text('${card.name} · ••${card.last4}'),
                  subtitle: Text(card.institution),
                  trailing: FilledButton(
                    onPressed: () async {
                      await ref
                          .read(workbenchStoreProvider)
                          .setAccountIncluded(card.id, true);
                      await ref.read(ledgerSnapshotProvider.notifier).refresh();
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        WorkbenchFeedback.show(
                          context,
                          '${card.name} Restored',
                        );
                      }
                    },
                    child: const Text('Restore'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editBillingCycleDialog(
    BuildContext context,
    WidgetRef ref,
    AccountRecord card,
  ) async {
    final closeCtrl = TextEditingController(
      text: (card.statementCloseDay > 0 ? card.statementCloseDay : 19)
          .toString(),
    );
    final limitCtrl = TextEditingController(
      text: card.creditLimitPaise != null
          ? (card.creditLimitPaise! / 100).toStringAsFixed(0)
          : '',
    );
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('${card.name} Billing Cycle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: closeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Statement Close Day (1–31)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: limitCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Credit Limit (₹, Optional)',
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
              child: const Text('Save Cycle'),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      final closeDay = (int.tryParse(closeCtrl.text.trim()) ?? 19).clamp(1, 31);
      final limitPaise = limitCtrl.text.trim().isNotEmpty
          ? MoneyFormat.parseRupeesToPaise(limitCtrl.text)
          : null;
      await ref
          .read(workbenchStoreProvider)
          .addOrUpdateAccount(
            card.copyWith(
              statementCloseDay: closeDay,
              creditLimitPaise: limitPaise,
            ),
          );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Billing Cycle Saved');
      }
    } finally {
      closeCtrl.dispose();
      limitCtrl.dispose();
    }
  }

  Future<void> _addAccountDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final instCtrl = TextEditingController();
    final last4Ctrl = TextEditingController();
    final limitOrBalCtrl = TextEditingController();
    var kind = AccountKind.bank;

    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: const Text('Add Account Or Card'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<AccountKind>(
                    initialValue: kind,
                    decoration: const InputDecoration(
                      labelText: 'Account Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: AccountKind.bank,
                        child: Text('Bank Account'),
                      ),
                      DropdownMenuItem(
                        value: AccountKind.creditCard,
                        child: Text('Credit Card'),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => kind = v ?? AccountKind.bank),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Account Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Bank Or Issuer',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: last4Ctrl,
                    maxLength: 4,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Last 4 Digits',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  TextField(
                    controller: limitOrBalCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: kind == AccountKind.creditCard
                          ? 'Credit Limit (₹, Optional)'
                          : 'Manual Balance Override (₹, Optional)',
                      border: const OutlineInputBorder(),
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
                child: const Text('Save Account'),
              ),
            ],
          ),
        ),
      );
      if (ok != true || !context.mounted) return;
      final name = nameCtrl.text.trim();
      final inst = instCtrl.text.trim();
      final last4 = last4Ctrl.text.trim().padLeft(4, '0');
      if (name.isEmpty || inst.isEmpty) {
        WorkbenchFeedback.show(
          context,
          'Enter Account Name And Institution',
          isError: true,
        );
        return;
      }
      final amountPaise = limitOrBalCtrl.text.trim().isNotEmpty
          ? MoneyFormat.parseRupeesToPaise(limitOrBalCtrl.text)
          : null;
      final now = ref.read(clockProvider).now().toUtc();
      await ref
          .read(workbenchStoreProvider)
          .addOrUpdateAccount(
            AccountRecord(
              id: 'acct_${now.microsecondsSinceEpoch}',
              name: name,
              institution: inst,
              last4: last4,
              kind: kind,
              manualBalancePaise: kind == AccountKind.bank ? amountPaise : null,
              manualBalanceUpdatedAt:
                  (kind == AccountKind.bank && amountPaise != null)
                  ? now
                  : null,
              creditLimitPaise: kind == AccountKind.creditCard
                  ? amountPaise
                  : null,
            ),
          );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Account "$name" Added');
      }
    } finally {
      nameCtrl.dispose();
      instCtrl.dispose();
      last4Ctrl.dispose();
      limitOrBalCtrl.dispose();
    }
  }

  Future<void> _recordBalanceDialog(
    BuildContext context,
    WidgetRef ref,
    AccountRecord account,
  ) async {
    final balCtrl = TextEditingController(
      text: account.manualBalancePaise != null
          ? (account.manualBalancePaise! / 100).toStringAsFixed(0)
          : '',
    );
    try {
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Update ${account.name} Balance'),
          content: TextField(
            controller: balCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Manual Balance Override (₹)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'clear'),
              child: const Text('Use SMS Balance'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'save'),
              child: const Text('Save Override'),
            ),
          ],
        ),
      );
      if (action == null || action == 'cancel' || !context.mounted) return;
      if (action == 'clear') {
        await ref
            .read(workbenchStoreProvider)
            .setManualBankBalance(account.id, null);
        await ref.read(ledgerSnapshotProvider.notifier).refresh();
        if (context.mounted) {
          WorkbenchFeedback.show(context, 'Manual Balance Override Cleared');
        }
        return;
      }

      final paise = MoneyFormat.parseRupeesToPaise(balCtrl.text);
      if (paise == null || paise < 0) {
        WorkbenchFeedback.show(
          context,
          'Enter A Valid Non-Negative Balance',
          isError: true,
        );
        return;
      }
      await ref
          .read(workbenchStoreProvider)
          .setManualBankBalance(account.id, paise);
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Manual Balance Override Saved');
      }
    } finally {
      balCtrl.dispose();
    }
  }
}
