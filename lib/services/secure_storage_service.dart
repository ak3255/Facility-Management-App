import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const String _dbKeyStorageKey = 'fm_sqlcipher_key_v1';
  static const String _pinHashStorageKey = 'fm_pin_hash_v1';
  static const String _pinSaltStorageKey = 'fm_pin_salt_v1';
  static const String _pinLengthStorageKey = 'fm_pin_length_v1';
  static const int _pbkdf2Iterations = 100000;

  final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _pbkdf2Iterations,
    bits: 256,
  );

  /// Retrieves or creates the 256-bit SQLCipher encryption key stored in Android Keystore.
  Future<String> getOrCreateDatabaseKey() async {
    final existing = await _storage.read(key: _dbKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final random = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    final encoded = base64UrlEncode(bytes);
    await _storage.write(key: _dbKeyStorageKey, value: encoded);
    return encoded;
  }

  Future<bool> hasPinConfigured() async {
    final hash = await _storage.read(key: _pinHashStorageKey);
    final salt = await _storage.read(key: _pinSaltStorageKey);
    return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  Future<int?> getPinLength() async {
    final storedLength = await _storage.read(key: _pinLengthStorageKey);
    final length = int.tryParse(storedLength ?? '');
    if (length == null || length < 4 || length > 8) return null;
    return length;
  }

  Future<void> storePinLength(int length) async {
    await _storage.write(
      key: _pinLengthStorageKey,
      value: length.toString(),
    );
  }

  /// Stores only a salted PBKDF2-HMAC-SHA256 hash of the PIN; never stores plaintext.
  Future<void> setPin(String pin) async {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final hashBytes = await _derivePinHash(pin, salt);

    await _storage.write(key: _pinSaltStorageKey, value: base64Encode(salt));
    await _storage.write(
      key: _pinHashStorageKey,
      value: base64Encode(hashBytes),
    );
    await storePinLength(pin.length);
  }

  Future<bool> verifyPin(String pin) async {
    final storedHashB64 = await _storage.read(key: _pinHashStorageKey);
    final storedSaltB64 = await _storage.read(key: _pinSaltStorageKey);
    if (storedHashB64 == null || storedSaltB64 == null) {
      return false;
    }

    final salt = base64Decode(storedSaltB64);
    final expectedHash = base64Decode(storedHashB64);
    final candidateHash = await _derivePinHash(pin, salt);
    return _constantTimeEquals(expectedHash, candidateHash);
  }

  Future<List<int>> _derivePinHash(String pin, List<int> salt) async {
    final secretKey = await _pbkdf2.deriveKeyFromPassword(
      password: pin,
      nonce: salt,
    );
    return secretKey.extractBytes();
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  Future<void> clearPin() async {
    await _storage.delete(key: _pinHashStorageKey);
    await _storage.delete(key: _pinSaltStorageKey);
    await _storage.delete(key: _pinLengthStorageKey);
  }
}
