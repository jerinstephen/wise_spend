import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:xml/xml.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../core/time_utils.dart';
import '../../core/money.dart';
import '../models/financial_models.dart';

class ParsedSmsResult {
  const ParsedSmsResult({
    required this.archive,
    this.transaction,
    this.balanceObservation,
    this.discoveredAccount,
    this.discoveredStatement,
    this.discoveredReminder,
  });

  final SourceArchiveRecord archive;
  final FinancialTransaction? transaction;
  final BalanceObservation? balanceObservation;
  final AccountRecord? discoveredAccount;
  final CardStatement? discoveredStatement;
  final CommitmentItem? discoveredReminder;
}

/// Pure Dart parser for Indian bank/UPI/card SMS, CSV rows, and XML backups.
class SmsTransactionParser {
  const SmsTransactionParser._();

  static const List<String> recognizedBanks = [
    'HDFC',
    'KOTAK',
    'SBI',
    'ICICI',
    'AXIS',
  ];

  static final RegExp _amountRegex = RegExp(
    r'(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _hdfcDailyBalRegex = RegExp(
    r'available\s*bal(?:ance)?\b.*?\bas\s+on\b.*?(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _hdfcDailyBalAltRegex = RegExp(
    r'available\s*bal(?:ance)?\b[^0-9]*(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?).*?\bas\s+on\b',
    caseSensitive: false,
  );
  static final RegExp _avlBalRegex = RegExp(
    r'(?:avl\.?\s*bal(?:ance)?|available\s*bal(?:ance)?|bal(?:ance)?(?:\s*is)?)\s*[:\-]?\s*(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _avlLimitRegex = RegExp(
    r'(?:avl\.?\s*(?:cr\.?\s*)?limit|available\s*(?:credit\s*)?(?:limit|balance))\s*[:\-]?\s*(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _reportedOutstandingRegex = RegExp(
    r'(?:total|current)\s*(?:card\s*)?outstanding\b[^.\n]*?(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _statementAmountRegex = RegExp(
    r'(?:statement\s*(?:amount|balance|due)|bill\s*(?:amount|due)|total\s*(?:amount\s*)?due)\b[^.\n]*?(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _minDueRegex = RegExp(
    r'(?:min(?:imum)?\s*(?:amount\s*)?due)\s*(?:is)?\s*[:\-]?\s*(?:rs\.?|inr|₹)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _bankAcctLast4Regex = RegExp(
    r'(?:\b(?:a/c|acct|account|sb\s*a/c|ca\s*a/c)\b)\s*(?:no\.?|ending(?:\s+with)?|with)?\s*[xX\*]*([0-9]{4})\b',
    caseSensitive: false,
  );
  static final RegExp _cardLast4Regex = RegExp(
    r'(?:\b(?:credit\s*card|card)\b)\s*(?:no\.?|ending(?:\s+with)?|with)?\s*[xX\*]*([0-9]{4})\b',
    caseSensitive: false,
  );
  static final _isoPosting = RegExp(
    r'\bon\s+(\d{4})-(\d\d)-(\d\d)[: T](\d\d):(\d\d):(\d\d)',
    caseSensitive: false,
  );
  static final _billOffer = RegExp(
    r'\bbill\s+of\s+(?:rs\.?|inr|₹)\s*([\d,]+(?:\.\d{1,2})?)\s+can be paid in parts',
    caseSensitive: false,
  );

  static final RegExp _genericXxLast4Regex = RegExp(
    r'\b[xX\*]{2,}([0-9]{4})\b',
    caseSensitive: false,
  );
  static final RegExp _refRegex = RegExp(
    r'(?:\b(?:utr|rrn|ref(?:\.|erence)?(?:\s*no\.?)?|txn\s*(?:id|no\.?))\b)\s*[:#\-]?\s*([A-Z0-9]{6,24})',
    caseSensitive: false,
  );
  static final RegExp _effectiveDateRegex = RegExp(
    r'(?:\bas\s+on\b|\bon\b|\bdated\b)\s+(?:yesterday\s*:?\s*)?([0-9]{1,2})[\-/]([0-9]{1,2}|[A-Za-z]{3})[\-/]([0-9]{2,4})',
    caseSensitive: false,
  );
  static final RegExp _payeeRegex = RegExp(
    r'(?:\bat\b|\bto\b|\btowards\b|\binfo\b[:\-]?)\s+([A-Za-z0-9@._&\-\s]{2,36}?)(?=\s+(?:on|via|ref|utr|rrn|upi|avl|bal|not|if)\b|[.,](?:\s|$)|$)',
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

  /// Detects one of the five recognized banks (`HDFC`, `KOTAK`, `SBI`, `ICICI`, `AXIS`).
  static String? detectRecognizedBank(String sender, String body) {
    final haystack = '${sender.toUpperCase()} ${body.toUpperCase()}';
    if (haystack.contains('HDFC')) return 'HDFC';
    if (haystack.contains('KOTAK')) return 'KOTAK';
    if (haystack.contains('SBI') || haystack.contains('STATE BANK')) return 'SBI';
    if (haystack.contains('ICICI')) return 'ICICI';
    if (haystack.contains('AXIS')) return 'AXIS';
    return null;
  }

  static bool isIgnoredMessage(String body) {
    final lower = body.toLowerCase();
    // Ignore OTPs
    if (RegExp(r'\botp\b').hasMatch(lower) ||
        lower.contains('one time password') ||
        lower.contains('verification code')) {
      return true;
    }
    // Ignore toll / FASTag alerts
    if (lower.contains('fastag') ||
        lower.contains('nhai') ||
        RegExp(r'\btoll\b').hasMatch(lower)) {
      return true;
    }
    // Ignore expected / future credit notices
    if (lower.contains('will be credited') ||
        lower.contains('expected to be credited') ||
        lower.contains('likely to be credited') ||
        lower.contains('expected credit') ||
        lower.contains('expected refund')) {
      return true;
    }
    return false;
  }

  static DateTime parseEffectiveDate(String body, DateTime fallback) {
    final iso = _isoPosting.firstMatch(body);
    if (iso != null) {
      final parts = [for (var i = 1; i <= 6; i++) int.parse(iso.group(i)!)];
      final date = tz.TZDateTime(WorkbenchTime.istLocation(), parts[0], parts[1],
          parts[2], parts[3], parts[4], parts[5]);
      if (date.month != parts[1] || date.day != parts[2] ||
          date.hour != parts[3] || date.minute != parts[4] ||
          date.second != parts[5] || date.isAfter(fallback)) {
        return fallback;
      }
      return date.toUtc();
    }
    final match = _effectiveDateRegex.firstMatch(body);
    if (match == null) return fallback;
    final day = int.tryParse(match.group(1)!);
    final monthRaw = match.group(2)!;
    var year = int.tryParse(match.group(3)!);
    if (day == null || year == null) return fallback;
    if (year < 100) year += 2000;

    int? month = int.tryParse(monthRaw);
    if (month == null) {
      const monthMap = {
        'jan': 1,
        'feb': 2,
        'mar': 3,
        'apr': 4,
        'may': 5,
        'jun': 6,
        'jul': 7,
        'aug': 8,
        'sep': 9,
        'oct': 10,
        'nov': 11,
        'dec': 12,
      };
      month = monthMap[monthRaw.toLowerCase()];
    }
    if (month == null || month < 1 || month > 12 || day < 1 || day > 31) {
      return fallback;
    }
    // The bank provides a calendar date in India, not a UTC timestamp.
    final receipt = WorkbenchTime.toLocal(fallback, WorkbenchTime.istLocation());
    final candidate = tz.TZDateTime(
      receipt.location, year, month, day, receipt.hour, receipt.minute,
      receipt.second, receipt.millisecond, receipt.microsecond,
    );
    if (candidate.day != day || candidate.isAfter(receipt)) return fallback;
    return candidate.toUtc();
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

    final bank = detectRecognizedBank(sender, body);
    if (bank == null || isIgnoredMessage(body)) {
      return ParsedSmsResult(archive: archive);
    }

    final lower = body.toLowerCase();
    final effectiveAt = parseEffectiveDate(body, receivedAt);
    final referenceNumber = _refRegex.firstMatch(body)?.group(1)?.toUpperCase();

    if (lower.contains('request for cashback') && lower.contains('under process')) {
      return ParsedSmsResult(archive: archive);
    }
    final isDebitCardOnly =
        lower.contains('debit card') && !lower.contains('credit card');
    final isCreditCardText = !isDebitCardOnly &&
        (lower.contains('credit card') ||
            (bank == 'HDFC' && _cardLast4Regex.hasMatch(body) &&
                (lower.contains('block cc') ||
                    (lower.contains('payment of') && lower.contains('credited to your card')))) ||
            lower.contains('cc ending') ||
            lower.contains('available credit') ||
            lower.contains('avl cr limit') ||
            lower.contains('total outstanding') ||
            lower.contains('current outstanding') ||
            lower.contains('statement amount') ||
            lower.contains('total amount due') ||
            lower.contains('total due'));

    // Extract bank account last4 strictly avoiding card/loan numbers
    var bankLast4 = _bankAcctLast4Regex.firstMatch(body)?.group(1);
    final cardLast4 = _cardLast4Regex.firstMatch(body)?.group(1) ??
        (isCreditCardText ? _genericXxLast4Regex.firstMatch(body)?.group(1) : null);

    if (bankLast4 == null && !isCreditCardText && !lower.contains('loan')) {
      bankLast4 = _genericXxLast4Regex.firstMatch(body)?.group(1);
    }

    final relevantLast4 = isCreditCardText ? cardLast4 : bankLast4;
    final matchedAccount = _matchAccount(
      last4: relevantLast4,
      bank: bank,
      isCreditCard: isCreditCardText,
      accounts: knownAccounts,
    );

    // Balance & Credit Card Limit / Outstanding extraction
    int? bankBalPaise;
    var balanceAt = effectiveAt;
    if (!isCreditCardText || bankLast4 != null) {
      final hdfcDailyMatch = _hdfcDailyBalRegex.firstMatch(body) ??
          _hdfcDailyBalAltRegex.firstMatch(body);
      final avlBalMatch = hdfcDailyMatch ??
          (!lower.contains('available credit') ? _avlBalRegex.firstMatch(body) : null);
      if (avlBalMatch != null && !lower.contains('credit limit')) {
        bankBalPaise = MoneyFormat.parseRupeesToPaise(avlBalMatch.group(1)!);
        if (hdfcDailyMatch != null && bank == 'HDFC') {
          final zone = WorkbenchTime.istLocation();
          final day = WorkbenchTime.toLocal(effectiveAt, zone);
          final nextDay = tz.TZDateTime(zone, day.year, day.month, day.day + 1);
          if (!nextDay.isAfter(receivedAt)) {
            // A historical daily report already includes all that day's postings.
            balanceAt = nextDay.subtract(const Duration(seconds: 1)).toUtc();
          } else if (RegExp(r'\bas\s+on\s+yesterday\b').hasMatch(lower)) {
            balanceAt = WorkbenchTime.startOfDay(day)
                .subtract(const Duration(seconds: 1)).toUtc();
          }
        }
      }
    }

    final avlLimitMatch = _avlLimitRegex.firstMatch(body);
    final availCreditPaise = avlLimitMatch != null
        ? MoneyFormat.parseRupeesToPaise(avlLimitMatch.group(1)!)
        : null;

    final outMatch = _reportedOutstandingRegex.firstMatch(body);
    final reportedOutstandingPaise = outMatch != null
        ? MoneyFormat.parseRupeesToPaise(outMatch.group(1)!)
        : null;

    final billOffer = bank == 'HDFC' ? _billOffer.firstMatch(body) : null;
    final stmtMatch = billOffer ?? _statementAmountRegex.firstMatch(body);
    final stmtAmountPaise = stmtMatch != null
        ? MoneyFormat.parseRupeesToPaise(stmtMatch.group(1)!)
        : null;
    final minDueMatch = _minDueRegex.firstMatch(body);
    final minDuePaise = minDueMatch != null
        ? (MoneyFormat.parseRupeesToPaise(minDueMatch.group(1)!) ?? 0)
        : 0;
    final isEmiOffer = billOffer != null || lower.contains('emi') ||
        lower.contains('split pay') ||
        lower.contains('convert to emi');

    // Primary transaction action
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

    final amountMatch = _amountRegex.firstMatch(body);
    final amountPaise = amountMatch != null
        ? MoneyFormat.parseRupeesToPaise(amountMatch.group(1)!)
        : null;

    final hasTxnSignal =
        (amountPaise != null && amountPaise > 0) && (isDebit || isCredit);
    final hasAnySignal = bankBalPaise != null ||
        availCreditPaise != null ||
        reportedOutstandingPaise != null ||
        stmtAmountPaise != null ||
        hasTxnSignal;

    AccountRecord? discoveredAccount;
    AccountRecord? targetAccount = matchedAccount;
    if (targetAccount == null && hasAnySignal) {
      final acctLast4 = relevantLast4 ?? '0000';
      final kind =
          isCreditCardText ? AccountKind.creditCard : AccountKind.bank;
      discoveredAccount = AccountRecord(
        id: isCreditCardText
            ? 'acct_card_${bank.toLowerCase()}_$acctLast4'
            : 'acct_bank_${bank.toLowerCase()}_$acctLast4',
        name: '$bank ${isCreditCardText ? 'Card' : 'Bank'}',
        institution: bank,
        last4: acctLast4,
        kind: kind,
        statementCloseDay: isCreditCardText ? 0 : 19,
      );
      targetAccount = discoveredAccount;
    }

    // Build BalanceObservation:
    // - Bank balance observation ONLY if non-card message or bank account last4 present
    // - Card observation if available credit or reported outstanding present
    BalanceObservation? obs;
    final shouldEmitBankObs =
        bankBalPaise != null && (!isCreditCardText || bankLast4 != null);
    final shouldEmitCardObs =
        isCreditCardText &&
        (availCreditPaise != null || reportedOutstandingPaise != null);

    if ((shouldEmitBankObs || shouldEmitCardObs) && targetAccount != null) {
      obs = BalanceObservation(
        id: 'obs_$id',
        accountId: targetAccount.id,
        observedAt: balanceAt,
        balancePaise: shouldEmitBankObs ? bankBalPaise : 0,
        availableCreditPaise: availCreditPaise,
        reportedOutstandingPaise: reportedOutstandingPaise,
        sourceId: archive.id,
        isValid: true,
      );
    }

    CardStatement? discoveredStatement;
    if (isCreditCardText &&
        stmtAmountPaise != null &&
        targetAccount != null) {
      var close = effectiveAt;
      if (billOffer != null) {
        // The offer quotes the previous bill. Its delivery date is not the close.
        final local = WorkbenchTime.toLocal(receivedAt, WorkbenchTime.istLocation());
        final window = WorkbenchTime.statementCycleFor(
          asOf: local,
          configuredCloseDay: targetAccount.statementCloseDay > 0
              ? targetAccount.statementCloseDay : 19,
        );
        close = window.cycleStart.subtract(const Duration(seconds: 1)).toUtc();
      }
      discoveredStatement = CardStatement(
        id: 'stmt_${targetAccount.id}_${effectiveAt.millisecondsSinceEpoch}',
        cardAccountId: targetAccount.id,
        cycleStart: close.subtract(const Duration(days: 30)),
        cycleClose: close,
        dueDate: close.add(const Duration(days: 18)),
        statementBalancePaise: stmtAmountPaise,
        minimumDuePaise: minDuePaise,
        isEmiOffer: isEmiOffer,
      );
    }

    // Don't fabricate a spend/income transaction from statement/limit/outstanding alerts,
    // EMI conversion offers, or upcoming EMI/AutoPay reminders.
    final isEmiConvertOffer = lower.contains('convert to emi') ||
        lower.contains('convert your purchase') ||
        lower.contains('split pay') ||
        lower.contains('emi offer');
    if (isEmiConvertOffer && !lower.contains('debited')) {
      return ParsedSmsResult(
        archive: archive,
        balanceObservation: obs,
        discoveredAccount: discoveredAccount,
        discoveredStatement: discoveredStatement,
      );
    }

    final isUpcomingAutoPay = (lower.contains('autopay') ||
            lower.contains('e-mandate') ||
            lower.contains('standing instruction')) &&
        (lower.contains('scheduled') ||
            lower.contains('upcoming') ||
            lower.contains('will be debited') ||
            lower.contains('due on'));
    final isEmiDueReminder = lower.contains('emi') &&
        (lower.contains('due') ||
            lower.contains('reminder') ||
            lower.contains('upcoming') ||
            lower.contains('payable')) &&
        !lower.contains('debited') &&
        !lower.contains('paid');

    if ((isUpcomingAutoPay || isEmiDueReminder) &&
        amountPaise != null &&
        amountPaise > 0) {
      final reminder = CommitmentItem(
        id: 'rem_sms_${fp.substring(0, 12)}',
        title: _extractPayee(body, sender),
        amountPaise: amountPaise,
        dueAt: effectiveAt,
        category: isEmiDueReminder ? 'Loan & EMI' : 'Utilities',
        accountId: targetAccount?.id,
        isIncluded: true,
        isReminderOnly: false,
        isEstimate: true,
        frequency: CommitmentFrequency.monthly,
      );
      return ParsedSmsResult(
        archive: archive,
        balanceObservation: obs,
        discoveredAccount: discoveredAccount,
        discoveredStatement: discoveredStatement,
        discoveredReminder: reminder,
      );
    }

    final isStatementOrLimitNoticeOnly = (stmtAmountPaise != null ||
            reportedOutstandingPaise != null ||
            availCreditPaise != null) &&
        !lower.contains('spent') &&
        !lower.contains('debited') &&
        !lower.contains('credited') &&
        !lower.contains('refund') &&
        !lower.contains('received') &&
        !lower.contains('payment received');

    if (billOffer != null || !hasTxnSignal || isStatementOrLimitNoticeOnly) {
      return ParsedSmsResult(
        archive: archive,
        balanceObservation: obs,
        discoveredAccount: discoveredAccount,
        discoveredStatement: discoveredStatement,
      );
    }

    final resolvedCard = isCreditCardText ||
        targetAccount?.kind == AccountKind.creditCard;
    final isUpiText =
        lower.contains('upi') || lower.contains('vpa') || lower.contains('@');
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

    final isCardRepayment = (isDebit &&
            (lower.contains('card bill') ||
                lower.contains('credit card payment') ||
                lower.contains('cc payment'))) ||
        (resolvedCard &&
            isCredit &&
            (lower.contains('payment') || lower.contains('received towards')));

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
      isDebit: isCardRepayment ? !resolvedCard : isDebit,
      paymentMethod: method,
      isCardFundedUpi: isCardFundedUpi,
      category: category,
      payee: payee,
      effectiveAt: effectiveAt,
      sourceRecordId: archive.id,
      referenceNumber: referenceNumber,
    );

    return ParsedSmsResult(
      archive: archive,
      transaction: txn,
      balanceObservation: obs,
      discoveredAccount: discoveredAccount,
      discoveredStatement: discoveredStatement,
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

  /// Parses XML SMS Backup & Restore (`<sms .../>`) documents.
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

  static AccountRecord? _matchAccount({
    required String? last4,
    required String bank,
    required bool isCreditCard,
    required List<AccountRecord> accounts,
  }) {
    final targetKind = isCreditCard ? AccountKind.creditCard : AccountKind.bank;
    if (accounts.isEmpty) return null;

    if (last4 != null) {
      for (final a in accounts) {
        if (a.kind == targetKind &&
            a.last4 == last4 &&
            a.institution.toUpperCase().contains(bank)) {
          return a;
        }
      }
      for (final a in accounts) {
        if (a.kind == targetKind && a.last4 == last4) return a;
      }
      return null;
    }

    for (final a in accounts) {
      if (a.kind == targetKind && a.institution.toUpperCase().contains(bank)) {
        return a;
      }
    }
    return null;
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
