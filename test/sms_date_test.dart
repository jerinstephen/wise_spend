import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wise_spend/data/database/workbench_database.dart';
import 'package:wise_spend/data/repositories/workbench_store.dart';
import 'package:wise_spend/domain/parsers/sms_transaction_parser.dart';

void main() {
  final received = DateTime.utc(2015, 12, 15, 20, 32);
  ParsedSmsResult parse() => SmsTransactionParser.parseSms(
    id: 'hdfc',
    sender: 'AD-HDFCBK',
    receivedAt: received,
    knownAccounts: const [],
    body: '''Sent Rs.16000.00
From HDFC Bank A/C *6897
To GANESH ENTERPRISES
On 31/12/26
Ref 735935212231
Not You?
Call 18002586161/SMS BLOCK UPI to 7308080808''',
  );

  test('Future HDFC posting uses original receipt timestamp', () {
    final result = parse();
    expect(result.transaction?.effectiveAt, received);
    expect(result.transaction?.amountPaise, 1600000);
    expect(result.transaction?.referenceNumber, '735935212231');
    expect(result.discoveredAccount?.last4, '6897');
  });
  test('Reject impossible dates and keep valid India dates near midnight', () {
    expect(
      SmsTransactionParser.parseEffectiveDate('On 31/02/15', received),
      received,
    );
    expect(
      SmsTransactionParser.parseEffectiveDate('On 15/12/15', received),
      DateTime.utc(2015, 12, 14, 20, 32),
    );
    expect(
      SmsTransactionParser.parseEffectiveDate('On 16/12/15', received),
      received,
    );
  });
  test('Upgrade repairs archived SMS dates without reimporting', () async {
    final db = WorkbenchDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await WorkbenchStore(db: db).ingestParsedResults([parse()]);
    await db.customStatement(
      'UPDATE transactions SET effective_at = 1798718400',
    );
    await db.migration.onUpgrade(db.createMigrator(), 14, 15);
    expect(
      (await db.select(db.transactions).getSingle()).effectiveAt.toUtc(),
      received,
    );
  });
  test(
    'HDFC closing reports replay once, with no duplicate transactions',
    () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = WorkbenchStore(db: db);
      final report = SmsTransactionParser.parseSms(
        id: 'daily',
        sender: 'AD-HDFCBK',
        body: 'Available Bal in HDFC Bank A/c XX6897 as on yesterday:16-DEC-26 is INR 4,492.11. Cheques are subject to clearing.',
        receivedAt: DateTime.utc(2026, 12, 17, 2, 16),
        knownAccounts: const [],
      );
      expect(report.transaction, isNull);
      expect(report.balanceObservation?.balancePaise, 449211);
      await store.ingestParsedResults([report, parse()]);
      await db.delete(db.balanceObservations).go();
      for (var i = 0; i < 2; i++) {
        await db.migration.onUpgrade(db.createMigrator(), 15, 16);
      }
      final obs = await db.select(db.balanceObservations).getSingle();
      expect(obs.observedAt.toUtc(), DateTime.utc(2026, 12, 16, 18, 29, 59));
      expect(obs.balancePaise, 449211);
      expect(obs.sourceId, report.archive.id);
      expect((await db.select(db.transactions).get()).length, 1);
    },
  );
}
