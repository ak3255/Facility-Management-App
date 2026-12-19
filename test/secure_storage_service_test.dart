import 'package:facility_management/services/secure_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  _InMemorySecureStorage() : super();

  final Map<String, String> _store = {};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return _store[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _store.remove(key);
    } else {
      _store[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _store.remove(key);
  }
}

void main() {
  group('SecureStorageService', () {
    test('generates and persists database encryption key', () async {
      final storage = _InMemorySecureStorage();
      final service = SecureStorageService(storage: storage);

      final key1 = await service.getOrCreateDatabaseKey();
      final key2 = await service.getOrCreateDatabaseKey();

      expect(key1.isNotEmpty, isTrue);
      expect(key1, equals(key2));
    });

    test('hashes PIN with PBKDF2 without storing plaintext', () async {
      final storage = _InMemorySecureStorage();
      final service = SecureStorageService(storage: storage);

      expect(await service.hasPinConfigured(), isFalse);

      await service.setPin('482910');
      expect(await service.hasPinConfigured(), isTrue);
      expect(await service.getPinLength(), 6);
      expect(await service.verifyPin('482910'), isTrue);
      expect(await service.verifyPin('000000'), isFalse);

      // Verify raw storage never holds plaintext PIN
      final storedValues = storage._store.values.join(' ');
      expect(storedValues.contains('482910'), isFalse);
    });
  });
}
