import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/security_provider.dart';

/// Prompts the user to authenticate (biometric or app PIN) before sensitive actions.
class AuthPromptDialog extends StatefulWidget {
  const AuthPromptDialog({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  static Future<bool> verify(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) async {
    final security = context.read<SecurityProvider>();
    if (!security.hasPin) return true;

    // Try biometric first if enabled
    if (security.biometricEnabled && security.biometricAvailable) {
      final bioOk = await security.authenticateForSensitiveAction(
        reason: subtitle,
      );
      if (bioOk) return true;
    }

    if (!context.mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AuthPromptDialog(title: title, subtitle: subtitle),
    );
    return result ?? false;
  }

  @override
  State<AuthPromptDialog> createState() => _AuthPromptDialogState();
}

class _AuthPromptDialogState extends State<AuthPromptDialog> {
  final TextEditingController _pinController = TextEditingController();
  String? _error;
  bool _verifying = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pin = _pinController.text.trim();
    if (pin.isEmpty) {
      setState(() => _error = 'Please enter your app PIN.');
      return;
    }
    setState(() {
      _verifying = true;
      _error = null;
    });
    final ok = await context.read<SecurityProvider>().verifyPinOnly(pin);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _verifying = false;
        _error = 'Incorrect PIN. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pinLength = context.watch<SecurityProvider>().pinLength;
    return AlertDialog(
      icon: const Icon(Icons.verified_user_outlined, size: 32),
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.subtitle),
          const SizedBox(height: 16),
          TextField(
            controller: _pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: pinLength ?? 8,
            autofocus: true,
            decoration: InputDecoration(
              labelText: pinLength == null
                  ? 'App PIN'
                  : '$pinLength-digit App PIN',
              errorText: _error,
              counterText: '',
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _verifying ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _verifying ? null : _submit,
          child: _verifying
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Verify'),
        ),
      ],
    );
  }
}
