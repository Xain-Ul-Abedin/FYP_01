import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RegisterStudentParams {
  final String name;
  final String email;
  final String rollNo;
  final String university;
  final String major;
  final String password;
  final int? semester;
  final String? bio;
  final String? gender;
  final String? dob;
  final String? phoneNumber;

  const RegisterStudentParams({
    required this.name,
    required this.email,
    required this.rollNo,
    required this.university,
    required this.major,
    required this.password,
    this.semester,
    this.bio,
    this.gender,
    this.dob,
    this.phoneNumber,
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
      semester: params.semester,
      bio: params.bio,
      gender: params.gender,
      dob: params.dob,
      phoneNumber: params.phoneNumber,
    );
  }
}
