import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/student_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/delete_account_usecase.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_avatar_usecase.dart';
import '../../domain/usecases/update_preferences_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../../auth/domain/entities/student_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import 'profile_state.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl();
});

final getProfileUseCaseProvider = Provider<GetProfileUseCase>((ref) {
  return GetProfileUseCase(ref.watch(profileRepositoryProvider));
});

final updateProfileUseCaseProvider = Provider<UpdateProfileUseCase>((ref) {
  return UpdateProfileUseCase(ref.watch(profileRepositoryProvider));
});

final updateAvatarUseCaseProvider = Provider<UpdateAvatarUseCase>((ref) {
  return UpdateAvatarUseCase(ref.watch(profileRepositoryProvider));
});

final changePasswordUseCaseProvider = Provider<ChangePasswordUseCase>((ref) {
  return ChangePasswordUseCase(ref.watch(profileRepositoryProvider));
});

final updatePreferencesUseCaseProvider =
    Provider<UpdatePreferencesUseCase>((ref) {
  return UpdatePreferencesUseCase(ref.watch(profileRepositoryProvider));
});

final deleteAccountUseCaseProvider = Provider<DeleteAccountUseCase>((ref) {
  return DeleteAccountUseCase(ref.watch(profileRepositoryProvider));
});

class ProfileController extends StateNotifier<ProfileState> {
  final GetProfileUseCase _getProfileUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final UpdateAvatarUseCase _updateAvatarUseCase;
  final ChangePasswordUseCase _changePasswordUseCase;
  final UpdatePreferencesUseCase _updatePreferencesUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;

  ProfileController({
    required GetProfileUseCase getProfileUseCase,
    required UpdateProfileUseCase updateProfileUseCase,
    required UpdateAvatarUseCase updateAvatarUseCase,
    required ChangePasswordUseCase changePasswordUseCase,
    required UpdatePreferencesUseCase updatePreferencesUseCase,
    required DeleteAccountUseCase deleteAccountUseCase,
  })  : _getProfileUseCase = getProfileUseCase,
        _updateProfileUseCase = updateProfileUseCase,
        _updateAvatarUseCase = updateAvatarUseCase,
        _changePasswordUseCase = changePasswordUseCase,
        _updatePreferencesUseCase = updatePreferencesUseCase,
        _deleteAccountUseCase = deleteAccountUseCase,
        super(ProfileLoaded(profile: StudentProfile.demo())) {
    loadProfile();
  }

  Future<void> loadProfile({String? userId, StudentUser? user}) async {
    try {
      if (user != null) {
        if (user.isGuest) {
          final profile = await _getProfileUseCase.execute(userId: 'guest_ephemeral_user');
          state = ProfileLoaded(profile: profile);
          return;
        }
        if (user.email == 'f21-bse-042@ptut.edu.pk' || user.id == 'usr_ptut_042') {
          final profile = await _getProfileUseCase.execute(userId: 'usr_ptut_042');
          state = ProfileLoaded(profile: profile);
          return;
        }
        // Specific registered student
        var profile = await _getProfileUseCase.execute(userId: user.id);
        if (profile.id == 'usr_ptut_042' || profile.email != user.email) {
          profile = StudentProfile.fresh(
            id: user.id,
            name: user.name,
            email: user.email,
            rollNo: user.rollNo,
            university: user.university,
            major: user.major,
            semester: user.batch.contains('Semester') ? user.batch : 'Semester 1',
          );
          await _updateProfileUseCase.execute(profile);
        }
        state = ProfileLoaded(profile: profile);
        return;
      }

      final profile = await _getProfileUseCase.execute(userId: userId);
      state = ProfileLoaded(profile: profile);
    } catch (_) {
      // Keep loaded state
    }
  }

  Future<bool> updateProfileDetails({
    required String name,
    required String rollNo,
    required String university,
    required String major,
    required String academicYear,
    required String semester,
    required String bio,
  }) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return false;

    state = currentState.copyWith(isUpdating: true);
    try {
      final updatedProfile = currentState.profile.copyWith(
        name: name.trim(),
        rollNo: rollNo.trim(),
        university: university.trim(),
        major: major.trim(),
        academicYear: academicYear.trim(),
        semester: semester.trim(),
        bio: bio.trim(),
        updatedAt: DateTime.now(),
      );

      final result = await _updateProfileUseCase.execute(updatedProfile);
      state = ProfileLoaded(
        profile: result,
        successMessage: 'Profile information updated successfully',
      );
      return true;
    } catch (e) {
      state = currentState.copyWith(
        isUpdating: false,
        errorMessage: 'Failed to update profile: $e',
      );
      return false;
    }
  }

  Future<bool> updateAvatarPreset(String presetId) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return false;

    state = currentState.copyWith(isUpdating: true);
    try {
      final result = await _updateAvatarUseCase.execute(
        avatarPresetId: presetId,
        avatarUrl: '',
      );
      state = ProfileLoaded(
        profile: result,
        successMessage: 'Avatar style updated',
      );
      return true;
    } catch (e) {
      state = currentState.copyWith(
        isUpdating: false,
        errorMessage: 'Failed to update avatar: $e',
      );
      return false;
    }
  }

  Future<bool> updateCustomAvatarImage(String imageUrlOrPath) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return false;

    state = currentState.copyWith(isUpdating: true);
    try {
      final result = await _updateAvatarUseCase.execute(
        avatarPresetId: 'custom_image',
        avatarUrl: imageUrlOrPath,
      );
      state = ProfileLoaded(
        profile: result,
        successMessage: 'Custom profile picture updated',
      );
      return true;
    } catch (e) {
      state = currentState.copyWith(
        isUpdating: false,
        errorMessage: 'Failed to upload photo: $e',
      );
      return false;
    }
  }

  Future<bool> removeAvatar() async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return false;

    state = currentState.copyWith(isUpdating: true);
    try {
      final result = await _updateAvatarUseCase.execute(
        avatarPresetId: 'preset_botanical',
        avatarUrl: '',
      );
      state = ProfileLoaded(
        profile: result,
        successMessage: 'Avatar reset to default',
      );
      return true;
    } catch (e) {
      state = currentState.copyWith(
        isUpdating: false,
        errorMessage: 'Failed to reset avatar: $e',
      );
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return false;

    state = currentState.copyWith(isUpdating: true);
    try {
      final success = await _changePasswordUseCase.execute(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (success) {
        state = currentState.copyWith(
          isUpdating: false,
          successMessage: 'Password changed successfully',
        );
        return true;
      } else {
        state = currentState.copyWith(
          isUpdating: false,
          errorMessage: 'Incorrect current password or server rejection',
        );
        return false;
      }
    } catch (e) {
      state = currentState.copyWith(
        isUpdating: false,
        errorMessage: 'Password update error: $e',
      );
      return false;
    }
  }

  Future<void> toggleSoundEffects(bool enabled) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return;

    try {
      final result = await _updatePreferencesUseCase.execute(
        soundEnabled: enabled,
      );
      state = ProfileLoaded(profile: result);
    } catch (_) {}
  }

  Future<void> toggleHaptics(bool enabled) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return;

    try {
      final result = await _updatePreferencesUseCase.execute(
        hapticsEnabled: enabled,
      );
      state = ProfileLoaded(profile: result);
    } catch (_) {}
  }

  Future<bool> deleteAccount(String confirmationCode) async {
    try {
      final currentProfile = (state is ProfileLoaded) ? (state as ProfileLoaded).profile : null;
      final userId = currentProfile?.id;
      final success = await _deleteAccountUseCase.execute(
        confirmationCode: confirmationCode,
        userId: userId,
      );
      if (success) {
        state = const ProfileDeleted();
        return true;
      }
      return false;
    } catch (e) {
      final currentState = state;
      if (currentState is ProfileLoaded) {
        state = currentState.copyWith(
          errorMessage: 'Account deletion failed: $e',
        );
      }
      return false;
    }
  }
}

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>((ref) {
  final controller = ProfileController(
    getProfileUseCase: ref.watch(getProfileUseCaseProvider),
    updateProfileUseCase: ref.watch(updateProfileUseCaseProvider),
    updateAvatarUseCase: ref.watch(updateAvatarUseCaseProvider),
    changePasswordUseCase: ref.watch(changePasswordUseCaseProvider),
    updatePreferencesUseCase: ref.watch(updatePreferencesUseCaseProvider),
    deleteAccountUseCase: ref.watch(deleteAccountUseCaseProvider),
  );

  ref.listen<AuthState>(authControllerProvider, (previous, next) {
    if (next is Authenticated) {
      controller.loadProfile(userId: next.session.user.id, user: next.session.user);
    } else if (next is Unauthenticated) {
      controller.loadProfile(userId: 'guest_ephemeral_user');
    }
  });

  final currentAuth = ref.read(authControllerProvider);
  if (currentAuth is Authenticated) {
    controller.loadProfile(userId: currentAuth.session.user.id, user: currentAuth.session.user);
  }

  return controller;
});
