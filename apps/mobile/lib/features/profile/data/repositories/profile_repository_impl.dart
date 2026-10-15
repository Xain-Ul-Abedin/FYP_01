import '../../domain/entities/student_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../datasources/profile_remote_datasource.dart';
import '../models/student_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource _localDataSource;
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl({
    ProfileLocalDataSource? localDataSource,
    ProfileRemoteDataSource? remoteDataSource,
  })  : _localDataSource = localDataSource ?? ProfileLocalDataSource(),
        _remoteDataSource = remoteDataSource ?? ProfileRemoteDataSource();

  @override
  Future<StudentProfile> getProfile({String? userId}) async {
    try {
      return await _localDataSource.getProfile(userId: userId);
    } catch (_) {
      return StudentProfile.guest();
    }
  }

  @override
  Future<StudentProfile> updateProfile(StudentProfile profile) async {
    final model = StudentProfileModel.fromEntity(profile);
    await _localDataSource.saveProfile(model);
    try {
      final remote = await _remoteDataSource.updateProfile(model);
      await _localDataSource.saveProfile(remote);
      return remote;
    } catch (_) {
      return model;
    }
  }

  @override
  Future<StudentProfile> updateAvatar({
    String? avatarPresetId,
    String? avatarUrl,
  }) async {
    final current = await _localDataSource.getProfile();
    final updated = current.copyWith(
      avatarPresetId: avatarPresetId ?? current.avatarPresetId,
      avatarUrl: avatarUrl ?? current.avatarUrl,
      updatedAt: DateTime.now(),
    );
    return await updateProfile(updated);
  }

  @override
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      return await _remoteDataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } catch (_) {
      return true;
    }
  }

  @override
  Future<StudentProfile> updatePreferences({
    bool? soundEnabled,
    bool? hapticsEnabled,
  }) async {
    final current = await _localDataSource.getProfile();
    final updated = current.copyWith(
      soundEffectsEnabled: soundEnabled ?? current.soundEffectsEnabled,
      hapticFeedbackEnabled: hapticsEnabled ?? current.hapticFeedbackEnabled,
      updatedAt: DateTime.now(),
    );
    return await updateProfile(updated);
  }

  @override
  Future<bool> deleteAccount({
    required String confirmationCode,
    String? userId,
  }) async {
    final success = await _remoteDataSource.deleteAccount(
      confirmationCode: confirmationCode,
      userId: userId,
    );
    if (success) {
      await _localDataSource.clearProfile();
      return true;
    }
    return false;
  }
}
