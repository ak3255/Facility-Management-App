import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/security_provider.dart';
import '../widgets/pin_keypad.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.onUnlocked,
  });

  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = '';
  String? _firstPinDraft;
  int _selectedPinLength = 4;
  bool _isConfirmStep = false;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryBiometricOnStart();
    });
  }

  Future<void> _tryBiometricOnStart() async {
    final security = context.read<SecurityProvider>();
    if (security.hasPin &&
        security.biometricEnabled &&
        security.biometricAvailable) {
      final ok = await security.unlockWithBiometrics();
      if (ok && mounted) {
        widget.onUnlocked();
      }
    }
  }

  void _onDigit(String digit) {
    final security = context.read<SecurityProvider>();
    final pinLength =
        security.hasPin ? security.pinLength : _selectedPinLength;
    final maxLength = pinLength ?? 8;
    if (_isBusy || _pin.length >= maxLength) return;
    setState(() {
      _pin += digit;
      _errorMessage = null;
    });
    if (pinLength != null && _pin.length == pinLength) {
      _submitCurrentPin();
    }
  }

  void _onBackspace() {
    if (_isBusy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorMessage = null;
    });
  }

  Future<void> _submitCurrentPin() async {
    final security = context.read<SecurityProvider>();
    final pinLength =
        security.hasPin ? security.pinLength : _selectedPinLength;
    if (pinLength != null && _pin.length != pinLength) {
      setState(() => _errorMessage = 'Enter all $pinLength digits.');
      return;
    }
    if (_pin.length < 4) {
      setState(() => _errorMessage = 'Enter at least 4 digits.');
      return;
    }

    if (!security.hasPin) {
      if (!_isConfirmStep) {
        setState(() {
          _firstPinDraft = _pin;
          _pin = '';
          _isConfirmStep = true;
          _errorMessage = null;
        });
        return;
      }

      if (_pin != _firstPinDraft) {
        setState(() {
          _pin = '';
          _firstPinDraft = null;
          _isConfirmStep = false;
          _errorMessage = 'PINs did not match. Please start again.';
        });
        return;
      }

      setState(() => _isBusy = true);
      var enableBiometrics = false;
      if (security.biometricAvailable) {
        enableBiometrics = await _askEnableBiometrics();
      }
      if (!mounted) return;
      await security.setupInitialPin(_pin);
      if (enableBiometrics) {
        await security.setBiometricEnabled(true);
      }
      if (mounted) {
        setState(() => _isBusy = false);
        widget.onUnlocked();
      }
      return;
    }

    setState(() => _isBusy = true);
    final valid = await security.verifyPinAndUnlock(_pin);
    if (!mounted) return;
    if (valid) {
      setState(() => _isBusy = false);
      widget.onUnlocked();
    } else {
      setState(() {
        _isBusy = false;
        _pin = '';
        _errorMessage = 'Incorrect PIN. Please try again.';
      });
    }
  }

  Future<bool> _askEnableBiometrics() async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.fingerprint_rounded, size: 36),
        title: const Text('Enable Biometric Unlock?'),
        content: const Text(
          'Use your fingerprint or device biometrics to unlock Facility Manager faster while keeping your PIN as fallback.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not Now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final security = context.watch<SecurityProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isSetup = !security.hasPin;
    final pinLength =
        isSetup ? _selectedPinLength : security.pinLength;
    final indicatorCount = pinLength ?? _pin.length;
    final headline = isSetup
        ? (_isConfirmStep
            ? 'Confirm Your $_selectedPinLength-Digit PIN'
            : 'Create App Security PIN')
        : 'Unlock ${AppConstants.appName}';
    final subtitle = isSetup
        ? (_isConfirmStep
            ? 'Enter the same PIN again to confirm.'
            : 'Choose a 4- or 6-digit PIN to protect facility records.')
        : (pinLength == null
            ? 'Enter your PIN, then tap Unlock.'
            : 'Enter your $pinLength-digit PIN to access facility records.');

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 40,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                  if (isSetup && !_isConfirmStep) ...[
                    const SizedBox(height: 18),
                    Text(
                      'PIN length',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment<int>(
                          value: 4,
                          label: Text('4 digits'),
                        ),
                        ButtonSegment<int>(
                          value: 6,
                          label: Text('6 digits'),
                        ),
                      ],
                      selected: {_selectedPinLength},
                      onSelectionChanged: (selection) {
                        setState(() {
                          _selectedPinLength = selection.first;
                          _pin = '';
                          _errorMessage = null;
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (indicatorCount > 0)
                    Row(
                      key: const ValueKey('pin-indicators'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(indicatorCount, (index) {
                        final filled = index < _pin.length;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled
                                ? colorScheme.primary
                                : Colors.transparent,
                            border: Border.all(
                              color: filled
                                  ? colorScheme.primary
                                  : colorScheme.outline,
                              width: 1.6,
                            ),
                          ),
                        );
                      }),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 24,
                    child: _errorMessage != null
                        ? Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : (_isBusy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const SizedBox.shrink()),
                  ),
                  const SizedBox(height: 14),
                  PinKeypad(
                    onDigitPressed: _onDigit,
                    onBackspacePressed: _onBackspace,
                    onBiometricPressed: (!isSetup &&
                            security.biometricEnabled &&
                            security.biometricAvailable)
                        ? _tryBiometricOnStart
                        : null,
                  ),
                  const SizedBox(height: 16),
                  if (security.hasPin &&
                      security.pinLength == null &&
                      _pin.length >= 4)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isBusy ? null : _submitCurrentPin,
                        child: Text(isSetup && !_isConfirmStep
                            ? 'Continue'
                            : 'Unlock'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
