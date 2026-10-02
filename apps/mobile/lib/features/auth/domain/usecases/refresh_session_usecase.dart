import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RefreshSessionUseCase {
  final AuthRepository _repository;

  RefreshSessionUseCase(this._repository);

  Future<AuthSession> call({required String refreshToken}) async {
    return await _repository.refreshSession(refreshToken: refreshToken);
  }
}
