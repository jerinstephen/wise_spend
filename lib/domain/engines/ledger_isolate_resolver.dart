import 'dart:async';
import 'dart:isolate';
import '../../core/time_utils.dart';
import '../engines/bank_balances.dart';
import '../engines/card_accounts.dart';
import '../engines/card_billing_summary.dart';
import '../engines/category_batch_planner.dart';
import '../engines/commitment_engine.dart';
import '../engines/spending_ledger.dart';
import '../engines/vendor_intelligence.dart';
import '../models/financial_models.dart';
import '../parsers/sms_transaction_parser.dart';

class LedgerResolutionRequest {
  const LedgerResolutionRequest({
    required this.accounts,
    required this.observations,
    required this.transactions,
    required this.statements,
    required this.commitments,
    required this.payeeRules,
    required this.asOfUtc,
    required this.timeZoneName,
    required this.weeklyLimitPaise,
    required this.weeklyCategories,
    required this.insightsYear,
    required this.insightsMonth,
    required this.revision,
    this.savingsToProtectPaise = 0,
    this.nextPaydayUtc,
    this.monthlySalaryPaise,
    this.vendors = const [],
  });

  final List<AccountRecord> accounts;
  final List<BalanceObservation> observations;
  final List<FinancialTransaction> transactions;
  final List<CardStatement> statements;
  final List<CommitmentItem> commitments;
  final List<PayeeRule> payeeRules;
  final DateTime asOfUtc;
  final String timeZoneName;
  final int weeklyLimitPaise;
  final Set<String> weeklyCategories;
  final int insightsYear;
  final int insightsMonth;
  final int revision;
  final int savingsToProtectPaise;
  final DateTime? nextPaydayUtc;
  final int? monthlySalaryPaise;
  final List<VendorEntry> vendors;
}

class TransferSuggestion {
  const TransferSuggestion({
    required this.debitTransactionId,
    required this.creditTransactionId,
    required this.amountPaise,
  });

  final String debitTransactionId;
  final String creditTransactionId;
  final int amountPaise;
}

class LedgerResolutionSnapshot {
  const LedgerResolutionSnapshot({
    required this.revision,
    required this.resolvedTransactions,
    required this.transferSuggestions,
    required this.monthlySpendPaise,
    required this.todayBreakdown,
    required this.categoryBreakdown,
    required this.top10Spends,
    required this.bankBalanceResult,
    required this.cardSnapshots,
    required this.cardDetails,
    this.hiddenCards = const [],
    this.hiddenBanks = const [],
    required this.commitmentEvaluation,
    required this.weeklyAllowance,
    this.unlabelledGroups = const [],
    this.monthlyLabelProgress = const MonthlyLabelProgress(
      totalSpendPaise: 0,
      labelledPaise: 0,
      unlabelledPaise: 0,
      labelledPercent: 100,
      unlabelledPercent: 0,
    ),
    this.dailyPaceSummary,
    this.recurringForecasts = const [],
  });

  final int revision;
  final List<FinancialTransaction> resolvedTransactions;
  final List<TransferSuggestion> transferSuggestions;
  final int monthlySpendPaise;
  final TodayWidgetSpendBreakdown todayBreakdown;
  final Map<String, int> categoryBreakdown;
  final List<TopSpendRow> top10Spends;
  final BankBalanceResult bankBalanceResult;
  final List<CardAccountSnapshot> cardSnapshots;
  final List<CardBillingDetail> cardDetails;
  final List<AccountRecord> hiddenCards;
  final List<AccountRecord> hiddenBanks;
  final CommitmentEvaluation commitmentEvaluation;
  final WeeklyAllowanceStatus weeklyAllowance;
  final List<UnlabelledPayeeGroup> unlabelledGroups;
  final MonthlyLabelProgress monthlyLabelProgress;
  final DailyPaceSummary? dailyPaceSummary;
  final List<RecurringBillForecast> recurringForecasts;
}

class SmsBatchParseRequest {
  const SmsBatchParseRequest({
    required this.rawMessages,
    required this.accounts,
  });

  final List<Map<String, dynamic>> rawMessages;
  final List<AccountRecord> accounts;
}

/// Executes deduplication (fingerprint + UTR/RRN), 48-hour card repayment linking,
/// payee rules, transfer suggestions, and all pure Dart domain engines using a single
/// persistent background worker [Isolate] (with an inline fast path for small batches).
class LedgerIsolateResolver {
  const LedgerIsolateResolver._();

  static const int _isolateThreshold = 250;

  static Isolate? _workerIsolate;
  static SendPort? _workerSendPort;
  static ReceivePort? _responsePort;
  static ReceivePort? _exitPort;
  static ReceivePort? _errorPort;
  static Future<SendPort>? _spawningWorker;
  static int _nextTaskId = 0;
  static final Map<int, Completer<Object?>> _pendingTasks = {};

  static Future<LedgerResolutionSnapshot> resolveInBackground(
    LedgerResolutionRequest request,
  ) async {
    if (request.transactions.length <= _isolateThreshold &&
        request.observations.length <= _isolateThreshold) {
      return resolveSync(request);
    }
    try {
      final result = await _dispatchToWorker(request);
      return result as LedgerResolutionSnapshot;
    } catch (_) {
      return resolveSync(request);
    }
  }

  static Future<List<ParsedSmsResult>> parseSmsBatchInBackground(
    List<Map<String, dynamic>> rawMessages,
    List<AccountRecord> accounts,
  ) async {
    if (rawMessages.length <= _isolateThreshold) {
      return parseSmsBatchSync(rawMessages, accounts);
    }
    try {
      final result = await _dispatchToWorker(
        SmsBatchParseRequest(rawMessages: rawMessages, accounts: accounts),
      );
      return result as List<ParsedSmsResult>;
    } catch (_) {
      return parseSmsBatchSync(rawMessages, accounts);
    }
  }

  static List<ParsedSmsResult> parseSmsBatchSync(
    List<Map<String, dynamic>> rawMessages,
    List<AccountRecord> accounts,
  ) {
    return rawMessages.asMap().entries.map((entry) {
      final msg = entry.value;
      final millis = (msg['date'] as num?)?.toInt() ?? 0;
      return SmsTransactionParser.parseSms(
        id: 'inbox_${entry.key}_$millis',
        sender: (msg['address'] ?? 'BANK').toString(),
        body: (msg['body'] ?? '').toString(),
        receivedAt: DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
        knownAccounts: accounts,
      );
    }).toList(growable: false);
  }

  static Future<Object?> _dispatchToWorker(Object payload) async {
    final sendPort = await _ensureWorker();
    final responsePort = _responsePort;
    if (responsePort == null) {
      throw StateError('Worker response port unavailable');
    }
    final taskId = _nextTaskId++;
    final completer = Completer<Object?>();
    _pendingTasks[taskId] = completer;
    sendPort.send(<Object?>[taskId, responsePort.sendPort, payload]);
    return completer.future;
  }

  static Future<SendPort> _ensureWorker() {
    final existing = _workerSendPort;
    if (existing != null) return Future.value(existing);
    return _spawningWorker ??= _spawnWorker();
  }

  static Future<SendPort> _spawnWorker() async {
    final initPort = ReceivePort();
    final responsePort = ReceivePort();
    final exitPort = ReceivePort();
    final errorPort = ReceivePort();
    final initCompleter = Completer<SendPort>();

    late final StreamSubscription<dynamic> initSub;
    initSub = initPort.listen((msg) {
      if (msg is SendPort && !initCompleter.isCompleted) {
        _workerSendPort = msg;
        initCompleter.complete(msg);
        initSub.cancel();
        initPort.close();
      }
    });

    responsePort.listen((msg) {
      if (msg is List<Object?> && msg.length == 3) {
        final id = msg[0] as int;
        final ok = msg[1] as bool;
        final payload = msg[2];
        final completer = _pendingTasks.remove(id);
        if (completer != null && !completer.isCompleted) {
          if (ok) {
            completer.complete(payload);
          } else {
            completer.completeError(
              StateError(payload?.toString() ?? 'Worker Isolate Error'),
            );
          }
        }
      }
    });

    exitPort.listen((_) => _resetWorker('Worker isolate exited'));
    errorPort.listen((err) => _resetWorker('Worker isolate error: $err'));

    try {
      final isolate = await Isolate.spawn<SendPort>(
        _workerEntryPoint,
        initPort.sendPort,
        onExit: exitPort.sendPort,
        onError: errorPort.sendPort,
        debugName: 'SmsWorkbenchWorker',
      );
      _workerIsolate = isolate;
      _responsePort = responsePort;
      _exitPort = exitPort;
      _errorPort = errorPort;
      return await initCompleter.future;
    } catch (e, st) {
      await initSub.cancel();
      initPort.close();
      responsePort.close();
      exitPort.close();
      errorPort.close();
      _spawningWorker = null;
      if (!initCompleter.isCompleted) {
        initCompleter.completeError(e, st);
      }
      rethrow;
    }
  }

  static void _resetWorker(String reason) {
    _workerSendPort = null;
    _spawningWorker = null;
    _workerIsolate = null;
    _responsePort?.close();
    _responsePort = null;
    _exitPort?.close();
    _exitPort = null;
    _errorPort?.close();
    _errorPort = null;
    final pending = List<Completer<Object?>>.from(_pendingTasks.values);
    _pendingTasks.clear();
    for (final c in pending) {
      if (!c.isCompleted) {
        c.completeError(StateError(reason));
      }
    }
  }

  static void disposeWorker() {
    _workerIsolate?.kill(priority: Isolate.immediate);
    _resetWorker('Worker isolate disposed');
  }

  @pragma('vm:entry-point')
  static void _workerEntryPoint(SendPort initReplyPort) {
    WorkbenchTime.ensureInitialized();
    final commandPort = ReceivePort();
    initReplyPort.send(commandPort.sendPort);

    commandPort.listen((message) {
      if (message is! List<Object?> || message.length != 3) return;
      final taskId = message[0] as int;
      final replyPort = message[1] as SendPort;
      final payload = message[2];
      try {
        if (payload is LedgerResolutionRequest) {
          final result = resolveSync(payload);
          replyPort.send(<Object?>[taskId, true, result]);
        } else if (payload is SmsBatchParseRequest) {
          final result =
              parseSmsBatchSync(payload.rawMessages, payload.accounts);
          replyPort.send(<Object?>[taskId, true, result]);
        } else {
          replyPort.send(<Object?>[
            taskId,
            false,
            'Unsupported worker payload: ${payload.runtimeType}',
          ]);
        }
      } catch (e) {
        replyPort.send(<Object?>[taskId, false, e.toString()]);
      }
    });
  }

  static LedgerResolutionSnapshot resolveSync(LedgerResolutionRequest request) {
    final location = WorkbenchTime.resolveLocation(request.timeZoneName);
    final asOf = WorkbenchTime.toLocal(request.asOfUtc, location);

    // 1. Deduplicate by fingerprint & reference/UTR/RRN + amount, then apply payee rules.
    final seenFingerprints = <String, String>{};
    final seenRefs = <String, String>{};
    final resolved = <FinancialTransaction>[];

    final sortedRaw = [...request.transactions]
      ..sort((a, b) => a.effectiveAt.compareTo(b.effectiveAt));

    final vendorMap = <String, VendorEntry>{
      for (final v in request.vendors) v.aliasKey: v,
    };

    for (final raw in sortedRaw) {
      var txn = raw;
      final primaryIdByFp = seenFingerprints[txn.fingerprint];
      final refKey = txn.referenceNumber != null && txn.referenceNumber!.isNotEmpty
          ? '${txn.accountId}|${txn.referenceNumber}|${txn.amountPaise}|${txn.isDebit}'
          : null;
      final primaryIdByRef = refKey != null ? seenRefs[refKey] : null;
      final duplicateOf = primaryIdByFp ?? primaryIdByRef;

      if (duplicateOf != null && duplicateOf != txn.id && !txn.isDuplicate) {
        txn = txn.copyWith(isDuplicate: true, duplicateOfId: duplicateOf);
      } else if (!txn.isDuplicate) {
        seenFingerprints.putIfAbsent(txn.fingerprint, () => txn.id);
        if (refKey != null) {
          seenRefs.putIfAbsent(refKey, () => txn.id);
        }
      }

      // Normalize & auto-classify known offline vendors when user hasn't explicitly edited.
      if (!txn.hasExplicitUserChoice) {
        txn = VendorIntelligence.normalizeTransaction(txn, vendorMap);
        for (final rule in request.payeeRules) {
          if (txn.payee
              .toLowerCase()
              .contains(rule.payeePattern.toLowerCase())) {
            txn = txn.copyWith(category: rule.category, flow: rule.flow);
            break;
          }
        }
      }
      resolved.add(txn);
    }

    // 2. Link card repayments against same-amount bank debits within a 48h window
    // so bank balance never double-counts a linked card repayment.
    final accountById = {for (final a in request.accounts) a.id: a};
    _pairPaymentAlerts(resolved, accountById);
    _linkCardRepayments48h(resolved, accountById);

    // 3. Detect prepared transfer suggestions (matching debit/credit across accounts within 48h).
    final suggestions = _detectTransferSuggestions(resolved);

    // 4. Run pure Dart financial engines.
    final monthStart =
        WorkbenchTime.startOfMonth(location, asOf.year, asOf.month);
    final monthEnd =
        WorkbenchTime.nextMonthStart(location, asOf.year, asOf.month);

    final monthlySpendPaise = SpendingLedger.totalPersonalSpendPaise(
      resolved,
      location: location,
      startInclusive: monthStart,
      endExclusive: monthEnd,
    );

    final todayBreakdown =
        SpendingLedger.widgetTodayCardAndUpi(resolved, now: asOf);

    final categoryBreakdown = SpendingLedger.spendByCategory(
      resolved,
      location: location,
      startInclusive: monthStart,
      endExclusive: monthEnd,
    );

    final top10Spends = SpendingLedger.top10Spends(
      resolved,
      year: request.insightsYear,
      month: request.insightsMonth,
      location: location,
    );

    final bankBalanceResult = BankBalances.compute(
      accounts: request.accounts,
      observations: request.observations,
      transactions: resolved,
      location: location,
    );

    final cardSnapshots = CardAccounts.evaluateCards(
      accounts: request.accounts,
      transactions: resolved,
      asOf: asOf,
    );

    final visibleCards = request.accounts
        .where((a) => a.kind == AccountKind.creditCard && a.isIncluded)
        .toList()
      ..sort((a, b) {
        final instCmp = a.institution
            .toLowerCase()
            .compareTo(b.institution.toLowerCase());
        if (instCmp != 0) return instCmp;
        return a.last4.compareTo(b.last4);
      });

    final hiddenCards = request.accounts
        .where((a) => a.kind == AccountKind.creditCard && !a.isIncluded)
        .toList()
      ..sort((a, b) {
        final instCmp = a.institution
            .toLowerCase()
            .compareTo(b.institution.toLowerCase());
        if (instCmp != 0) return instCmp;
        return a.last4.compareTo(b.last4);
      });

    final cardDetails = visibleCards
        .map(
          (card) => CardBillingSummary.summarize(
            card: card,
            statements: request.statements,
            observations: request.observations,
            transactions: resolved,
            asOf: asOf,
          ),
        )
        .toList(growable: false);

    final commitmentEvaluation = CommitmentEngine.evaluate(
      combinedBankBalancePaise: bankBalanceResult.combinedBalancePaise,
      commitments: request.commitments,
      transactions: resolved,
      asOf: asOf,
      cardDetails: cardDetails,
      monthlySalaryPaise: request.monthlySalaryPaise,
    );

    final weeklyAllowance = CommitmentEngine.weeklyAllowance(
      weeklyLimitPaise: request.weeklyLimitPaise,
      transactions: resolved,
      asOf: asOf,
      chosenCategories: request.weeklyCategories,
    );

    final unlabelledGroups = CategoryBatchPlanner.buildUnlabelledGroups(
      transactions: resolved,
      payeeRules: request.payeeRules,
    );

    final monthlyLabelProgress = CategoryBatchPlanner.monthlyLabelProgress(
      transactions: resolved,
      location: location,
      monthStart: monthStart,
      monthEnd: monthEnd,
    );

    final dailyPaceSummary = CategoryBatchPlanner.computeDailyPace(
      transactions: resolved,
      now: asOf,
      bankCashPaise: bankBalanceResult.combinedBalancePaise,
      billsAndEmisPaise: commitmentEvaluation.remainingObligationsPaise,
      savingsToProtectPaise: request.savingsToProtectPaise,
      configuredPaydayUtc: request.nextPaydayUtc,
      fallbackWeeklyLimitPaise: request.weeklyLimitPaise,
    );

    final recurringForecasts = VendorIntelligence.detectRecurringBills(
      transactions: resolved,
      catalogByKey: vendorMap,
      existingCommitments: request.commitments,
      asOf: asOf,
    );

    return LedgerResolutionSnapshot(
      revision: request.revision,
      resolvedTransactions: resolved,
      transferSuggestions: suggestions,
      monthlySpendPaise: monthlySpendPaise,
      todayBreakdown: todayBreakdown,
      categoryBreakdown: categoryBreakdown,
      top10Spends: top10Spends,
      bankBalanceResult: bankBalanceResult,
      cardSnapshots: cardSnapshots,
      cardDetails: cardDetails,
      hiddenCards: hiddenCards,
      hiddenBanks: request.accounts
          .where((a) => a.kind == AccountKind.bank && !a.isIncluded)
          .toList(),
      commitmentEvaluation: commitmentEvaluation,
      weeklyAllowance: weeklyAllowance,
      unlabelledGroups: unlabelledGroups,
      monthlyLabelProgress: monthlyLabelProgress,
      dailyPaceSummary: dailyPaceSummary,
      recurringForecasts: recurringForecasts,
    );
  }

  // HDFC sends both a receipt and a posting notice for the same payment.
  static void _pairPaymentAlerts(List<FinancialTransaction> rows,
      Map<String, AccountRecord> accounts) {
    final receipts = <String, List<int>>{};
    final postings = <String, List<int>>{};
    for (var i = 0; i < rows.length; i++) {
      final t = rows[i];
      final card = accounts[t.accountId];
      if (card == null || card.kind != AccountKind.creditCard ||
          !card.institution.toUpperCase().contains('HDFC') ||
          t.flow != FlowType.repayment || t.isDebit || t.isDuplicate ||
          t.sourceRecordId == null || t.hasExplicitUserChoice) {
        continue;
      }
      final day = WorkbenchTime.startOfDay(
          WorkbenchTime.toLocal(t.effectiveAt, WorkbenchTime.istLocation()));
      final key = '${t.accountId}|${t.amountPaise}|${day.millisecondsSinceEpoch}';
      final label = t.payee.toLowerCase();
      if (label == 'your credit card ending with ${card.last4}') {
        receipts.putIfAbsent(key, () => []).add(i);
      } else if (label == 'your card ending ${card.last4}') {
        postings.putIfAbsent(key, () => []).add(i);
      }
    }
    for (final entry in postings.entries) {
      final matches = receipts[entry.key];
      if (matches == null || matches.length != 1 || entry.value.length != 1) continue;
      final i = entry.value.single;
      rows[i] = rows[i].copyWith(isDuplicate: true, duplicateOfId: rows[matches.single].id);
    }
  }

  static void _linkCardRepayments48h(
    List<FinancialTransaction> txns,
    Map<String, AccountRecord> accountById,
  ) {
    final consumed = <String>{};
    for (var i = 0; i < txns.length; i++) {
      final payment = txns[i];
      if (payment.isDuplicate || payment.flow != FlowType.repayment ||
          payment.hasExplicitUserChoice || payment.linkedAccountId != null) {
        continue;
      }
      final card = accountById[payment.accountId];
      if (card == null || card.kind != AccountKind.creditCard) continue;

      final issuer = card.institution.trim().toLowerCase();
      final candidates = <int>[];
      final references = <int>[];
      for (var j = 0; j < txns.length; j++) {
        final debit = txns[j];
        if (debit.isDuplicate || !debit.isDebit || debit.hasExplicitUserChoice ||
            debit.linkedAccountId != null || consumed.contains(debit.id) ||
            (debit.flow != FlowType.spend && debit.flow != FlowType.repayment) ||
            accountById[debit.accountId]?.kind != AccountKind.bank ||
            debit.amountPaise != payment.amountPaise ||
            debit.effectiveAt.difference(payment.effectiveAt).abs() >
                const Duration(hours: 48)) {
          continue;
        }
        if (payment.referenceNumber?.isNotEmpty == true &&
            debit.referenceNumber?.isNotEmpty == true) {
          if (payment.referenceNumber == debit.referenceNumber) references.add(j);
          continue;
        }
        final payee = debit.payee.toLowerCase();
        if (issuer.isNotEmpty && payee.contains(issuer) &&
            RegExp(r'\b(?:credit\s*)?cards?\b').hasMatch(payee)) {
          candidates.add(j);
        }
      }
      final matches = references.isEmpty ? candidates : references;
      if (matches.length != 1) continue;
      final j = matches.single;
      final debit = txns[j];
      consumed.add(debit.id);
      txns[j] = debit.copyWith(
        flow: FlowType.repayment,
        linkedAccountId: payment.accountId,
        category: 'Card Repayments',
      );
      txns[i] = payment.copyWith(isDuplicate: true, duplicateOfId: debit.id);
    }
  }

  static List<TransferSuggestion> _detectTransferSuggestions(
    List<FinancialTransaction> txns,
  ) {
    final debits = txns
        .where((t) => !t.isDuplicate && !t.hasExplicitUserChoice && t.isDebit && t.flow == FlowType.spend)
        .toList();
    final credits = txns
        .where((t) => !t.isDuplicate && !t.isDebit && t.flow == FlowType.income)
        .toList();
    final suggestions = <TransferSuggestion>[];

    for (final d in debits) {
      for (final c in credits) {
        if (d.accountId == c.accountId) continue;
        if (d.amountPaise != c.amountPaise) continue;
        final hours = d.effectiveAt.difference(c.effectiveAt).inHours.abs();
        if (hours <= 48) {
          suggestions.add(
            TransferSuggestion(
              debitTransactionId: d.id,
              creditTransactionId: c.id,
              amountPaise: d.amountPaise,
            ),
          );
          break;
        }
      }
    }
    return suggestions;
  }
}
