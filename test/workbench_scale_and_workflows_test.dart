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
import 'package:wise_spend/domain/engines/category_batch_planner.dart';
import 'package:wise_spend/domain/engines/ledger_isolate_resolver.dart';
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
      await tester.ensureVisible(find.text('Mindful Spending'));
      await tester.pump();
      await tester.tap(find.text('Mindful Spending'));
      await _pumpUntil(tester, find.text('Check Purchase Impact'));

      await tester.tap(find.text('Check Purchase Impact'));
      await _pumpUntil(tester, find.text('Remind Me Tomorrow'));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.byType(TextField).at(0),
        'Mechanical Keyboard',
      );
      await tester.enterText(
        find.byType(TextField).at(1),
        '6500',
      );
      await tester.ensureVisible(find.text('Remind Me Tomorrow'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Remind Me Tomorrow'));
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

    testWidgets('Category batch planner groups biggest first and Label Spending supports Undo',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = WorkbenchStore(
        db: db,
        activeClock: Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0)),
      );

      // Insert two unlabelled payee groups: Corner Chai Stall (3x ₹100 = ₹300) and Urban Bazaar (1x ₹900)
      for (var i = 0; i < 3; i++) {
        await store.addManualTransaction(
          FinancialTransaction(
            id: 'tea_$i',
            fingerprint: 'fp_tea_$i',
            accountId: 'b1',
            flow: FlowType.spend,
            amountPaise: 10000,
            isDebit: true,
            paymentMethod: PaymentMethod.upi,
            category: 'General Spend',
            payee: 'Corner Chai Stall',
            effectiveAt: DateTime.utc(2026, 12, 10 + i),
          ),
        );
      }
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'big_1',
          fingerprint: 'fp_big_1',
          accountId: 'b1',
          flow: FlowType.spend,
          amountPaise: 90000,
          isDebit: true,
          paymentMethod: PaymentMethod.upi,
          category: 'General Spend',
          payee: 'Urban Bazaar',
          effectiveAt: DateTime.utc(2026, 12, 14),
        ),
      );

      // Verify CategoryBatchPlanner ordering (Biggest First: Urban Bazaar ₹900 before Corner Chai Stall ₹300)
      final allTxns = await db.queryActivity();
      final groups = CategoryBatchPlanner.buildUnlabelledGroups(
        transactions: allTxns,
        payeeRules: const [],
      );
      expect(groups.length, 2);
      expect(groups.first.payee, 'Urban Bazaar');
      expect(groups[1].payee, 'Corner Chai Stall');
      expect(groups[1].paymentCount, 3);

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

      await _pumpUntil(tester, find.text('Label Spending (2)'));
      await tester.tap(find.text('Label Spending (2)'));
      await _pumpUntil(tester, find.text('Group 1 Of 2'));

      expect(find.text('Urban Bazaar'), findsOneWidget);
      await tester.tap(find.text('Yes, Food · Label All 1'));
      await _pumpUntil(tester, find.text('Urban Bazaar → Food'));

      // Now Group 2 (Corner Chai Stall) is shown, and Undo reverts Urban Bazaar
      expect(find.text('Corner Chai Stall'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await _pumpUntil(tester, find.text('Reverted Urban Bazaar Label'));
      expect(find.text('Urban Bazaar'), findsOneWidget);
    });

    test('Persistent worker isolate handles >250 batches and reuses worker cleanly',
        () async {
      addTearDown(LedgerIsolateResolver.disposeWorker);

      final rawMessages = List<Map<String, dynamic>>.generate(300, (i) {
        return <String, dynamic>{
          'address': 'AD-HDFCBK',
          'body':
              'Rs.${100 + (i % 50)}.00 debited from A/c XX4821 via UPI to Merchant$i. Avl Bal Rs.25,000.00',
          'date': DateTime.utc(2026, 12, 16, 9, 0)
              .add(Duration(minutes: i))
              .millisecondsSinceEpoch,
        };
      });

      const knownAccount = AccountRecord(
        id: 'acct_hdfc_4821',
        name: 'HDFC 4821',
        institution: 'HDFC',
        last4: '4821',
        kind: AccountKind.bank,
      );

      final parsed = await LedgerIsolateResolver.parseSmsBatchInBackground(
        rawMessages,
        const [knownAccount],
      );
      expect(parsed.length, 300);
      final txns = parsed
          .map((e) => e.transaction)
          .whereType<FinancialTransaction>()
          .toList(growable: false);
      expect(txns.length, 300);

      final snapshot = await LedgerIsolateResolver.resolveInBackground(
        LedgerResolutionRequest(
          accounts: const [knownAccount],
          observations: const [],
          transactions: txns,
          statements: const [],
          commitments: const [],
          payeeRules: const [],
          asOfUtc: DateTime.utc(2026, 12, 16, 18, 0),
          timeZoneName: 'Asia/Kolkata',
          weeklyLimitPaise: 500000,
          weeklyCategories: const {},
          insightsYear: 2026,
          insightsMonth: 12,
          revision: 1,
        ),
      );
      expect(snapshot.resolvedTransactions.length, 300);
      expect(snapshot.monthlySpendPaise, greaterThan(0));
    });

    testWidgets(
        'Accounts Show/Hide Balances, Hide Card, Restore Hidden Cards & Balance History',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.0;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);

      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'acct_hdfc_4821',
          name: 'HDFC Savings',
          institution: 'HDFC',
          last4: '4821',
          kind: AccountKind.bank,
        ),
      );
      await store.addBalanceObservation(
        BalanceObservation(
          id: 'obs_1',
          accountId: 'acct_hdfc_4821',
          observedAt: DateTime.utc(2026, 12, 14, 9, 0),
          balancePaise: 2000000,
        ),
      );
      await store.addBalanceObservation(
        BalanceObservation(
          id: 'obs_2',
          accountId: 'acct_hdfc_4821',
          observedAt: DateTime.utc(2026, 12, 16, 9, 0),
          balancePaise: 2500000,
        ),
      );
      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'acct_icici_card',
          name: 'ICICI Coral',
          institution: 'ICICI',
          last4: '9034',
          kind: AccountKind.creditCard,
          creditLimitPaise: 10000000,
          statementCloseDay: 19,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            useBackgroundIsolateProvider.overrideWithValue(false),
            clockProvider.overrideWithValue(fixedClock),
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

      await _pumpUntil(tester, find.text('Accounts & Cards'));
      await tester.tap(find.text('Accounts & Cards'));
      await _pumpUntil(tester, find.text('Credit Card Center'));

      await tester.tap(find.byTooltip('Account options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hide account from bank totals'));
      await _pumpUntil(tester, find.text('Restore hidden accounts (1)'));
      expect(find.byTooltip('Account options'), findsNothing);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore hidden accounts (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore'));
      await _pumpUntil(tester, find.byTooltip('Account options'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Account options'), findsOneWidget);

      // Unmasked: shows Since Previous Report, Balance & Transaction History, Daily Cycle Allowance
      expect(find.textContaining('Since Previous Report:'), findsOneWidget);
      expect(find.text('Balance & Transaction History'), findsOneWidget);
      expect(find.text('Daily Cycle Allowance'), findsOneWidget);
      expect(find.text('Card Detail'), findsOneWidget);
      expect(find.text('Billing Cycle'), findsOneWidget);
      expect(find.text('Hide Card'), findsOneWidget);

      // Hide Balances -> masks with ₹ ••••••, hides sensitive details, keeps card header/actions
      await tester.tap(find.text('Hide Balances'));
      await _pumpUntil(tester, find.text('Show Balances'));
      expect(find.text('₹ ••••••'), findsWidgets);
      expect(find.textContaining('Since Previous Report:'), findsNothing);
      expect(find.text('Balance & Transaction History'), findsNothing);
      expect(find.text('Daily Cycle Allowance'), findsNothing);
      expect(find.text('ICICI Coral · ••9034'), findsOneWidget);
      expect(find.text('Card Detail'), findsOneWidget);
      expect(find.text('Billing Cycle'), findsOneWidget);
      expect(find.text('Hide Card'), findsOneWidget);

      // Open Balance History while hidden -> prompt to Show Balances
      await tester.tap(find.text('Balance History'));
      await _pumpUntil(tester, find.text('Balances Are Hidden'));
      expect(find.text('Balances Are Hidden'), findsOneWidget);
      await tester.tap(find.text('Show Balances'));
      await _pumpUntil(tester, find.text('Balance Trend'));
      expect(find.text('Balance Trend'), findsOneWidget);

      // Back to Accounts -> Hide Card -> Restore Hidden Cards (1) -> Restore
      await tester.pageBack();
      await _pumpUntil(tester, find.text('Hide Card'));
      await tester.ensureVisible(find.text('Hide Card'));
      await tester.tap(find.text('Hide Card'));
      await _pumpUntil(tester, find.text('Restore Hidden Cards (1)'));
      expect(find.text('ICICI Coral · ••9034'), findsNothing);

      await tester.ensureVisible(find.text('Restore Hidden Cards (1)'));
      await tester.tap(find.text('Restore Hidden Cards (1)'));
      await _pumpUntil(tester, find.text('Restore'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Restore'));
      await _pumpUntil(tester, find.text('ICICI Coral · ••9034'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('ICICI Coral · ••9034'), findsOneWidget);
      expect(find.text('Hide Card'), findsOneWidget);
    });

    testWidgets(
        'Plan private salary shows Left For Month without salary + CC Activity screen shows card spending',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.0;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);

      await store.setPreference('monthlySalaryPaise', '10000000'); // ₹1,00,000
      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'acct_cc_axis',
          name: 'Axis Magnus',
          institution: 'AXIS',
          last4: '5511',
          kind: AccountKind.creditCard,
          statementCloseDay: 19,
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'txn_cc_axis_1',
          fingerprint: 'fp_cc_axis_1',
          accountId: 'acct_cc_axis',
          flow: FlowType.spend,
          amountPaise: 600000, // ₹6,000
          isDebit: true,
          paymentMethod: PaymentMethod.creditCard,
          category: 'Dining',
          payee: 'Taj Bistro',
          effectiveAt: DateTime.utc(2026, 12, 16, 8, 0),
        ),
      );
      await store.saveCommitment(
        CommitmentItem(
          id: 'c_vendor',
          title: 'Vendor Inventory',
          amountPaise: 1400000, // ₹14,000
          dueAt: DateTime.utc(2026, 12, 20, 12, 0),
          category: 'Vendor & Inventory',
          frequency: CommitmentFrequency.once,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            useBackgroundIsolateProvider.overrideWithValue(false),
            clockProvider.overrideWithValue(fixedClock),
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

      // Left For Month = 1,00,000 - (14,000 + 6,000) = ₹80,000, Salary ₹1,00,000 never displayed!
      await _pumpUntil(tester, find.text('What You May Have Left This Month'));
      expect(find.text('What You May Have Left This Month'), findsOneWidget);
      expect(find.text('₹80,000'), findsOneWidget);
      expect(find.textContaining('1,00,000'), findsNothing);

      // Verify Plan shows CC Outstanding Included and Deductions lists card obligation explicitly
      await tester.tap(find.text('Plan'));
      await _pumpUntil(tester, find.text('CC Outstanding Included'));
      expect(find.text('CC Outstanding Included'), findsOneWidget);
      expect(find.text('Axis Magnus ••5511 · ₹6,000'), findsOneWidget);

      await tester.tap(find.text('Deductions'));
      await _pumpUntil(
        tester,
        find.text('Axis Magnus ••5511 · Credit Card Outstanding'),
      );
      expect(
        find.text('Axis Magnus ••5511 · Credit Card Outstanding'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await _pumpUntil(tester, find.text('Plan'));

      // Open CC Activity chip on Today -> verify Taj Bistro & ₹6,000 render
      await tester.tap(find.text('Today'));
      await _pumpUntil(tester, find.text('CC Activity'));
      await tester.ensureVisible(find.text('CC Activity'));
      await tester.tap(find.text('CC Activity'));
      await _pumpUntil(tester, find.text('Taj Bistro'));
      expect(find.text('Total Credit Card Spend'), findsOneWidget);
      expect(find.text('Taj Bistro'), findsOneWidget);
      expect(find.text('AXIS ••5511'), findsOneWidget);
    });

    testWidgets(
        'PaymentDetailSheet allows marking transaction as Known Vendor & Every Month Commitment',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.0;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fixedClock = Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0));
      final store = WorkbenchStore(db: db, activeClock: fixedClock);

      await store.addOrUpdateAccount(
        const AccountRecord(
          id: 'acct_bank',
          name: 'HDFC 4821',
          institution: 'HDFC',
          last4: '4821',
          kind: AccountKind.bank,
        ),
      );
      await store.addManualTransaction(
        FinancialTransaction(
          id: 'txn_v1',
          fingerprint: 'fp_v1',
          accountId: 'acct_bank',
          flow: FlowType.spend,
          amountPaise: 1400000,
          isDebit: true,
          paymentMethod: PaymentMethod.netBanking,
          category: 'Utilities',
          payee: 'WWW AIRTEL IN SI',
          effectiveAt: DateTime.utc(2026, 12, 14, 9, 0),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            useBackgroundIsolateProvider.overrideWithValue(false),
            clockProvider.overrideWithValue(fixedClock),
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

      await _pumpUntil(tester, find.text('Activity'));
      await tester.tap(find.text('Activity'));
      await _pumpUntil(tester, find.text('Airtel'));
      await tester.tap(find.text('Airtel'));
      await _pumpUntil(tester, find.text('Mark As Every Month Commitment'));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.ensureVisible(find.text('Mark As Every Month Commitment'));
      await tester.tap(find.text('Mark As Every Month Commitment'));
      await tester.pump();
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await _pumpUntil(tester, find.text('Saved Vendor & Every Month Commitment'));

      final comms = await db.select(db.commitments).get();
      expect(
        comms.any(
          (c) =>
              c.amountPaise == 1400000 &&
              c.frequency == CommitmentFrequency.monthly.storageKey,
        ),
        isTrue,
      );
      final monthlyVendors = await db.searchVendors(monthlyOnly: true);
      expect(
        monthlyVendors.any((v) => v.name == 'Airtel' && v.isMonthlyCommitment),
        isTrue,
      );
    });

    testWidgets('Alerts screen & Settings display all 6 styled notification channels cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            databaseProvider.overrideWithValue(db),
            useBackgroundIsolateProvider.overrideWithValue(false),
            clockProvider.overrideWithValue(
              Clock.fixed(DateTime.utc(2026, 12, 17, 10, 0)),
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

      await _pumpUntil(tester, find.byTooltip('Settings'));
      await tester.tap(find.byTooltip('Settings'));
      await _pumpUntil(tester, find.text('Encrypted SWB Backups'));

      await tester.scrollUntilVisible(
        find.text('Notification Alerts & Feed'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Notification Alerts & Feed'));
      await tester.pump();
      await tester.tap(find.text('Notification Alerts & Feed'));
      await _pumpUntil(tester, find.text('Notification Alerts'));
      expect(find.text('Notification Alerts'), findsOneWidget);

      expect(find.textContaining('Spent At Swiggy', findRichText: true), findsOneWidget);
      expect(find.textContaining('HDFC Bank Code Received', findRichText: true), findsOneWidget);
      expect(find.textContaining('80% Of Monthly Cap Used', findRichText: true), findsOneWidget);
      expect(find.textContaining('Card Bill Generates In 2 Days', findRichText: true), findsOneWidget);
      expect(find.textContaining('Salary Credited', findRichText: true), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Yesterday You Spent', findRichText: true),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('Yesterday You Spent', findRichText: true), findsOneWidget);
      expect(find.text('Copy Code'), findsOneWidget);
      expect(find.text('Not A Spend'), findsOneWidget);
      expect(find.text('Plan Payment'), findsOneWidget);
      expect(find.text('Open Card'), findsOneWidget);
    });
  });
}
