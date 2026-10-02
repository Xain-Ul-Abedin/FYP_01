import '../entities/student_profile.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileUseCase {
  final ProfileRepository _repository;

  UpdateProfileUseCase(this._repository);

  Future<StudentProfile> execute(StudentProfile profile) async {
    return await _repository.updateProfile(profile);
  }
}
