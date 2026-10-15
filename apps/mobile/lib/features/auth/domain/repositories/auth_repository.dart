import '../entities/auth_session.dart';

/// Abstract Domain Repository Contract for Authentication & Session Management
abstract class AuthRepository {
  /// Authenticate student with email and password
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  /// Register a new student profile
  Future<AuthSession> register({
    required String name,
    required String email,
    required String rollNo,
    required String university,
    required String major,
    required String password,
    int? semester,
    String? bio,
    String? gender,
    String? dob,
    String? phoneNumber,
  });

  /// Dispatch OTP verification code to student's email
  Future<void> sendOtp({
    required String email,
  });

  /// Verify 6-digit OTP code and activate account session
  Future<AuthSession> verifyOtp({
    required String email,
    required String code,
  });

  /// Initiate password reset
  Future<void> forgotPassword({
    required String email,
  });

  /// Reset password using verification code
  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required String resetCode,
  });

  /// Retrieve active session from secure storage
  Future<AuthSession?> getActiveSession();

  /// Refresh token lifecycle
  Future<AuthSession> refreshSession({
    required String refreshToken,
  });

  /// Continue as a local Guest student
  Future<AuthSession> continueAsGuest();

  /// Terminate session and purge secure credentials
  Future<void> logout();
}
