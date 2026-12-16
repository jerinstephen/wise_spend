import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../data/database/workbench_database.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

final tripsListProvider = FutureProvider.autoDispose<List<TripRow>>((ref) {
  return ref.watch(databaseProvider).select(ref.watch(databaseProvider).trips).get();
});

final tripExpensesListProvider =
    FutureProvider.autoDispose.family<List<TripExpenseRow>, String>((ref, tripId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.tripExpenses)..where((e) => e.tripId.equals(tripId))).get();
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
                    trip.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      _addExpenseDialog(context, ref, participants),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Expense'),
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
                var netOwedToYouPaise = 0;

                for (final e in expenses) {
                  fullPaidPaise += e.totalPaise;
                  if (!e.isSettlement) {
                    personalSharePaise += e.personalSharePaise;
                  }
                  final shares = Map<String, dynamic>.from(
                    jsonDecode(e.sharesJson) as Map,
                  );
                  if (e.paidBy == 'You') {
                    for (final entry in shares.entries) {
                      if (entry.key != 'You') {
                        netOwedToYouPaise += (entry.value as num).toInt();
                      }
                    }
                  } else if (shares.containsKey('You')) {
                    netOwedToYouPaise -= (shares['You'] as num).toInt();
                  }
                }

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
                        const Text('Others Owe You (Net)'),
                        AmountText(
                          netOwedToYouPaise,
                          showPlusForPositive: true,
                        ),
                      ],
                    ),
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
}
