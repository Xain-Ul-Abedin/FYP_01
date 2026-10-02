import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RegisterStudentParams {
  final String name;
  final String email;
  final String rollNo;
  final String university;
  final String major;
  final String password;

  const RegisterStudentParams({
    required this.name,
    required this.email,
    required this.rollNo,
    required this.university,
    required this.major,
    required this.password,
  });
}

class RegisterStudentUseCase {
  final AuthRepository _repository;

  RegisterStudentUseCase(this._repository);

  Future<AuthSession> call(RegisterStudentParams params) async {
    return await _repository.register(
      name: params.name.trim(),
      email: params.email.trim().toLowerCase(),
      rollNo: params.rollNo.trim().toUpperCase(),
      university: params.university.trim(),
      major: params.major.trim(),
      password: params.password,
    );
  }
}
