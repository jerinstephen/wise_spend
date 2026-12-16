import 'package:wise_spend/data/repositories/workbench_store.dart';
import 'package:wise_spend/domain/models/financial_models.dart';

/// Test-only fixture helper (keeps production code free of synthetic sample data).
Future<void> insertTestBackupFixture(WorkbenchStore store) async {
  await store.addOrUpdateAccount(
    const AccountRecord(
      id: 'acct_test_bank',
      name: 'Test Bank',
      institution: 'HDFC',
      last4: '4821',
      kind: AccountKind.bank,
    ),
  );
  await store.addManualTransaction(
    FinancialTransaction(
      id: 'txn_test_1',
      fingerprint: 'fp_test_1',
      accountId: 'acct_test_bank',
      flow: FlowType.spend,
      amountPaise: 120000,
      isDebit: true,
      paymentMethod: PaymentMethod.upi,
      category: 'Food & Dining',
      payee: 'Swiggy',
      effectiveAt: DateTime.utc(2026, 12, 16, 4, 0),
    ),
  );
  await store.addManualTransaction(
    FinancialTransaction(
      id: 'txn_test_2',
      fingerprint: 'fp_test_2',
      accountId: 'acct_test_bank',
      flow: FlowType.spend,
      amountPaise: 80000,
      isDebit: true,
      paymentMethod: PaymentMethod.upi,
      category: 'Groceries',
      payee: 'Blinkit',
      effectiveAt: DateTime.utc(2026, 12, 16, 5, 0),
    ),
  );
}
