class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  // Supports 7 to 15 digits with optional leading + and spaces/hyphens/parentheses
  static final RegExp _phoneCleanRegex = RegExp(r'^\+?[0-9]{7,15}$');

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? mobileNumber(String? value, {bool isRequired = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isRequired ? 'Mobile number is required' : null;
    }
    final normalized = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');
    if (!_phoneCleanRegex.hasMatch(normalized)) {
      return 'Enter a valid mobile number (7-15 digits)';
    }
    return null;
  }

  static String? email(String? value, {bool isRequired = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isRequired ? 'Email address is required' : null;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? pin(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < 4 || trimmed.length > 8) {
      return 'PIN must be 4 to 8 digits';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
      return 'PIN must contain digits only';
    }
    return null;
  }

  static String? pinChoice(String? value) {
    final error = pin(value);
    if (error != null) return error;
    final trimmed = value?.trim() ?? '';
    if (trimmed.length != 4 && trimmed.length != 6) {
      return 'Choose a 4- or 6-digit PIN';
    }
    return null;
  }

  static String? passphrase(String? value) {
    final trimmed = value ?? '';
    if (trimmed.length < 8) {
      return 'Passphrase must be at least 8 characters';
    }
    return null;
  }
}
