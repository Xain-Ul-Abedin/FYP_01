import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<AuthSession> call({
    required String email,
    required String password,
  }) async {
    final sanitizedEmail = email.trim().toLowerCase();
    return await _repository.login(
      email: sanitizedEmail,
      password: password,
    );
  }
}
