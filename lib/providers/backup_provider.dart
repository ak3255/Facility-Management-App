import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../services/backup_service.dart';

class BackupProvider extends ChangeNotifier {
  BackupProvider({required BackupService backupService})
      : _backupService = backupService;

  final BackupService _backupService;

  bool _isBusy = false;
  DateTime? _lastBackupAt;
  String? _statusMessage;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  DateTime? get lastBackupAt => _lastBackupAt;
  String? get statusMessage => _statusMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadBackupInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString(AppConstants.prefLastBackupIso);
    if (iso != null && iso.isNotEmpty) {
      _lastBackupAt = DateTime.tryParse(iso);
      notifyListeners();
    }
  }

  Future<Uint8List?> generateEncryptedBackup(String passphrase) async {
    _isBusy = true;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();
    try {
      final bytes = await _backupService.createEncryptedBackupBytes(
        passphrase: passphrase,
      );
      return bytes;
    } on BackupException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Failed to create encrypted backup.';
      return null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> markBackupCompleted() async {
    final now = DateTime.now();
    _lastBackupAt = now;
    _statusMessage = 'Encrypted backup created successfully.';
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefLastBackupIso,
      now.toIso8601String(),
    );
  }

  Future<BackupInspectResult?> inspectBackup({
    required Uint8List encryptedBytes,
    required String passphrase,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();
    try {
      return await _backupService.inspectEncryptedBackup(
        encryptedBytes: encryptedBytes,
        passphrase: passphrase,
      );
    } on BackupException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Unable to open backup file.';
      return null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> performRestore(Uint8List decryptedZipBytes) async {
    _isBusy = true;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();
    try {
      await _backupService.restoreFromDecryptedZip(decryptedZipBytes);
      _statusMessage = 'Database and media restored successfully.';
      return true;
    } on BackupException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to restore backup.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<Uint8List?> generateUnencryptedJsonExport() async {
    _isBusy = true;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();
    try {
      return await _backupService.exportUnencryptedJsonBytes();
    } catch (_) {
      _errorMessage = 'Failed to export data.';
      return null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _statusMessage = null;
    _errorMessage = null;
    notifyListeners();
  }
}
