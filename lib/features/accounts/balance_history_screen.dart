import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/time_utils.dart';
import '../../core/workbench_theme.dart';
import '../../domain/engines/bank_balances.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

class BalanceHistoryScreen extends ConsumerStatefulWidget {
  const BalanceHistoryScreen({super.key, this.initialAccountId});

  final String? initialAccountId;

  @override
  ConsumerState<BalanceHistoryScreen> createState() =>
      _BalanceHistoryScreenState();
}

class _BalanceHistoryScreenState extends ConsumerState<BalanceHistoryScreen> {
  String? _selectedAccountId;

  @override
  void initState() {
    super.initState();
    _selectedAccountId = widget.initialAccountId;
  }

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchColors.of(context);
    final snapshotAsync = ref.watch(ledgerSnapshotProvider);
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Balance History'),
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
        ],
      ),
      body: snapshotAsync.when(
        skipLoadingOnReload: true,
        data: (snapshot) {
          final banks = snapshot.bankBalanceResult.perAccount;
          if (banks.isEmpty) {
            return const Center(
              child: Text('No Bank Accounts Detected Yet.'),
            );
          }

          if (masked) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.visibility_off_outlined,
                          size: 36,
                          color: colors.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Balances Are Hidden',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Show Balances To View Bank Balance Charts And Transaction History.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.textMuted),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () async {
                            await ref
                                .read(preferencesProvider.notifier)
                                .toggleAmountsHidden(false);
                            if (context.mounted) {
                              WorkbenchFeedback.show(
                                context,
                                'Balances Visible',
                              );
                            }
                          },
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('Show Balances'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          final active = banks
                  .where((b) => b.account.id == _selectedAccountId)
                  .firstOrNull ??
              banks.first;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: banks.map((b) {
                    final selected = b.account.id == active.account.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${b.account.institution} ••${b.account.last4}'),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedAccountId = b.account.id),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ),
              const SizedBox(height: 12),
              _BalanceAccountSummaryCard(summary: active, colors: colors),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Balance Trend',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      if (active.balanceHistory.isEmpty)
                        Text(
                          'No Daily Balance Snapshots Yet.',
                          style: TextStyle(color: colors.textMuted),
                        )
                      else
                        SizedBox(
                          height: 110,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: BalanceSparklinePainter(
                              points: active.balanceHistory
                                  .map((o) => o.balancePaise.toDouble())
                                  .toList(growable: false),
                              lineColor: colors.mintAccent,
                              fillColor:
                                  colors.mintAccent.withValues(alpha: 0.14),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Daily Reports (${active.balanceHistory.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              if (active.balanceHistory.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Reported Balance Snapshots Yet.'),
                  ),
                )
              else
                ...active.balanceHistory.reversed.map((obs) {
                  final local = WorkbenchTime.toLocal(
                    obs.observedAt,
                    WorkbenchTime.istLocation(),
                  );
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      title: Text(MoneyFormat.formatPaise(obs.balancePaise)),
                      subtitle: Text(
                        '${local.day}/${local.month}/${local.year} · ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 12),
              Text(
                'Matched Transactions (${active.matchedTransactions.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              if (active.matchedTransactions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No Matched Bank Transactions Yet.'),
                  ),
                )
              else
                ...active.matchedTransactions.take(40).map(
                      (t) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          dense: true,
                          title: Text(t.payee),
                          subtitle: Text('${t.flow.label} · ${t.category}'),
                          trailing: AmountText(
                            t.amountPaise,
                            useTrueMinusForPositive: t.isDebit,
                            showPlusForPositive: !t.isDebit,
                            debtHighlight: t.isDebit,
                          ),
                        ),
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
}

class _BalanceAccountSummaryCard extends StatelessWidget {
  const _BalanceAccountSummaryCard({
    required this.summary,
    required this.colors,
  });

  final AccountBalanceSummary summary;
  final WorkbenchColors colors;

  @override
  Widget build(BuildContext context) {
    final delta = summary.changeSincePreviousReportPaise;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${summary.account.name} · ••${summary.account.last4}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            AmountText(
              summary.balancePaise,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (delta != null) ...[
              const SizedBox(height: 6),
              Text(
                'Since Previous Report: ${MoneyFormat.formatPaise(delta, showPlusForPositive: true)}',
                style: TextStyle(
                  color: delta >= 0 ? colors.mintAccent : colors.debtRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class BalanceSparklinePainter extends CustomPainter {
  const BalanceSparklinePainter({
    required this.points,
    required this.lineColor,
    required this.fillColor,
  });

  final List<double> points;
  final Color lineColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final minVal = points.reduce(math.min);
    final maxVal = points.reduce(math.max);
    final span = (maxVal - minVal).abs();

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : (i / (points.length - 1)) * size.width;
      final norm = span == 0 ? 0.5 : (points[i] - minVal) / span;
      final y = size.height - 8 - norm * (size.height - 16);
      offsets.add(Offset(x, y));
    }

    if (offsets.length == 1) {
      canvas.drawCircle(
        offsets.first,
        4,
        Paint()..color = lineColor,
      );
      return;
    }

    final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 1; i < offsets.length; i++) {
      path.lineTo(offsets[i].dx, offsets[i].dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    canvas.drawPath(fillPath, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant BalanceSparklinePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}
