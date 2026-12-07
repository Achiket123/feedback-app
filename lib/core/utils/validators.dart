class Validators {
  const Validators._();

  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$",
  );

  static final RegExp _phoneAllowedCharsRegex = RegExp(r'^[+\d\s().-]+$');

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Full name is required';
    }
    if (trimmed.length < 2) {
      return 'Please enter at least 2 characters';
    }
    if (trimmed.length > 80) {
      return 'Name must be 80 characters or fewer';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Contact number is optional. If provided, it must contain 10 digits
  static String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (!_phoneAllowedCharsRegex.hasMatch(trimmed)) {
      return 'Enter a valid phone number';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 7 || digitsOnly.length > 15) {
      return 'Phone number must be between 7 and 15 digits';
    }
    return null;
  }

  static String? validateBugTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Issue title is required';
    }
    if (trimmed.length < 3) {
      return 'Title must be at least 3 characters';
    }
    if (trimmed.length > 120) {
      return 'Title must be 120 characters or fewer';
    }
    return null;
  }

  static String? validateBugDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please describe the bug or issue';
    }
    if (trimmed.length < 10) {
      return 'Please provide at least 10 characters of detail';
    }
    if (trimmed.length > 2000) {
      return 'Description must be 2000 characters or fewer';
    }
    return null;
  }

  static bool isUserDetailsValid({
    required String name,
    required String email,
    String? contact,
  }) {
    return validateName(name) == null &&
        validateEmail(email) == null &&
        validatePhone(contact) == null;
  }

  static bool isBugDetailsValid({
    required String title,
    required String description,
  }) {
    return validateBugTitle(title) == null &&
        validateBugDescription(description) == null;
  }
}
