import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';

class SecurityProvider extends ChangeNotifier {
  SecurityProvider({
    required SecureStorageService secureStorage,
    required AuthService authService,
  })  : _secureStorage = secureStorage,
        _authService = authService;

  final SecureStorageService _secureStorage;
  final AuthService _authService;

  bool _initialized = false;
  bool _hasPin = false;
  bool _isLocked = true;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  int? _pinLength;
  int _autoLockMinutes = 2;
  DateTime _lastActivity = DateTime.now();
  DateTime? _backgroundedAt;
  Timer? _inactivityTimer;

  bool get initialized => _initialized;
  bool get hasPin => _hasPin;
  bool get isLocked => _isLocked;
  bool get biometricAvailable => _biometricAvailable;
  bool get biometricEnabled => _biometricEnabled;
  int? get pinLength => _pinLength;
  int get autoLockMinutes => _autoLockMinutes;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _autoLockMinutes = prefs.getInt(AppConstants.prefAutoLockMinutes) ?? 2;
    _biometricEnabled = prefs.getBool(AppConstants.prefBiometricEnabled) ?? false;
    _hasPin = await _secureStorage.hasPinConfigured();
    _pinLength = await _secureStorage.getPinLength();
    _biometricAvailable = await _authService.isBiometricAvailable();
    _isLocked = true;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setupInitialPin(String pin) async {
    await _secureStorage.setPin(pin);
    _hasPin = true;
    _pinLength = pin.length;
    _isLocked = false;
    _lastActivity = DateTime.now();
    _restartInactivityTimer();
    notifyListeners();
  }

  Future<bool> verifyPinAndUnlock(String pin) async {
    final valid = await _secureStorage.verifyPin(pin);
    if (valid) {
      if (_pinLength != pin.length) {
        await _secureStorage.storePinLength(pin.length);
        _pinLength = pin.length;
      }
      _isLocked = false;
      _lastActivity = DateTime.now();
      _restartInactivityTimer();
      notifyListeners();
    }
    return valid;
  }

  Future<bool> verifyPinOnly(String pin) async {
    final valid = await _secureStorage.verifyPin(pin);
    if (valid && _pinLength != pin.length) {
      await _secureStorage.storePinLength(pin.length);
      _pinLength = pin.length;
      notifyListeners();
    }
    return valid;
  }

  Future<bool> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    final valid = await _secureStorage.verifyPin(currentPin);
    if (!valid) return false;
    await _secureStorage.setPin(newPin);
    _pinLength = newPin.length;
    return true;
  }

  Future<bool> unlockWithBiometrics() async {
    if (!_biometricEnabled || !_biometricAvailable) return false;
    final success = await _authService.authenticateWithBiometrics(
      reason: 'Unlock Facility Manager',
    );
    if (success) {
      _isLocked = false;
      _lastActivity = DateTime.now();
      _restartInactivityTimer();
      notifyListeners();
    }
    return success;
  }

  Future<bool> authenticateForSensitiveAction({
    String reason = 'Verify identity to continue',
  }) async {
    if (_biometricEnabled && _biometricAvailable) {
      final bioOk = await _authService.authenticateWithBiometrics(reason: reason);
      if (bioOk) return true;
    }
    return false;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    _biometricEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefBiometricEnabled, enabled);
  }

  Future<void> setAutoLockMinutes(int minutes) async {
    _autoLockMinutes = minutes;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefAutoLockMinutes, minutes);
    _restartInactivityTimer();
  }

  void lockApp() {
    if (!_hasPin) return;
    _inactivityTimer?.cancel();
    if (!_isLocked) {
      _isLocked = true;
      notifyListeners();
    }
  }

  void recordUserActivity() {
    if (_isLocked || !_hasPin) return;
    _lastActivity = DateTime.now();
    _restartInactivityTimer();
  }

  void onAppBackgrounded() {
    if (!_hasPin) return;
    _backgroundedAt = DateTime.now();
    if (_autoLockMinutes == 0) {
      lockApp();
    }
  }

  void onAppResumed() {
    if (!_hasPin || _isLocked) return;
    if (_autoLockMinutes == 0) {
      lockApp();
      return;
    }
    final bgTime = _backgroundedAt;
    _backgroundedAt = null;
    if (bgTime != null) {
      final elapsed = DateTime.now().difference(bgTime);
      if (elapsed >= Duration(minutes: _autoLockMinutes)) {
        lockApp();
        return;
      }
    }
    _restartInactivityTimer();
  }

  void _restartInactivityTimer() {
    _inactivityTimer?.cancel();
    if (_isLocked || !_hasPin || _autoLockMinutes <= 0) return;

    _inactivityTimer = Timer(Duration(minutes: _autoLockMinutes), () {
      final idleDuration = DateTime.now().difference(_lastActivity);
      if (idleDuration >= Duration(minutes: _autoLockMinutes)) {
        lockApp();
      } else {
        _restartInactivityTimer();
      }
    });
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }
}
