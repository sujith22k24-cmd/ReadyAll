/// Input validators for emergency forms, auth, and API URL configuration.
abstract final class Validators {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9\s\-()]{7,20}$');

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? email(String? value, {bool required = true}) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Email address is required' : null;
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value, {bool required = true}) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Mobile number is required' : null;
    }
    if (!_phonePattern.hasMatch(trimmed)) {
      return 'Enter a valid mobile number';
    }
    final int digits = trimmed.replaceAll(RegExp(r'\D'), '').length;
    if (digits < 7 || digits > 15) {
      return 'Mobile number must have 7 to 15 digits';
    }
    return null;
  }

  static String? password(String? value) {
    final String pwd = value ?? '';
    if (pwd.isEmpty) return 'Password is required';
    if (pwd.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(pwd)) {
      return 'Include at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(pwd)) {
      return 'Include at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(pwd)) {
      return 'Include at least one number';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }
}
