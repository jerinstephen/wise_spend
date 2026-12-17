import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wise_spend/core/flavor.dart';
import 'package:wise_spend/data/database/workbench_database.dart';
import 'package:wise_spend/data/repositories/workbench_store.dart';
import 'package:wise_spend/data/security/security_service.dart';
import 'package:wise_spend/domain/models/financial_models.dart';
import 'package:wise_spend/main.dart';
import 'package:wise_spend/providers/workbench_providers.dart';

class _InMemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 120; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

void main() {
  testWidgets(
      'AUTO-SMS-01 & EDIT-01 & UX-01: Auto-request SMS permission, read mobile SMS, edit & undo',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;

    const smsChannel = MethodChannel('com.wisespend/sms');
    final calls = <String>[];
    var permissionGranted = false;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(smsChannel, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'checkSmsPermission':
          return permissionGranted;
        case 'requestSmsPermission':
          permissionGranted = true;
          return true;
        case 'queryInbox':
          return jsonEncode([
            {
              'address': 'AD-HDFCBK',
              'body':
                  'Rs.1,200.00 debited from A/c XX4821 via UPI to Swiggy. Avl Bal Rs.18,800.00',
              'date': DateTime.utc(2026, 12, 16, 9, 0).millisecondsSinceEpoch,
            },
          ]);
      }
      return null;
    });

    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(smsChannel, null);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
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
            Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0)),
          ),
          flavorCapabilitiesProvider.overrideWith(
            (ref) async => const FlavorCapabilities(
              flavor: AppFlavor.sideload,
              isIos: false,
            ),
          ),
          securityServiceProvider.overrideWithValue(
            SecurityService(store: _InMemorySecureStore()),
          ),
        ],
        child: const SmsWorkbenchApp(),
      ),
    );

    await _pumpUntilFound(
      tester,
      find.text('Synced 1 New Mobile SMS Transactions'),
    );

    // Verify sample data UI is gone and SMS permission was requested automatically.
    expect(find.text('Load Sample Data'), findsNothing);
    expect(calls, containsAllInOrder(['checkSmsPermission', 'requestSmsPermission', 'queryInbox']));
    expect(find.text('₹18,800'), findsOneWidget);
    expect(find.textContaining('₹18,800 In '), findsOneWidget);
    expect(find.text('−₹1,200'), findsOneWidget);

    // Dismiss SnackBar before interacting with bottom sheet.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));

    // Navigate to Activity tab and verify mobile SMS entry appears.
    await tester.tap(find.text('Activity'));
    await _pumpUntilFound(tester, find.text('Swiggy'));
    expect(find.text('Swiggy'), findsOneWidget);

    // Open Payment Detail Sheet, edit note, save, verify Undo SnackBar.
    await tester.tap(find.text('Swiggy'));
    await _pumpUntilFound(tester, find.text('Save Changes'));
    await tester.pump(const Duration(milliseconds: 350));

    await tester.enterText(
      find.widgetWithText(TextField, 'Note'),
      'Updated Lunch Note',
    );
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Save Changes'));
    await _pumpUntilFound(tester, find.text('Payment Changes Saved'));

    expect(find.text('Payment Changes Saved'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('AUTO-SMS-02: Denied SMS permission prompts cleanly and keeps manual entry open',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.0;

    const smsChannel = MethodChannel('com.wisespend/sms');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(smsChannel, (call) async {
      if (call.method == 'checkSmsPermission') return false;
      if (call.method == 'requestSmsPermission') return false;
      return null;
    });

    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(smsChannel, null);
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
            Clock.fixed(DateTime.utc(2026, 12, 16, 10, 0)),
          ),
          flavorCapabilitiesProvider.overrideWith(
            (ref) async => const FlavorCapabilities(
              flavor: AppFlavor.playBankSms,
              isIos: false,
            ),
          ),
          securityServiceProvider.overrideWithValue(
            SecurityService(store: _InMemorySecureStore()),
          ),
        ],
        child: const SmsWorkbenchApp(),
      ),
    );

    await _pumpUntilFound(tester, find.text('Grant SMS Permission'));

    expect(find.text('SMS Permission Needed'), findsOneWidget);
    expect(find.text('Grant SMS Permission'), findsOneWidget);
    expect(find.text('Add Manual Entry'), findsOneWidget);
    expect(find.text('Load Sample Data'), findsNothing);
  });

  testWidgets('TRANSFER-UI-01: Reviews are opt-in and a spending decision persists',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1500);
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
        name: 'HDFC 4821',
        institution: 'HDFC',
        last4: '4821',
        kind: AccountKind.bank,
      ),
    );
    await store.addOrUpdateAccount(
      const AccountRecord(
        id: 'acct_icici_1234',
        name: 'ICICI 1234',
        institution: 'ICICI',
        last4: '1234',
        kind: AccountKind.bank,
      ),
    );
    await store.addManualTransaction(
      FinancialTransaction(
        id: 'txn_xfer_debit',
        fingerprint: 'fp_xfer_debit',
        accountId: 'acct_hdfc_4821',
        flow: FlowType.spend,
        amountPaise: 500000,
        isDebit: true,
        paymentMethod: PaymentMethod.netBanking,
        category: 'General Spend',
        payee: 'Self Transfer Out',
        effectiveAt: DateTime.utc(2026, 12, 16, 8, 0),
      ),
    );
    await store.addManualTransaction(
      FinancialTransaction(
        id: 'txn_xfer_credit',
        fingerprint: 'fp_xfer_credit',
        accountId: 'acct_icici_1234',
        flow: FlowType.income,
        amountPaise: 500000,
        isDebit: false,
        paymentMethod: PaymentMethod.netBanking,
        category: 'Income',
        payee: 'Self Transfer In',
        effectiveAt: DateTime.utc(2026, 12, 16, 8, 5),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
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
            SecurityService(store: _InMemorySecureStore()),
          ),
        ],
        child: const SmsWorkbenchApp(),
      ),
    );

    await _pumpUntilFound(tester, find.text('Today'));
    expect(find.textContaining('Possible transfers'), findsNothing);
    await tester.tap(find.text('Activity'));
    await _pumpUntilFound(tester, find.text('Self Transfer Out'));
    expect(find.text('Self Transfer Out'), findsOneWidget);
    expect(find.textContaining('Possible transfers'), findsNothing);
    await tester.tap(find.byTooltip('Review transactions'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Possible transfers'), findsOneWidget);
    await tester.tap(find.text('Spending').last);
    await _pumpUntilFound(tester, find.text('No transfers to review'));
    expect(find.text('No transfers to review'), findsOneWidget);
    await tester.tapAt(const Offset(10, 30));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan').last);
    await _pumpUntilFound(tester, find.text('Monthly Limits'));
    await tester.dragUntilVisible(
      find.byTooltip('Increase Limit'), find.byType(ListView).last,
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase Limit'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
