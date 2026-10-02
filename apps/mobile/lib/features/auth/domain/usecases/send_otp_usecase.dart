import '../repositories/auth_repository.dart';

class SendOtpUseCase {
  final AuthRepository _repository;

  SendOtpUseCase(this._repository);

  Future<void> call({required String email}) async {
    return await _repository.sendOtp(email: email.trim().toLowerCase());
  }
}
