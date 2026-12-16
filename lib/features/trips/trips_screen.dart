import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../data/database/workbench_database.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

final tripsListProvider = FutureProvider.autoDispose<List<TripRow>>((ref) {
  return ref
      .watch(databaseProvider)
      .select(ref.watch(databaseProvider).trips)
      .get();
});

final tripExpensesListProvider =
    FutureProvider.autoDispose.family<List<TripExpenseRow>, String>((ref, tripId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.tripExpenses)..where((e) => e.tripId.equals(tripId)))
      .get();
});

class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsAsync = ref.watch(tripsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trips & Splits'),
        actions: [
          IconButton(
            tooltip: 'Create Trip',
            icon: const Icon(Icons.add),
            onPressed: () => _createTripDialog(context, ref),
          ),
        ],
      ),
      body: tripsAsync.when(
        data: (trips) {
          if (trips.isEmpty) {
            return const Center(
              child: Text('No Trips Or Group Splits Yet.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: trips.length,
            itemBuilder: (context, index) => _TripCard(trip: trips[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: FilledButton(
            onPressed: () => ref.invalidate(tripsListProvider),
            child: const Text('Retry'),
          ),
        ),
      ),
    );
  }

  Future<void> _createTripDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final partsCtrl = TextEditingController(text: 'You, Friend');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Trip Or Split Group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Trip Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: partsCtrl,
              decoration: const InputDecoration(
                labelText: 'Participants (Comma Separated)',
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
            child: const Text('Create Trip'),
          ),
        ],
      ),
    );

    if (ok != true || !context.mounted) return;
    final name = nameCtrl.text.trim();
    final participants = partsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (name.isEmpty || participants.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter A Trip Name And Participants',
        isError: true,
      );
      return;
    }

    final now = ref.read(clockProvider).now().toUtc();
    final db = ref.read(databaseProvider);
    await db.into(db.trips).insert(
          TripsCompanion(
            id: Value('trip_${now.microsecondsSinceEpoch}'),
            name: Value(name),
            participantsJson: Value(jsonEncode(participants)),
            createdAt: Value(now),
          ),
        );
    ref.invalidate(tripsListProvider);
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Trip "$name" Created');
    }
  }
}

class _TripCard extends ConsumerWidget {
  const _TripCard({required this.trip});

  final TripRow trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final participants = (jsonDecode(trip.participantsJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList();
    final expensesAsync = ref.watch(tripExpensesListProvider(trip.id));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    trip.isSettled ? '${trip.name} (Settled)' : trip.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _addExpenseDialog(context, ref, participants),
                  child: const Text('Expense'),
                ),
                TextButton(
                  onPressed: () =>
                      _recordSettlementDialog(context, ref, participants),
                  child: const Text('Settle'),
                ),
              ],
            ),
            Text(
              'Participants: ${participants.join(', ')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            expensesAsync.when(
              data: (expenses) {
                var fullPaidPaise = 0;
                var personalSharePaise = 0;
                var settlementsPaise = 0;
                final netPerParticipant = <String, int>{
                  for (final p in participants) p: 0,
                };

                for (final e in expenses) {
                  if (e.isSettlement) {
                    settlementsPaise += e.totalPaise;
                  } else {
                    fullPaidPaise += e.totalPaise;
                    personalSharePaise += e.personalSharePaise;
                  }
                  final shares = Map<String, dynamic>.from(
                    jsonDecode(e.sharesJson) as Map,
                  );
                  netPerParticipant[e.paidBy] =
                      (netPerParticipant[e.paidBy] ?? 0) + e.totalPaise;
                  for (final entry in shares.entries) {
                    netPerParticipant[entry.key] =
                        (netPerParticipant[entry.key] ?? 0) -
                            (entry.value as num).toInt();
                  }
                }

                final yourNet = netPerParticipant['You'] ?? 0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Full Payments'),
                        AmountText(fullPaidPaise),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Your Personal Share'),
                        AmountText(personalSharePaise),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Recorded Settlements'),
                        AmountText(settlementsPaise),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Your Net Balance'),
                        AmountText(yourNet, showPlusForPositive: true),
                      ],
                    ),
                    if (expenses.isNotEmpty) ...[
                      const Divider(height: 20),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(
                          'Split Report & Entries (${expenses.length})',
                        ),
                        children: [
                          ...netPerParticipant.entries.map(
                            (p) => ListTile(
                              dense: true,
                              title: Text(p.key),
                              trailing: AmountText(
                                p.value,
                                showPlusForPositive: true,
                              ),
                            ),
                          ),
                          const Divider(),
                          ...expenses.map(
                            (e) => ListTile(
                              dense: true,
                              title: Text(
                                e.isSettlement
                                    ? 'Settlement: ${e.title}'
                                    : e.title,
                              ),
                              subtitle: Text(
                                e.isSettlement
                                    ? 'Paid By ${e.paidBy}'
                                    : 'Paid By ${e.paidBy} · Personal ${MoneyFormat.formatPaise(e.personalSharePaise)}',
                              ),
                              trailing: AmountText(e.totalPaise),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Could Not Compute Split Summary'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addExpenseDialog(
    BuildContext context,
    WidgetRef ref,
    List<String> participants,
  ) async {
    final titleCtrl = TextEditingController();
    final totalCtrl = TextEditingController();
    final personalCtrl = TextEditingController();
    var paidBy = participants.first;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Trip Expense'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Expense Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: totalCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Full Payment Amount (₹)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: personalCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Your Personal Share (₹, Blank For Equal Split)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: paidBy,
                  decoration: const InputDecoration(
                    labelText: 'Paid By',
                    border: OutlineInputBorder(),
                  ),
                  items: participants
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => setState(() => paidBy = v ?? paidBy),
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
              child: const Text('Save Expense'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || !context.mounted) return;
    final totalPaise = MoneyFormat.parseRupeesToPaise(totalCtrl.text);
    final title = titleCtrl.text.trim();
    if (totalPaise == null || totalPaise <= 0 || title.isEmpty) {
      WorkbenchFeedback.show(
        context,
        'Enter Valid Title And Amount',
        isError: true,
      );
      return;
    }

    final personalPaise = personalCtrl.text.trim().isEmpty
        ? totalPaise ~/ participants.length
        : (MoneyFormat.parseRupeesToPaise(personalCtrl.text) ??
            totalPaise ~/ participants.length);

    final othersCount = participants.where((p) => p != 'You').length;
    final remainingForOthers = totalPaise - personalPaise;
    final perOther = othersCount > 0 ? remainingForOthers ~/ othersCount : 0;
    final shares = <String, int>{};
    for (final p in participants) {
      shares[p] = p == 'You' ? personalPaise : perOther;
    }

    final now = ref.read(clockProvider).now().toUtc();
    final db = ref.read(databaseProvider);
    await db.into(db.tripExpenses).insert(
          TripExpensesCompanion(
            id: Value('texp_${now.microsecondsSinceEpoch}'),
            tripId: Value(trip.id),
            title: Value(title),
            totalPaise: Value(totalPaise),
            personalSharePaise: Value(personalPaise),
            paidBy: Value(paidBy),
            sharesJson: Value(jsonEncode(shares)),
            createdAt: Value(now),
          ),
        );
    ref.invalidate(tripExpensesListProvider(trip.id));
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Trip Expense Recorded');
    }
  }

  Future<void> _recordSettlementDialog(
    BuildContext context,
    WidgetRef ref,
    List<String> participants,
  ) async {
    if (participants.length < 2) {
      WorkbenchFeedback.show(
        context,
        'Need At Least Two Participants To Settle',
        isError: true,
      );
      return;
    }
    var fromParticipant = participants.last;
    var toParticipant = participants.first;
    final amountCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Record Settlement'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: fromParticipant,
                decoration: const InputDecoration(
                  labelText: 'Paid By',
                  border: OutlineInputBorder(),
                ),
                items: participants
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => fromParticipant = v ?? fromParticipant),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: toParticipant,
                decoration: const InputDecoration(
                  labelText: 'Received By',
                  border: OutlineInputBorder(),
                ),
                items: participants
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => toParticipant = v ?? toParticipant),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Settlement Amount (₹)',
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
              child: const Text('Record Settlement'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final amountPaise = MoneyFormat.parseRupeesToPaise(amountCtrl.text);
    if (amountPaise == null ||
        amountPaise <= 0 ||
        fromParticipant == toParticipant) {
      WorkbenchFeedback.show(
        context,
        'Select Distinct Participants And A Valid Amount',
        isError: true,
      );
      return;
    }

    final now = ref.read(clockProvider).now().toUtc();
    final db = ref.read(databaseProvider);
    await db.into(db.tripExpenses).insert(
          TripExpensesCompanion(
            id: Value('tset_${now.microsecondsSinceEpoch}'),
            tripId: Value(trip.id),
            title: Value('$fromParticipant → $toParticipant'),
            totalPaise: Value(amountPaise),
            personalSharePaise: const Value(0),
            paidBy: Value(fromParticipant),
            sharesJson: Value(jsonEncode({toParticipant: amountPaise})),
            createdAt: Value(now),
            isSettlement: const Value(true),
          ),
        );
    ref.invalidate(tripExpensesListProvider(trip.id));
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Settlement Recorded');
    }
  }
}
