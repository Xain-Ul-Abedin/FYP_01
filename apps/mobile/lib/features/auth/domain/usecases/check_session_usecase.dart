import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class CheckSessionUseCase {
  final AuthRepository _repository;

  CheckSessionUseCase(this._repository);

  Future<AuthSession?> call() async {
    return await _repository.getActiveSession();
  }
}
