import 'package:flutter/foundation.dart';

enum FlowType {
  spend('SPEND', 'Spend'),
  income('INCOME', 'Income'),
  transfer('TRANSFER', 'Transfer'),
  repayment('REPAYMENT', 'Repayment'),
  excluded('EXCLUDED', 'Excluded'),
  notMe('NOT_ME', 'Not Me');

  const FlowType(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static FlowType fromStorage(String value) {
    return FlowType.values.firstWhere(
      (e) => e.storageKey == value,
      orElse: () => FlowType.spend,
    );
  }
}

enum PaymentMethod {
  upi('UPI', 'UPI'),
  creditCard('CREDIT_CARD', 'Credit Card'),
  debitCard('DEBIT_CARD', 'Debit Card'),
  netBanking('NET_BANKING', 'Net Banking'),
  cash('CASH', 'Cash'),
  other('OTHER', 'Other');

  const PaymentMethod(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static PaymentMethod fromStorage(String value) {
    return PaymentMethod.values.firstWhere(
      (e) => e.storageKey == value,
      orElse: () => PaymentMethod.other,
    );
  }
}

enum AccountKind {
  bank('BANK', 'Bank Account'),
  creditCard('CREDIT_CARD', 'Credit Card'),
  wallet('WALLET', 'Wallet');

  const AccountKind(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static AccountKind fromStorage(String value) {
    return AccountKind.values.firstWhere(
      (e) => e.storageKey == value,
      orElse: () => AccountKind.bank,
    );
  }
}

@immutable
class AccountRecord {
  const AccountRecord({
    required this.id,
    required this.name,
    required this.institution,
    required this.last4,
    required this.kind,
    this.manualBalancePaise,
    this.manualBalanceUpdatedAt,
    this.creditLimitPaise,
    this.statementCloseDay = 19,
    this.dueDay,
    this.aprBps,
    this.isIncluded = true,
  });

  final String id;
  final String name;
  final String institution;
  final String last4;
  final AccountKind kind;
  final int? manualBalancePaise;
  final DateTime? manualBalanceUpdatedAt;
  final int? creditLimitPaise;
  final int statementCloseDay;
  final int? dueDay;
  final int? aprBps;
  final bool isIncluded;

  AccountRecord copyWith({
    String? name,
    String? institution,
    String? last4,
    AccountKind? kind,
    int? manualBalancePaise,
    bool clearManualBalance = false,
    DateTime? manualBalanceUpdatedAt,
    int? creditLimitPaise,
    int? statementCloseDay,
    int? dueDay,
    int? aprBps,
    bool? isIncluded,
  }) {
    return AccountRecord(
      id: id,
      name: name ?? this.name,
      institution: institution ?? this.institution,
      last4: last4 ?? this.last4,
      kind: kind ?? this.kind,
      manualBalancePaise: clearManualBalance
          ? null
          : (manualBalancePaise ?? this.manualBalancePaise),
      manualBalanceUpdatedAt: clearManualBalance
          ? null
          : (manualBalanceUpdatedAt ?? this.manualBalanceUpdatedAt),
      creditLimitPaise: creditLimitPaise ?? this.creditLimitPaise,
      statementCloseDay: statementCloseDay ?? this.statementCloseDay,
      dueDay: dueDay ?? this.dueDay,
      aprBps: aprBps ?? this.aprBps,
      isIncluded: isIncluded ?? this.isIncluded,
    );
  }
}

@immutable
class BalanceObservation {
  const BalanceObservation({
    required this.id,
    required this.accountId,
    required this.observedAt,
    required this.balancePaise,
    this.availableCreditPaise,
    this.reportedOutstandingPaise,
    this.sourceId,
    this.isValid = true,
  });

  final String id;
  final String accountId;
  final DateTime observedAt;
  final int balancePaise;
  final int? availableCreditPaise;
  final int? reportedOutstandingPaise;
  final String? sourceId;
  final bool isValid;
}

@immutable
class FinancialTransaction {
  const FinancialTransaction({
    required this.id,
    required this.fingerprint,
    required this.accountId,
    required this.flow,
    required this.amountPaise,
    required this.isDebit,
    required this.paymentMethod,
    required this.category,
    required this.payee,
    required this.effectiveAt,
    this.linkedAccountId,
    this.personalSharePaise,
    this.refundAdjustmentPaise = 0,
    this.transferHoldActive = false,
    this.isDuplicate = false,
    this.duplicateOfId,
    this.isCardFundedUpi = false,
    this.note = '',
    this.tags = const [],
    this.sourceRecordId,
    this.hasExplicitUserChoice = false,
    this.locationLabel,
    this.referenceNumber,
  });

  final String id;
  final String fingerprint;
  final String accountId;
  final String? linkedAccountId;
  final FlowType flow;
  final int amountPaise;
  final bool isDebit;
  final int? personalSharePaise;
  final int refundAdjustmentPaise;
  final bool transferHoldActive;
  final bool isDuplicate;
  final String? duplicateOfId;
  final bool isCardFundedUpi;
  final PaymentMethod paymentMethod;
  final String category;
  final String payee;
  final String note;
  final List<String> tags;
  final DateTime effectiveAt;
  final String? sourceRecordId;
  final bool hasExplicitUserChoice;
  final String? locationLabel;
  final String? referenceNumber;

  /// Effective personal spending amount in paise after splits and refund adjustments.
  int get effectivePersonalAmountPaise {
    final base = personalSharePaise ?? amountPaise;
    final adjusted = base - refundAdjustmentPaise;
    return adjusted > 0 ? adjusted : 0;
  }

  /// Signed bank/card cash movement in paise (negative for debit, positive for credit).
  int get signedMovementPaise => isDebit ? -amountPaise : amountPaise;

  bool get isEligiblePersonalSpend {
    if (isDuplicate || transferHoldActive) return false;
    if (flow != FlowType.spend) return false;
    return effectivePersonalAmountPaise > 0;
  }

  FinancialTransaction copyWith({
    String? accountId,
    String? linkedAccountId,
    FlowType? flow,
    int? amountPaise,
    bool? isDebit,
    int? personalSharePaise,
    bool clearPersonalShare = false,
    int? refundAdjustmentPaise,
    bool? transferHoldActive,
    bool? isDuplicate,
    String? duplicateOfId,
    bool? isCardFundedUpi,
    PaymentMethod? paymentMethod,
    String? category,
    String? payee,
    String? note,
    List<String>? tags,
    DateTime? effectiveAt,
    String? sourceRecordId,
    bool? hasExplicitUserChoice,
    String? locationLabel,
    String? referenceNumber,
  }) {
    return FinancialTransaction(
      id: id,
      fingerprint: fingerprint,
      accountId: accountId ?? this.accountId,
      linkedAccountId: linkedAccountId ?? this.linkedAccountId,
      flow: flow ?? this.flow,
      amountPaise: amountPaise ?? this.amountPaise,
      isDebit: isDebit ?? this.isDebit,
      personalSharePaise: clearPersonalShare
          ? null
          : (personalSharePaise ?? this.personalSharePaise),
      refundAdjustmentPaise:
          refundAdjustmentPaise ?? this.refundAdjustmentPaise,
      transferHoldActive: transferHoldActive ?? this.transferHoldActive,
      isDuplicate: isDuplicate ?? this.isDuplicate,
      duplicateOfId: duplicateOfId ?? this.duplicateOfId,
      isCardFundedUpi: isCardFundedUpi ?? this.isCardFundedUpi,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      category: category ?? this.category,
      payee: payee ?? this.payee,
      note: note ?? this.note,
      tags: tags ?? this.tags,
      effectiveAt: effectiveAt ?? this.effectiveAt,
      sourceRecordId: sourceRecordId ?? this.sourceRecordId,
      hasExplicitUserChoice:
          hasExplicitUserChoice ?? this.hasExplicitUserChoice,
      locationLabel: locationLabel ?? this.locationLabel,
      referenceNumber: referenceNumber ?? this.referenceNumber,
    );
  }
}

@immutable
class CardStatement {
  const CardStatement({
    required this.id,
    required this.cardAccountId,
    required this.cycleStart,
    required this.cycleClose,
    required this.dueDate,
    required this.statementBalancePaise,
    required this.minimumDuePaise,
    this.aprBps,
    this.isEmiOffer = false,
  });

  final String id;
  final String cardAccountId;
  final DateTime cycleStart;
  final DateTime cycleClose;
  final DateTime dueDate;
  final int statementBalancePaise;
  final int minimumDuePaise;
  final int? aprBps;
  final bool isEmiOffer;
}

enum CommitmentFrequency {
  once('ONCE', 'One-Time'),
  monthly('MONTHLY', 'Monthly EMI / Loan');

  const CommitmentFrequency(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static CommitmentFrequency fromStorage(String value) {
    return CommitmentFrequency.values.firstWhere(
      (e) => e.storageKey == value,
      orElse: () => CommitmentFrequency.once,
    );
  }
}

@immutable
class CommitmentItem {
  const CommitmentItem({
    required this.id,
    required this.title,
    required this.amountPaise,
    required this.dueAt,
    required this.category,
    this.accountId,
    this.cardAccountId,
    this.isIncluded = true,
    this.matchedTransactionId,
    this.isReminderOnly = false,
    this.isEstimate = false,
    this.isUncertainMatch = false,
    this.frequency = CommitmentFrequency.once,
  });

  final String id;
  final String title;
  final int amountPaise;
  final DateTime dueAt;
  final String category;
  final String? accountId;
  final String? cardAccountId;
  final bool isIncluded;
  final String? matchedTransactionId;
  final bool isReminderOnly;
  final bool isEstimate;
  final bool isUncertainMatch;
  final CommitmentFrequency frequency;

  CommitmentItem copyWith({
    String? title,
    int? amountPaise,
    DateTime? dueAt,
    String? category,
    String? accountId,
    String? cardAccountId,
    bool? isIncluded,
    String? matchedTransactionId,
    bool clearMatchedTransaction = false,
    bool? isReminderOnly,
    bool? isEstimate,
    bool? isUncertainMatch,
    CommitmentFrequency? frequency,
  }) {
    return CommitmentItem(
      id: id,
      title: title ?? this.title,
      amountPaise: amountPaise ?? this.amountPaise,
      dueAt: dueAt ?? this.dueAt,
      category: category ?? this.category,
      accountId: accountId ?? this.accountId,
      cardAccountId: cardAccountId ?? this.cardAccountId,
      isIncluded: isIncluded ?? this.isIncluded,
      matchedTransactionId: clearMatchedTransaction
          ? null
          : (matchedTransactionId ?? this.matchedTransactionId),
      isReminderOnly: isReminderOnly ?? this.isReminderOnly,
      isEstimate: isEstimate ?? this.isEstimate,
      isUncertainMatch: isUncertainMatch ?? this.isUncertainMatch,
      frequency: frequency ?? this.frequency,
    );
  }
}

@immutable
class SourceArchiveRecord {
  const SourceArchiveRecord({
    required this.id,
    required this.sourceType,
    required this.sender,
    required this.body,
    required this.receivedAt,
    required this.fingerprint,
    this.isDeleted = false,
  });

  final String id;
  final String sourceType; // sms, csv, xml, manual
  final String sender;
  final String body;
  final DateTime receivedAt;
  final String fingerprint;
  final bool isDeleted;
}

@immutable
class PayeeRule {
  const PayeeRule({
    required this.id,
    required this.payeePattern,
    required this.category,
    required this.flow,
    required this.updatedAt,
  });

  final String id;
  final String payeePattern;
  final String category;
  final FlowType flow;
  final DateTime updatedAt;
}

@immutable
class VendorEntry {
  const VendorEntry({
    required this.aliasKey,
    required this.name,
    required this.category,
    required this.origin,
    this.flow = FlowType.spend,
    this.isMonthlyCommitment = false,
    this.defaultDueDay,
  });

  final String aliasKey;
  final String name;
  final String category;
  final String origin; // bundled, paytm, map, alias, user
  final FlowType flow;
  final bool isMonthlyCommitment;
  final int? defaultDueDay;

  VendorEntry copyWith({
    String? name,
    String? category,
    String? origin,
    FlowType? flow,
    bool? isMonthlyCommitment,
    int? defaultDueDay,
  }) {
    return VendorEntry(
      aliasKey: aliasKey,
      name: name ?? this.name,
      category: category ?? this.category,
      origin: origin ?? this.origin,
      flow: flow ?? this.flow,
      isMonthlyCommitment: isMonthlyCommitment ?? this.isMonthlyCommitment,
      defaultDueDay: defaultDueDay ?? this.defaultDueDay,
    );
  }
}

@immutable
class RecurringBillForecast {
  const RecurringBillForecast({
    required this.title,
    required this.vendorKey,
    required this.category,
    required this.estimatedPaise,
    required this.expectedDueAt,
    required this.sourceTag,
    required this.occurrenceCount,
    this.isEstimated = true,
    this.alreadyCommitted = false,
  });

  final String title;
  final String vendorKey;
  final String category;
  final int estimatedPaise;
  final DateTime expectedDueAt;
  final String sourceTag; // 'Recurring · Estimated', 'AutoPay', 'Monthly Subscription', 'Due Reminder'
  final int occurrenceCount;
  final bool isEstimated;
  final bool alreadyCommitted;
}
