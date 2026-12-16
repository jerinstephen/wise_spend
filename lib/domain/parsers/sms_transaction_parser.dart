import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:xml/xml.dart';
import '../../core/money.dart';
import '../models/financial_models.dart';

class ParsedSmsResult {
  const ParsedSmsResult({
    required this.archive,
    this.transaction,
    this.balanceObservation,
    this.discoveredAccount,
  });

  final SourceArchiveRecord archive;
  final FinancialTransaction? transaction;
  final BalanceObservation? balanceObservation;
  final AccountRecord? discoveredAccount;
}

/// Pure Dart parser for Indian bank/UPI/card SMS, CSV rows, and XML backups.
class SmsTransactionParser {
  const SmsTransactionParser._();

  static final RegExp _amountRegex = RegExp(
    r'(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _avlBalRegex = RegExp(
    r'(?:avl\.?\s*bal(?:ance)?|available\s*bal(?:ance)?|bal(?:ance)?(?:\s*is)?)\s*[:\-]?\s*(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _avlLimitRegex = RegExp(
    r'(?:avl\.?\s*(?:cr\.?\s*)?limit|available\s*(?:credit\s*)?limit)\s*[:\-]?\s*(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _acctLast4Regex = RegExp(
    r'(?:a/c|acct|account|card|xx+|x{2,})\s*(?:no\.?|ending|with)?\s*[xX\*]*([0-9]{4})',
    caseSensitive: false,
  );
  static final RegExp _payeeRegex = RegExp(
    r'(?:\bat\b|\bto\b|\btowards\b|\binfo\b[:\-]?)\s+([A-Za-z0-9@._&\-\s]{2,36}?)(?=\s+(?:on|via|ref|upi|avl|bal|not|if)\b|[.,](?:\s|$)|$)',
    caseSensitive: false,
  );

  static String computeFingerprint({
    required String sender,
    required String body,
    required DateTime receivedAt,
  }) {
    final normalized =
        '${sender.trim().toLowerCase()}|${body.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase()}|${receivedAt.toUtc().millisecondsSinceEpoch ~/ 60000}';
    return sha256.convert(utf8.encode(normalized)).toString();
  }

  static ParsedSmsResult parseSms({
    required String id,
    required String sender,
    required String body,
    required DateTime receivedAt,
    required List<AccountRecord> knownAccounts,
  }) {
    final fp = computeFingerprint(
      sender: sender,
      body: body,
      receivedAt: receivedAt,
    );
    final archive = SourceArchiveRecord(
      id: 'arch_$id',
      sourceType: 'sms',
      sender: sender,
      body: body,
      receivedAt: receivedAt,
      fingerprint: fp,
    );

    final lower = body.toLowerCase();
    final last4 = _acctLast4Regex.firstMatch(body)?.group(1);
    final isCreditCardText =
        lower.contains('credit card') || lower.contains('card ending');
    final matchedAccount = _matchAccount(last4, body, knownAccounts);

    final avlBalMatch = _avlBalRegex.firstMatch(body);
    final avlLimitMatch = _avlLimitRegex.firstMatch(body);

    final balPaise = avlBalMatch != null
        ? MoneyFormat.parseRupeesToPaise(avlBalMatch.group(1)!)
        : null;
    final limitPaise = avlLimitMatch != null
        ? MoneyFormat.parseRupeesToPaise(avlLimitMatch.group(1)!)
        : null;

    // Extract primary transaction amount (first monetary mention before Avl Bal if any).
    final amountMatch = _amountRegex.firstMatch(body);
    final amountPaise = amountMatch != null
        ? MoneyFormat.parseRupeesToPaise(amountMatch.group(1)!)
        : null;

    final isDebit = lower.contains('debited') ||
        lower.contains('spent') ||
        lower.contains('paid') ||
        lower.contains('sent') ||
        lower.contains('charged') ||
        lower.contains('withdrawn') ||
        lower.contains('purchase');
    final isCredit = lower.contains('credited') ||
        lower.contains('received') ||
        lower.contains('deposited') ||
        lower.contains('refund');

    final hasFinancialSignal = balPaise != null ||
        limitPaise != null ||
        ((amountPaise != null && amountPaise > 0) && (isDebit || isCredit));

    AccountRecord? discoveredAccount;
    AccountRecord? targetAccount = matchedAccount;
    if (targetAccount == null && hasFinancialSignal) {
      final cleanInst = sender.replaceAll(RegExp(r'^[A-Z]{2}-'), '').trim();
      final inst = cleanInst.isEmpty ? 'Bank' : cleanInst;
      final acctLast4 = last4 ?? '0000';
      final kind =
          isCreditCardText ? AccountKind.creditCard : AccountKind.bank;
      discoveredAccount = AccountRecord(
        id: isCreditCardText ? 'acct_card_$acctLast4' : 'acct_bank_$acctLast4',
        name: '$inst ${isCreditCardText ? 'Card' : 'Bank'}',
        institution: inst,
        last4: acctLast4,
        kind: kind,
      );
      targetAccount = discoveredAccount;
    }

    BalanceObservation? obs;
    if ((balPaise != null || limitPaise != null) && targetAccount != null) {
      obs = BalanceObservation(
        id: 'obs_$id',
        accountId: targetAccount.id,
        observedAt: receivedAt,
        balancePaise: balPaise ?? 0,
        availableCreditPaise: limitPaise,
        sourceId: archive.id,
        isValid: balPaise != null || limitPaise != null,
      );
    }

    if (amountPaise == null || amountPaise <= 0) {
      return ParsedSmsResult(
        archive: archive,
        balanceObservation: obs,
        discoveredAccount: discoveredAccount,
      );
    }

    if (!isDebit && !isCredit) {
      return ParsedSmsResult(
        archive: archive,
        balanceObservation: obs,
        discoveredAccount: discoveredAccount,
      );
    }

    final resolvedCard = isCreditCardText ||
        targetAccount?.kind == AccountKind.creditCard;
    final isUpiText = lower.contains('upi') || lower.contains('vpa') || lower.contains('@');
    final isCardFundedUpi = resolvedCard && isUpiText;

    final PaymentMethod method;
    if (resolvedCard) {
      method = PaymentMethod.creditCard;
    } else if (isUpiText) {
      method = PaymentMethod.upi;
    } else if (lower.contains('debit card')) {
      method = PaymentMethod.debitCard;
    } else if (lower.contains('neft') ||
        lower.contains('imps') ||
        lower.contains('rtgs') ||
        lower.contains('netbanking')) {
      method = PaymentMethod.netBanking;
    } else {
      method = PaymentMethod.other;
    }

    final isCardRepayment = isDebit &&
        (lower.contains('card bill') ||
            lower.contains('credit card payment') ||
            lower.contains('cc payment'));

    final FlowType flow;
    if (isCardRepayment) {
      flow = FlowType.repayment;
    } else if (isCredit && !isDebit) {
      flow = FlowType.income;
    } else {
      flow = FlowType.spend;
    }

    final payee = _extractPayee(body, sender);
    final category = inferCategory(payee: payee, body: body, flow: flow);

    final txn = FinancialTransaction(
      id: 'txn_$id',
      fingerprint: fp,
      accountId: targetAccount?.id ?? 'acct_default_bank',
      flow: flow,
      amountPaise: amountPaise,
      isDebit: isDebit,
      paymentMethod: method,
      isCardFundedUpi: isCardFundedUpi,
      category: category,
      payee: payee,
      effectiveAt: receivedAt,
      sourceRecordId: archive.id,
    );

    return ParsedSmsResult(
      archive: archive,
      transaction: txn,
      balanceObservation: obs,
      discoveredAccount: discoveredAccount,
    );
  }

  /// Parses CSV imports (`date,payee,amount,flow,category,method,account,note`).
  static List<ParsedSmsResult> parseCsv({
    required String csvText,
    required List<AccountRecord> knownAccounts,
  }) {
    final lines = const LineSplitter()
        .convert(csvText)
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const [];

    final startIndex = lines.first.toLowerCase().contains('amount') ? 1 : 0;
    final results = <ParsedSmsResult>[];

    for (var i = startIndex; i < lines.length; i++) {
      final cols = _splitCsvLine(lines[i]);
      if (cols.length < 3) continue;
      final date = DateTime.tryParse(cols[0].trim()) ?? DateTime.now().toUtc();
      final payee = cols[1].trim().isEmpty ? 'Imported Entry' : cols[1].trim();
      final paise = MoneyFormat.parseRupeesToPaise(cols[2]);
      if (paise == null || paise <= 0) continue;

      final flowRaw = cols.length > 3 ? cols[3].trim().toUpperCase() : 'SPEND';
      final flow = FlowType.fromStorage(flowRaw);
      final category = cols.length > 4 && cols[4].trim().isNotEmpty
          ? cols[4].trim()
          : inferCategory(payee: payee, body: '', flow: flow);
      final method = cols.length > 5
          ? PaymentMethod.fromStorage(cols[5].trim().toUpperCase())
          : PaymentMethod.upi;
      final accountHint = cols.length > 6 ? cols[6].trim() : '';
      final note = cols.length > 7 ? cols[7].trim() : '';

      final account = knownAccounts.firstWhere(
        (a) =>
            a.id == accountHint ||
            a.last4 == accountHint ||
            a.name.toLowerCase() == accountHint.toLowerCase(),
        orElse: () => knownAccounts.isNotEmpty
            ? knownAccounts.first
            : const AccountRecord(
                id: 'acct_default_bank',
                name: 'Primary Bank',
                institution: 'Bank',
                last4: '0000',
                kind: AccountKind.bank,
              ),
      );

      final fp = computeFingerprint(
        sender: 'csv',
        body: '${date.toIso8601String()}|$payee|$paise|$flowRaw',
        receivedAt: date,
      );
      final archive = SourceArchiveRecord(
        id: 'arch_csv_${i}_$fp'.substring(0, 24),
        sourceType: 'csv',
        sender: 'CSV Import',
        body: lines[i],
        receivedAt: date,
        fingerprint: fp,
      );
      final txn = FinancialTransaction(
        id: 'txn_csv_${i}_${fp.substring(0, 10)}',
        fingerprint: fp,
        accountId: account.id,
        flow: flow,
        amountPaise: paise,
        isDebit: flow != FlowType.income,
        paymentMethod: method,
        category: category,
        payee: payee,
        note: note,
        effectiveAt: date,
        sourceRecordId: archive.id,
      );
      results.add(ParsedSmsResult(archive: archive, transaction: txn));
    }

    return results;
  }

  /// Parses XML SMS Backup & Restore (`<sms .../>`) or `<transaction .../>` documents.
  static List<ParsedSmsResult> parseXml({
    required String xmlText,
    required List<AccountRecord> knownAccounts,
  }) {
    final doc = XmlDocument.parse(xmlText);
    final results = <ParsedSmsResult>[];
    var idx = 0;

    for (final smsEl in doc.findAllElements('sms')) {
      final address = smsEl.getAttribute('address') ?? 'BANK-SMS';
      final body = smsEl.getAttribute('body') ?? '';
      final millisStr = smsEl.getAttribute('date');
      final millis = int.tryParse(millisStr ?? '');
      final dt = millis != null
          ? DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true)
          : DateTime.now().toUtc();
      if (body.trim().isEmpty) continue;
      results.add(
        parseSms(
          id: 'xml_${idx++}',
          sender: address,
          body: body,
          receivedAt: dt,
          knownAccounts: knownAccounts,
        ),
      );
    }
    return results;
  }

  static AccountRecord? _matchAccount(
    String? last4,
    String body,
    List<AccountRecord> accounts,
  ) {
    if (accounts.isEmpty) return null;
    if (last4 != null) {
      for (final a in accounts) {
        if (a.last4 == last4) return a;
      }
    }
    final lower = body.toLowerCase();
    for (final a in accounts) {
      if (lower.contains(a.institution.toLowerCase())) return a;
    }
    final isCard = lower.contains('credit card') || lower.contains('card ending');
    for (final a in accounts) {
      if (isCard && a.kind == AccountKind.creditCard) return a;
      if (!isCard && a.kind == AccountKind.bank) return a;
    }
    return accounts.first;
  }

  static String _extractPayee(String body, String fallbackSender) {
    final match = _payeeRegex.firstMatch(body);
    if (match != null) {
      final candidate = match.group(1)!.trim();
      if (candidate.isNotEmpty) return _titleCase(candidate);
    }
    return fallbackSender.replaceAll(RegExp(r'^[A-Z]{2}-'), '');
  }

  static String _titleCase(String input) {
    return input
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join(' ');
  }

  static String inferCategory({
    required String payee,
    required String body,
    required FlowType flow,
  }) {
    if (flow == FlowType.income) return 'Income';
    if (flow == FlowType.transfer) return 'Transfers';
    if (flow == FlowType.repayment) return 'Card Repayments';

    final text = '${payee.toLowerCase()} ${body.toLowerCase()}';
    if (text.contains('swiggy') ||
        text.contains('zomato') ||
        text.contains('cafe') ||
        text.contains('restaurant')) {
      return 'Food & Dining';
    }
    if (text.contains('blinkit') ||
        text.contains('zepto') ||
        text.contains('bigbasket') ||
        text.contains('dmart') ||
        text.contains('grocery')) {
      return 'Groceries';
    }
    if (text.contains('uber') ||
        text.contains('ola') ||
        text.contains('metro') ||
        text.contains('irctc') ||
        text.contains('fuel')) {
      return 'Transport';
    }
    if (text.contains('electricity') ||
        text.contains('airtel') ||
        text.contains('jio') ||
        text.contains('broadband') ||
        text.contains('gas')) {
      return 'Bills & Utilities';
    }
    if (text.contains('amazon') ||
        text.contains('flipkart') ||
        text.contains('myntra')) {
      return 'Shopping';
    }
    if (text.contains('pharmacy') ||
        text.contains('apollo') ||
        text.contains('hospital')) {
      return 'Health';
    }
    return 'General Spend';
  }

  static List<String> _splitCsvLine(String line) {
    final fields = <String>[];
    final current = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (ch == ',' && !inQuotes) {
        fields.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    fields.add(current.toString());
    return fields;
  }
}
