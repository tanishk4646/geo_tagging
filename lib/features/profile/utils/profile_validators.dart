class ProfileValidators {
  /// Validates full name: minimally 2 characters, alphabets only, spaces allowed
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name cannot be empty';
    }
    final nameExp = RegExp(r"^[A-Za-z ]{2,}$");
    if (!nameExp.hasMatch(value)) {
      return 'Enter a valid name (letters and spaces only)';
    }
    return null;
  }

  /// Validate email with standard regex
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email cannot be empty';
    }
    final emailExp =
        RegExp(r"^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$");
    if (!emailExp.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validate phone number (10-15 digits, optional country code +)
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Phone optional, adjust if required
    }
    final phoneExp = RegExp(r"^\+?[0-9]{10,15}$");
    if (!phoneExp.hasMatch(value)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  /// Check password strength (minimum 8 characters, at least one upper, lower, digit)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }
    if (value.length < 8) {
      return 'Must be at least 8 characters';
    }
    final upperExp = RegExp(r'[A-Z]');
    final lowerExp = RegExp(r'[a-z]');
    final digitExp = RegExp(r'\d');
    if (!upperExp.hasMatch(value)) {
      return 'Must contain an uppercase letter';
    }
    if (!lowerExp.hasMatch(value)) {
      return 'Must contain a lowercase letter';
    }
    if (!digitExp.hasMatch(value)) {
      return 'Must contain a digit';
    }
    return null;
  }

  /// Confirm password validator: new and confirm match
  static String? validateConfirmPassword(String? confirm, String? original) {
    if (confirm == null || confirm.isEmpty) {
      return 'Confirm password cannot be empty';
    }
    if (confirm != original) {
      return 'Passwords do not match';
    }
    return null;
  }
}
