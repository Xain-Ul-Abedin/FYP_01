import '../entities/student_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfileUseCase {
  final ProfileRepository _repository;

  GetProfileUseCase(this._repository);

  Future<StudentProfile> execute() async {
    return await _repository.getProfile();
  }
}
