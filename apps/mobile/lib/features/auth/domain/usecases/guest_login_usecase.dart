import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class GuestLoginUseCase {
  final AuthRepository _repository;

  GuestLoginUseCase(this._repository);

  Future<AuthSession> call() async {
    return await _repository.continueAsGuest();
  }
}
