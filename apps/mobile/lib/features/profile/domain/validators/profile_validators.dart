class ProfileValidators {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters long';
    }
    if (!RegExp(r"^[a-zA-Z\s.'-]+$").hasMatch(value.trim())) {
      return 'Name can only contain letters, spaces, dots, or hyphens';
    }
    return null;
  }

  static String? validateUniversity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your university / institution';
    }
    if (value.trim().length < 3) {
      return 'Institution name is too short';
    }
    return null;
  }

  static String? validateMajor(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your major / degree program';
    }
    return null;
  }

  static String? validateRollNo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your student ID or roll number';
    }
    if (value.trim().length < 4) {
      return 'Roll number format is too short';
    }
    return null;
  }

  static String? validateBio(String? value) {
    if (value != null && value.length > 160) {
      return 'Bio must not exceed 160 characters';
    }
    return null;
  }

  static String? validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your current password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a new password';
    }
    if (value.length < 8) {
      return 'New password must be at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Include at least one uppercase letter (A-Z)';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include at least one digit (0-9)';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String newPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your new password';
    }
    if (value != newPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateAccountDeletionConfirmation(
      String? value, String targetEmail) {
    if (value == null || value.trim().isEmpty) {
      return 'Please type DELETE or your email to confirm';
    }
    final trimmed = value.trim();
    if (trimmed.toUpperCase() != 'DELETE' &&
        trimmed.toLowerCase() != targetEmail.trim().toLowerCase()) {
      return 'Confirmation text does not match';
    }
    return null;
  }
}
