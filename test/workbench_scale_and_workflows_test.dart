import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wise_spend/core/flavor.dart';
import 'package:wise_spend/core/time_utils.dart';
import 'package:wise_spend/data/database/workbench_database.dart';
import 'package:wise_spend/data/repositories/workbench_store.dart';
import 'package:wise_spend/data/security/security_service.dart';
import 'package:wise_spend/domain/models/financial_models.dart';
import 'package:wise_spend/domain/parsers/sms_transaction_parser.dart';
import 'package:wise_spend/main.dart';
import 'package:wise_spend/providers/workbench_providers.dart';

class _MemStore implements SecureKeyValueStore {
  final Map<String, String> _m = {};
  @override
  Future<void> delete(String key) async => _m.remove(key);
  @override
  Future<String?> read(String key) async => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 120; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

void main() {
  setUpAll(WorkbenchTime.ensureInitialized);

  group('Scale, Security & Ingestion Workflows', () {
    test('30,000 synthetic records: indexed Top 10 and fast saved summary',
        () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);

      final companions = List<TransactionsCompanion>.generate(30000, (i) {
        final day = (i % 28) + 1;
        final amountPaise = (i % 500 + 1) * 100;
        final effectiveAt = DateTime.utc(2026, 12, day, i % 24, i % 60);
        return WorkbenchDatabase.transactionToCompanion(
          FinancialTransaction(
            id: 'syn_$i',
            fingerprint: 'syn_fp_$i',
            accountId: 'acct_hdfc_bank',
            flow: FlowType.spend,
            amountPaise: amountPaise,
            isDebit: true,
            paymentMethod:
                i.isEven ? PaymentMethod.upi : PaymentMethod.creditCard,
            category: 'General Spend',
            payee: 'Merchant ${i % 100}',
            effectiveAt: effectiveAt,
          ),
        );
      });

      await db.batch((b) {
        b.insertAll(db.transactions, companions);
      });

      final swQuery = Stopwatch()..start();
      final top10 = await db.queryTop10Spends(
        year: 2026,
        month: 12,
        location: WorkbenchTime.istLocation(),
      );
      swQuery.stop();

      expect(top10.length, 10);
      expect(top10.first.personalAmountPaise, 50000);
      expect(swQuery.elapsedMilliseconds, lessThan(2000));

      // Resolve and verify fast startup summary read < 150ms
      await store.resolveLedger(
        insightsYear: 2026,
        insightsMonth: 12,
        useIsolate: false,
      );
      final swSummary = Stopwatch()..start();
      final summary = await store.readFastStartupSummary();
      swSummary.stop();
      expect(summary, isNotNull);
      expect(swSummary.elapsedMilliseconds, lessThan(150));
    });

    test('Payee rule respects explicit user choice on other payments', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = WorkbenchStore(
        db: db,
        activeClock: Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0)),
      );

      final t1 = FinancialTransaction(
        id: 't_auto',
        fingerprint: 'fp_auto',
        accountId: 'b1',
        flow: FlowType.spend,
        amountPaise: 50000,
        isDebit: true,
        paymentMethod: PaymentMethod.upi,
        category: 'General Spend',
        payee: 'Swiggy Instamart',
        effectiveAt: DateTime.utc(2026, 12, 15),
        hasExplicitUserChoice: false,
      );
      final t2 = FinancialTransaction(
        id: 't_explicit',
        fingerprint: 'fp_explicit',
        accountId: 'b1',
        flow: FlowType.spend,
        amountPaise: 70000,
        isDebit: true,
        paymentMethod: PaymentMethod.upi,
        category: 'Entertainment',
        payee: 'Swiggy Dineout',
        effectiveAt: DateTime.utc(2026, 12, 16),
        hasExplicitUserChoice: true,
      );
      await store.addManualTransaction(t1);
      await store.addManualTransaction(t2);

      final affected = await store.applyPayeeRule(
        payeePattern: 'Swiggy',
        category: 'Groceries',
        flow: FlowType.spend,
      );
      expect(affected, 1);

      final all = await db.queryActivity();
      final autoRow = all.firstWhere((e) => e.id == 't_auto');
      final explicitRow = all.firstWhere((e) => e.id == 't_explicit');
      expect(autoRow.category, 'Groceries');
      expect(explicitRow.category, 'Entertainment');
    });

    test('Widget placement ownership prevents unauthorized overwrite', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = WorkbenchStore(db: db);

      await store.saveWidgetPlacement(
        widgetId: 42,
        ownerToken: 'owner_token_1',
        monthlyLimitPaise: 1500000,
      );

      await expectLater(
        () => store.saveWidgetPlacement(
          widgetId: 42,
          ownerToken: 'wrong_owner',
          monthlyLimitPaise: 9999999,
        ),
        throwsStateError,
      );
    });

    test('CSV/XML import deduplication and deletion history respected', () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = WorkbenchStore(db: db);

      const csv = '''date,payee,amount,flow,category,method,account,note
2026-12-16T10:00:00Z,Metro Rail,120.00,SPEND,Transport,UPI,acct_default_bank,Commute''';
      final parsedCsv =
          SmsTransactionParser.parseCsv(csvText: csv, knownAccounts: const []);
      expect(parsedCsv.length, 1);
      expect(await store.ingestParsedResults(parsedCsv), 1);
      // Re-importing same CSV yields 0 new transactions
      expect(await store.ingestParsedResults(parsedCsv), 0);

      const xml = '''<smses><sms address="AD-HDFCBK" date="1765879200000" body="Rs.500.00 debited from A/c XX4821 via UPI to Zomato." /></smses>''';
      final parsedXml =
          SmsTransactionParser.parseXml(xmlText: xml, knownAccounts: const []);
      expect(parsedXml.length, 1);
      expect(parsedXml.first.transaction?.payee, 'Zomato');

      // Mark XML archive deleted, delete txn, and verify re-ingest skips deleted fingerprint
      await (db.update(db.sourceArchives)
            ..where(
              (a) => a.fingerprint.equals(parsedXml.first.archive.fingerprint),
            ))
          .write(const SourceArchivesCompanion(isDeleted: Value(true)));
      // Even if inserted first as deleted before transaction exists:
      final deletedOnly = ParsedSmsResult(
        archive: SourceArchiveRecord(
          id: 'arch_del',
          sourceType: 'sms',
          sender: 'TEST',
          body: 'Rs.100 debited at Coffee',
          receivedAt: DateTime.utc(2026, 12, 16),
          fingerprint: 'del_fp_1',
          isDeleted: true,
        ),
      );
      await store.ingestParsedResults([deletedOnly]);
      final reingest = SmsTransactionParser.parseSms(
        id: 're1',
        sender: 'TEST',
        body: 'Rs.100 debited at Coffee',
        receivedAt: DateTime.utc(2026, 12, 16),
        knownAccounts: const [],
      );
      // Mark fingerprint matching del_fp_1
      final skipped = await store.ingestParsedResults([
        ParsedSmsResult(
          archive: SourceArchiveRecord(
            id: reingest.archive.id,
            sourceType: 'sms',
            sender: 'TEST',
            body: 'Rs.100 debited at Coffee',
            receivedAt: DateTime.utc(2026, 12, 16),
            fingerprint: 'del_fp_1',
          ),
          transaction: reingest.transaction?.copyWith(),
        ),
      ]);
      expect(skipped, 0);
    });
  });

  group('Multi-Screen & Mindful UI Verification', () {
    testWidgets('Check Before You Buy waiting-list creates zero transactions',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            useBackgroundIsolateProvider.overrideWithValue(false),
            clockProvider.overrideWithValue(
              Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0)),
            ),
            flavorCapabilitiesProvider.overrideWith(
              (ref) async => const FlavorCapabilities(
                flavor: AppFlavor.manual,
                isIos: false,
              ),
            ),
            securityServiceProvider.overrideWithValue(
              SecurityService(store: _MemStore()),
            ),
          ],
          child: const SmsWorkbenchApp(),
        ),
      );

      await _pumpUntil(tester, find.text('Mindful Spending'));
      await tester.tap(find.text('Mindful Spending'));
      await _pumpUntil(tester, find.text('Check Purchase Impact'));

      await tester.tap(find.text('Check Purchase Impact'));
      await _pumpUntil(tester, find.text('Wait 72 Hours'));

      await tester.enterText(
        find.widgetWithText(TextField, 'Item Name'),
        'Mechanical Keyboard',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (₹)'),
        '6500',
      );
      await tester.tap(find.text('Wait 72 Hours'));
      await _pumpUntil(
        tester,
        find.text('Saved To Waiting List (No Bank Movement Created)'),
      );

      final txns = await db.queryActivity();
      expect(txns, isEmpty);
      final waitItems = await db.select(db.waitingListItems).get();
      expect(waitItems.length, 1);
      expect(waitItems.first.title, 'Mechanical Keyboard');
    });
  });
}
