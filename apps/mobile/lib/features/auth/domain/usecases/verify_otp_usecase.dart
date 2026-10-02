import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUseCase {
  final AuthRepository _repository;

  VerifyOtpUseCase(this._repository);

  Future<AuthSession> call({
    required String email,
    required String code,
  }) async {
    return await _repository.verifyOtp(
      email: email.trim().toLowerCase(),
      code: code.trim(),
    );
  }
}
