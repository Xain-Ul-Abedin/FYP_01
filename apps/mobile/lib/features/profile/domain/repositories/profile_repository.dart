import '../entities/student_profile.dart';

abstract class ProfileRepository {
  Future<StudentProfile> getProfile({String? userId});
  Future<StudentProfile> updateProfile(StudentProfile profile);
  Future<StudentProfile> updateAvatar({
    String? avatarPresetId,
    String? avatarUrl,
  });
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<StudentProfile> updatePreferences({
    bool? soundEnabled,
    bool? hapticsEnabled,
  });
  Future<bool> deleteAccount({
    required String confirmationCode,
    String? userId,
  });
}
