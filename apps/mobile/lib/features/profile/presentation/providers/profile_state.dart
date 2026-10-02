import '../../domain/entities/student_profile.dart';

sealed class ProfileState {
  const ProfileState();
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  final StudentProfile profile;
  final bool isUpdating;
  final String? successMessage;
  final String? errorMessage;

  const ProfileLoaded({
    required this.profile,
    this.isUpdating = false,
    this.successMessage,
    this.errorMessage,
  });

  ProfileLoaded copyWith({
    StudentProfile? profile,
    bool? isUpdating,
    String? successMessage,
    String? errorMessage,
  }) {
    return ProfileLoaded(
      profile: profile ?? this.profile,
      isUpdating: isUpdating ?? this.isUpdating,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
}

class ProfileDeleted extends ProfileState {
  const ProfileDeleted();
}
