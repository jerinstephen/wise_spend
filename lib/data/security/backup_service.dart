import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../database/workbench_database.dart';

class BackupDecryptionException implements Exception {
  const BackupDecryptionException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Passphrase-protected SWB backup export/restore using AES-256-GCM + PBKDF2-HMAC-SHA256.
class BackupService {
  BackupService({this.kdfIterations = 100000});

  final int kdfIterations;

  static final _cipher = AesGcm.with256bits();

  Future<String> exportEncryptedBackup({
    required WorkbenchDatabase db,
    required String passphrase,
  }) async {
    if (passphrase.trim().length < 6) {
      throw ArgumentError('Passphrase must be at least 6 characters.');
    }

    final payload = await _serializeDatabase(db);
    final plaintext = utf8.encode(jsonEncode(payload));

    final rng = Random.secure();
    final salt = List<int>.generate(16, (_) => rng.nextInt(256));
    final nonce = List<int>.generate(12, (_) => rng.nextInt(256));

    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: kdfIterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );

    final secretBox = await _cipher.encrypt(
      plaintext,
      secretKey: secretKey,
      nonce: nonce,
    );

    final envelope = <String, dynamic>{
      'format': 'SWB1',
      'cipher': 'AES-256-GCM',
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': kdfIterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(secretBox.nonce),
      'cipherText': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };

    return jsonEncode(envelope);
  }

  /// Decrypts and validates the SWB archive BEFORE mutating [db].
  /// An invalid passphrase or corrupted file throws [BackupDecryptionException]
  /// and leaves existing database data untouched.
  Future<void> restoreEncryptedBackup({
    required WorkbenchDatabase db,
    required String encryptedJson,
    required String passphrase,
  }) async {
    Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(encryptedJson) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupDecryptionException('Invalid Backup File Format.');
    }

    if (envelope['format'] != 'SWB1') {
      throw const BackupDecryptionException('Unsupported Backup Format.');
    }

    try {
      final iterations = envelope['iterations'] as int? ?? kdfIterations;
      final salt = base64Decode(envelope['salt'] as String);
      final nonce = base64Decode(envelope['nonce'] as String);
      final cipherText = base64Decode(envelope['cipherText'] as String);
      final macBytes = base64Decode(envelope['mac'] as String);

      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: 256,
      );
      final secretKey = await pbkdf2.deriveKeyFromPassword(
        password: passphrase,
        nonce: salt,
      );

      final secretBox = SecretBox(
        cipherText,
        nonce: nonce,
        mac: Mac(macBytes),
      );

      final clearBytes = await _cipher.decrypt(
        secretBox,
        secretKey: secretKey,
      );

      final decoded = jsonDecode(utf8.decode(clearBytes)) as Map<String, dynamic>;
      if (!decoded.containsKey('accounts') ||
          !decoded.containsKey('transactions')) {
        throw const BackupDecryptionException('Backup Payload Is Incomplete.');
      }

      await _applyRestoredPayload(db, decoded);
    } on BackupDecryptionException {
      rethrow;
    } on SecretBoxAuthenticationError {
      throw const BackupDecryptionException(
        'Incorrect Passphrase Or Corrupted Backup File.',
      );
    } catch (_) {
      throw const BackupDecryptionException(
        'Unable To Decrypt Backup With That Passphrase.',
      );
    }
  }

  Future<Map<String, dynamic>> _serializeDatabase(WorkbenchDatabase db) async {
    final archives = await db.select(db.sourceArchives).get();
    final accounts = await db.select(db.accounts).get();
    final observations = await db.select(db.balanceObservations).get();
    final txns = await db.select(db.transactions).get();
    final journal = await db.select(db.dailyJournalEntries).get();
    final rules = await db.select(db.payeeRules).get();
    final statements = await db.select(db.cardStatements).get();
    final commitments = await db.select(db.commitments).get();
    final trips = await db.select(db.trips).get();
    final tripExpenses = await db.select(db.tripExpenses).get();
    final waitingList = await db.select(db.waitingListItems).get();
    final goals = await db.select(db.savingsGoals).get();
    final prefs = await db.select(db.appPreferences).get();

    return {
      'schemaVersion': db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'sourceArchives': archives.map((e) => e.toJson()).toList(),
      'accounts': accounts.map((e) => e.toJson()).toList(),
      'balanceObservations': observations.map((e) => e.toJson()).toList(),
      'transactions': txns.map((e) => e.toJson()).toList(),
      'dailyJournalEntries': journal.map((e) => e.toJson()).toList(),
      'payeeRules': rules.map((e) => e.toJson()).toList(),
      'cardStatements': statements.map((e) => e.toJson()).toList(),
      'commitments': commitments.map((e) => e.toJson()).toList(),
      'trips': trips.map((e) => e.toJson()).toList(),
      'tripExpenses': tripExpenses.map((e) => e.toJson()).toList(),
      'waitingListItems': waitingList.map((e) => e.toJson()).toList(),
      'savingsGoals': goals.map((e) => e.toJson()).toList(),
      'appPreferences': prefs.map((e) => e.toJson()).toList(),
    };
  }

  Future<void> _applyRestoredPayload(
    WorkbenchDatabase db,
    Map<String, dynamic> data,
  ) async {
    await db.transaction(() async {
      await db.delete(db.sourceArchives).go();
      await db.delete(db.accounts).go();
      await db.delete(db.balanceObservations).go();
      await db.delete(db.transactions).go();
      await db.delete(db.dailyJournalEntries).go();
      await db.delete(db.payeeRules).go();
      await db.delete(db.cardStatements).go();
      await db.delete(db.commitments).go();
      await db.delete(db.trips).go();
      await db.delete(db.tripExpenses).go();
      await db.delete(db.waitingListItems).go();
      await db.delete(db.savingsGoals).go();
      await db.delete(db.appPreferences).go();

      for (final m in (data['sourceArchives'] as List? ?? const [])) {
        await db.into(db.sourceArchives).insert(
              SourceArchiveRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['accounts'] as List? ?? const [])) {
        await db.into(db.accounts).insert(
              AccountRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['balanceObservations'] as List? ?? const [])) {
        await db.into(db.balanceObservations).insert(
              BalanceObservationRow.fromJson(
                Map<String, dynamic>.from(m as Map),
              ),
            );
      }
      for (final m in (data['transactions'] as List? ?? const [])) {
        await db.into(db.transactions).insert(
              TransactionRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['dailyJournalEntries'] as List? ?? const [])) {
        await db.into(db.dailyJournalEntries).insert(
              DailyJournalRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['payeeRules'] as List? ?? const [])) {
        await db.into(db.payeeRules).insert(
              PayeeRuleRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['cardStatements'] as List? ?? const [])) {
        await db.into(db.cardStatements).insert(
              CardStatementRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['commitments'] as List? ?? const [])) {
        await db.into(db.commitments).insert(
              CommitmentRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['trips'] as List? ?? const [])) {
        await db.into(db.trips).insert(
              TripRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['tripExpenses'] as List? ?? const [])) {
        await db.into(db.tripExpenses).insert(
              TripExpenseRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['waitingListItems'] as List? ?? const [])) {
        await db.into(db.waitingListItems).insert(
              WaitingListItemRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['savingsGoals'] as List? ?? const [])) {
        await db.into(db.savingsGoals).insert(
              SavingsGoalRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
      for (final m in (data['appPreferences'] as List? ?? const [])) {
        await db.into(db.appPreferences).insert(
              AppPreferenceRow.fromJson(Map<String, dynamic>.from(m as Map)),
            );
      }
    });
  }
}
