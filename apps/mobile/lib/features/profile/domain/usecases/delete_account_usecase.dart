import '../repositories/profile_repository.dart';

class DeleteAccountUseCase {
  final ProfileRepository _repository;

  DeleteAccountUseCase(this._repository);

  Future<bool> execute({
    required String confirmationCode,
    String? userId,
  }) async {
    return await _repository.deleteAccount(
      confirmationCode: confirmationCode,
      userId: userId,
    );
  }
}
