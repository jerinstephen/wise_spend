import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wise_spend/data/database/workbench_database.dart';
import 'package:wise_spend/data/repositories/workbench_store.dart';
import 'package:wise_spend/domain/models/financial_models.dart';
import 'package:wise_spend/domain/parsers/sms_transaction_parser.dart';

void main() {
  const card = AccountRecord(
    id: 'demo',
    name: 'Test',
    institution: 'HDFC',
    last4: '1234',
    kind: AccountKind.creditCard,
    statementCloseDay: 19,
  );
  final now = DateTime.utc(2026, 12, 17);
  ParsedSmsResult parse(String id, String text, [DateTime? received]) =>
      SmsTransactionParser.parseSms(
        id: id,
        sender: 'AD-HDFCBK',
        body: text,
        receivedAt: received ?? now,
        knownAccounts: [card],
      );

  test('Delayed purchase belongs to its original cycle, pending cashback is not income', () {
    final delayed = parse(
      'a',
      'Rs.575 spent on HDFC Bank Card x1234 at Cafe on 2026-11-13:13:29:01. SMS BLOCK CC 1234',
    );
    expect(
      delayed.transaction?.effectiveAt,
      DateTime.utc(2026, 11, 13, 7, 59, 1),
    );
    expect(delayed.transaction?.accountId, card.id);
    expect(
      parse(
        'b',
        'HDFC Bank Cardmember, Your request for cashback of Rs.1571 on card ending 1234 has been received and is under process',
      ).transaction,
      isNull,
    );
  });

  test(
    'Repair links both payment notices and counts the quoted bill once',
    () async {
      final db = WorkbenchDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = WorkbenchStore(db: db, activeClock: Clock.fixed(now));
      await store.addOrUpdateAccount(card);
      final bill = parse(
        'bill',
        'HDFC Bank Credit Card 1234 bill of Rs. 5000.50 can be paid in parts. Convert txns into EMIs.',
        DateTime.utc(2026, 11, 21),
      );
      expect(bill.transaction, isNull);
      expect(bill.discoveredStatement?.isEmiOffer, isTrue);
      final spend = parse(
        'purchase',
        'Spent Rs.1000 On HDFC Bank Card 1234 At Shop On 2026-11-21:18:50:52.Not You? SMS BLOCK CC 1234',
      );
      await store.ingestParsedResults([
        ParsedSmsResult(
          archive: bill.archive,
          transaction: FinancialTransaction(
            id: 'old',
            fingerprint: bill.archive.fingerprint,
            accountId: card.id,
            flow: FlowType.spend,
            amountPaise: 500050,
            isDebit: true,
            paymentMethod: PaymentMethod.creditCard,
            category: 'General Spend',
            payee: 'Bill',
            effectiveAt: now,
            sourceRecordId: bill.archive.id,
          ),
        ),
        spend,
        parse(
          'p1',
          'DEAR HDFCBANK CARDMEMBER, PAYMENT OF Rs. 5200.00 RECEIVED TOWARDS YOUR CREDIT CARD ENDING WITH 1234 ON 30-11-2026.YOUR AVAILABLE LIMIT IS RS. 711999.77',
        ),
        parse(
          'p2',
          'HDFC Bank Cardmember, Payment of Rs 5200 was credited to your card ending 1234 on 30/NOV/2026.',
        ),
      ]);
      await db.customStatement(
        "UPDATE transactions SET account_id='wrong', payment_method='OTHER' WHERE id!='old'",
      );
      await db.migration.onUpgrade(db.createMigrator(), 16, 17);
      final snapshot = await store.resolveLedger(
        insightsYear: 2026,
        insightsMonth: 12,
        useIsolate: false,
      );
      final detail = snapshot.cardDetails.single;
      expect(detail.confirmedRepaymentsPaise, 520000);
      expect(detail.totalOutstandingPaise, 80050);
      expect(snapshot.commitmentEvaluation.cardLiabilityPaise, 80050);
      expect((await db.queryActivity()).any((t) => t.id == 'old'), isFalse);
    },
  );
}
