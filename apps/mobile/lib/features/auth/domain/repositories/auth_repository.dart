import '../entities/student_user.dart';

/// Abstract Domain Contract for Authentication
abstract class AuthRepository {
  Future<StudentUser> login({
    required String email,
    required String password,
  });

  Future<StudentUser> register({
    required String name,
    required String email,
    required String rollNo,
    required String university,
    required String major,
    required String password,
  });

  Future<void> sendOtp({
    required String email,
  });

  Future<StudentUser> verifyOtp({
    required String email,
    required String code,
  });

  Future<void> forgotPassword({
    required String email,
    required String newPassword,
    required String resetCode,
  });

  Future<StudentUser?> getCurrentUser();

  Future<StudentUser> continueAsGuest();

  Future<void> logout();
}
