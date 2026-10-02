import '../entities/student_profile.dart';
import '../repositories/profile_repository.dart';

class UpdateAvatarUseCase {
  final ProfileRepository _repository;

  UpdateAvatarUseCase(this._repository);

  Future<StudentProfile> execute({
    String? avatarPresetId,
    String? avatarUrl,
  }) async {
    return await _repository.updateAvatar(
      avatarPresetId: avatarPresetId,
      avatarUrl: avatarUrl,
    );
  }
}
