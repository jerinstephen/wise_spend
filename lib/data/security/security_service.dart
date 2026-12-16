import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

abstract class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<String?> write(String key, String value) async {
    await _storage.write(key: key, value: value);
    return null;
  }

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class SecurityService {
  SecurityService({
    SecureKeyValueStore? store,
    LocalAuthentication? localAuth,
  })  : _store = store ?? FlutterSecureKeyValueStore(),
        _localAuth = localAuth ?? LocalAuthentication();

  static const _pinHashKey = 'swb_pin_hash_v1';
  static const _pinSaltKey = 'swb_pin_salt_v1';

  final SecureKeyValueStore _store;
  final LocalAuthentication _localAuth;

  Future<bool> hasPin() async {
    final hash = await _store.read(_pinHashKey);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    if (pin.length < 4) {
      throw ArgumentError('PIN must be at least 4 digits');
    }
    final rng = Random.secure();
    final saltBytes = List<int>.generate(16, (_) => rng.nextInt(256));
    final salt = base64Encode(saltBytes);
    final hash = _hashPin(pin, salt);
    await _store.write(_pinSaltKey, salt);
    await _store.write(_pinHashKey, hash);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _store.read(_pinSaltKey);
    final expectedHash = await _store.read(_pinHashKey);
    if (salt == null || expectedHash == null) return false;
    return _hashPin(pin, salt) == expectedHash;
  }

  Future<void> clearPin() async {
    await _store.delete(_pinSaltKey);
    await _store.delete(_pinHashKey);
  }

  Future<bool> canUseBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateBiometric() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Unlock SMS Workbench',
      );
    } catch (_) {
      return false;
    }
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }
}
