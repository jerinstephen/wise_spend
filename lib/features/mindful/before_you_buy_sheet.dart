import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/workbench_theme.dart';
import '../../data/database/workbench_database.dart';
import '../../domain/models/financial_models.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class BeforeYouBuySheet extends ConsumerStatefulWidget {
  const BeforeYouBuySheet({super.key});

  @override
  ConsumerState<BeforeYouBuySheet> createState() => _BeforeYouBuySheetState();
}

class _BeforeYouBuySheetState extends ConsumerState<BeforeYouBuySheet> {
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshot = ref.watch(ledgerSnapshotProvider).asData?.value;
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;

    final pricePaise = MoneyFormat.parseRupeesToPaise(_priceCtrl.text) ?? 0;
    final pace = snapshot?.dailyPaceSummary;
    final dailyPace = pace?.dailyPacePaise ?? 0;
    final leftToday = (pace?.leftTodayPaise ?? 0) > 0 ? pace!.leftTodayPaise! : 0;

    final daysOfPace =
        (dailyPace > 0 && pricePaise > 0) ? (pricePaise / dailyPace).ceil() : 0;
    final fitsToday = pricePaise > 0
        ? (pricePaise <= leftToday ? pricePaise : leftToday)
        : 0;
    final doesNotFit = pricePaise > fitsToday ? pricePaise - fitsToday : 0;
    final fitRatio = pricePaise > 0 ? (fitsToday / pricePaise).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Before You Buy',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'What Is It?',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                hintText: 'Noise-Cancelling Headphones',
                filled: true,
                fillColor: colors.tonalPill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'How Much?',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                prefixText: '₹ ',
                hintText: '4,500',
                filled: true,
                fillColor: colors.tonalPill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          pricePaise > 0 && dailyPace > 0
                              ? '$daysOfPace ${daysOfPace == 1 ? 'Day' : 'Days'}'
                              : 'Pace Check',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            pricePaise > 0 && dailyPace > 0
                                ? 'Of Your Daily Pace'
                                : 'Enter Price To Compare',
                            style: TextStyle(color: colors.textMuted),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: SizedBox(
                        height: 8,
                        child: Row(
                          children: [
                            Expanded(
                              flex: (fitRatio * 1000).round().clamp(1, 1000),
                              child: Container(
                                color: pricePaise > 0
                                    ? colors.mintAccent
                                    : colors.tonalPill,
                              ),
                            ),
                            if (fitRatio < 1.0 && pricePaise > 0)
                              Expanded(
                                flex: ((1 - fitRatio) * 1000)
                                    .round()
                                    .clamp(1, 1000),
                                child: Container(color: colors.amberAccent),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${MoneyFormat.formatPaise(fitsToday, masked: masked)} Fits Today',
                          style: TextStyle(
                            color: colors.mintAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "${MoneyFormat.formatPaise(doesNotFit, masked: masked)} Doesn't",
                          style: TextStyle(
                            color: colors.amberAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sleep On It. If You Still Want It Tomorrow, It Is A Real Want, And Buying It Then Is A Fine Choice.',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.pinkAccent,
                foregroundColor: colors.onPinkAccent,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: _isSaving ? null : () => _handleDecision('wait'),
              child: const Text(
                'Remind Me Tomorrow',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.mintAccent,
                side: BorderSide(color: colors.mintAccent, width: 1.2),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: _isSaving ? null : () => _handleDecision('skip'),
              child: Text(
                pricePaise > 0
                    ? "I'll Skip It · Count ${MoneyFormat.formatPaise(pricePaise, masked: masked)} As Saved"
                    : "I'll Skip It",
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _isSaving ? null : () => _handleDecision('buy'),
              child: Text(
                'Buy It Now',
                style: TextStyle(color: colors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDecision(String decision) async {
    final title = _titleCtrl.text.trim();
    final paise = MoneyFormat.parseRupeesToPaise(_priceCtrl.text);
    if (title.isEmpty || paise == null || paise <= 0) {
      WorkbenchFeedback.show(
        context,
        'Enter A Valid Item Name And Price',
        isError: true,
      );
      return;
    }
    setState(() => _isSaving = true);
    final now = ref.read(clockProvider).now().toUtc();

    try {
      if (decision == 'wait' || decision == 'skip') {
        final db = ref.read(databaseProvider);
        await db.into(db.waitingListItems).insert(
              WaitingListItemsCompanion(
                id: Value('wait_${now.microsecondsSinceEpoch}'),
                title: Value(title),
                pricePaise: Value(paise),
                reason: Value(
                  decision == 'skip'
                      ? 'Skipped In Before You Buy'
                      : 'Remind Tomorrow',
                ),
                status: Value(decision == 'skip' ? 'SKIPPED' : 'WAITING'),
                createdAt: Value(now),
                remindAt: Value(now.add(const Duration(days: 1))),
              ),
            );
        if (!mounted) return;
        Navigator.of(context).pop();
        WorkbenchFeedback.show(
          context,
          decision == 'skip'
              ? 'Skipped (No Bank Movement Created)'
              : 'Saved To Waiting List (No Bank Movement Created)',
        );
        return;
      }

      final store = ref.read(workbenchStoreProvider);
      final accounts = await store.getAccounts();
      final acctId =
          accounts.isNotEmpty ? accounts.first.id : 'acct_default_bank';
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'txn_cbyb_${now.microsecondsSinceEpoch}',
          fingerprint: 'cbyb_${now.microsecondsSinceEpoch}_${title.hashCode}',
          accountId: acctId,
          flow: FlowType.spend,
          amountPaise: paise,
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'Shopping',
          payee: title,
          note: 'Recorded From Before You Buy',
          effectiveAt: now,
          hasExplicitUserChoice: true,
        ),
      );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (!mounted) return;
      Navigator.of(context).pop();
      WorkbenchFeedback.show(context, 'Purchase Recorded');
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        WorkbenchFeedback.show(
          context,
          'Could Not Save Decision',
          isError: true,
        );
      }
    }
  }
}
