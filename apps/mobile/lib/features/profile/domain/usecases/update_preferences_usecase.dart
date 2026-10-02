import '../entities/student_profile.dart';
import '../repositories/profile_repository.dart';

class UpdatePreferencesUseCase {
  final ProfileRepository _repository;

  UpdatePreferencesUseCase(this._repository);

  Future<StudentProfile> execute({
    bool? soundEnabled,
    bool? hapticsEnabled,
  }) async {
    return await _repository.updatePreferences(
      soundEnabled: soundEnabled,
      hapticsEnabled: hapticsEnabled,
    );
  }
}
