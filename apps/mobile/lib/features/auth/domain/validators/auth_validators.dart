import 'package:flutter/material.dart';

/// Password Strength Rating
enum PasswordStrengthLevel {
  none(0, 'Enter password', Color(0xFF9E9E9E)),
  weak(1, 'Weak', Color(0xFFE57373)),
  fair(2, 'Fair', Color(0xFFFFB74D)),
  good(3, 'Good', Color(0xFF81C784)),
  strong(4, 'Rock Solid', Color(0xFF66BB6A));

  final int score;
  final String label;
  final Color color;

  const PasswordStrengthLevel(this.score, this.label, this.color);
}

/// Domain Value Object Validators for Auth
class AuthValidators {
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _studentIdRegExp = RegExp(
    r'^[0-9]{2}-[a-zA-Z]{2,4}-[0-9]{2,4}$',
  );

  /// Validates email format
  static bool isValidEmail(String email) {
    return _emailRegExp.hasMatch(email.trim());
  }

  /// Validates student roll number format (e.g. 24-ST-038)
  static bool isValidStudentId(String studentId) {
    if (studentId.trim().isEmpty) return false;
    return _studentIdRegExp.hasMatch(studentId.trim().toUpperCase()) ||
        studentId.trim().length >= 4;
  }

  /// Calculates password strength
  static PasswordStrengthLevel evaluatePasswordStrength(String password) {
    if (password.isEmpty) return PasswordStrengthLevel.none;

    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$&*~%^()_+=|<>?]').hasMatch(password)) score++;

    switch (score) {
      case 1:
        return PasswordStrengthLevel.weak;
      case 2:
        return PasswordStrengthLevel.fair;
      case 3:
        return PasswordStrengthLevel.good;
      case 4:
        return PasswordStrengthLevel.strong;
      default:
        return password.length >= 6 ? PasswordStrengthLevel.weak : PasswordStrengthLevel.none;
    }
  }

  /// Validates 6-digit OTP code
  static bool isValidOtp(String otp) {
    return RegExp(r'^[0-9]{6}$').hasMatch(otp.trim());
  }

  /// Normalizes student roll number to standard uppercase format
  static String normalizeStudentId(String input) {
    return input.trim().toUpperCase();
  }
}
