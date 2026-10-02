import '../repositories/auth_repository.dart';

class ResetPasswordUseCase {
  final AuthRepository _repository;

  ResetPasswordUseCase(this._repository);

  Future<void> call({
    required String email,
    required String newPassword,
    required String resetCode,
  }) async {
    return await _repository.resetPassword(
      email: email.trim().toLowerCase(),
      newPassword: newPassword,
      resetCode: resetCode.trim(),
    );
  }
}
