import '../../domain/entities/auth_session.dart';
import 'student_user_model.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.accessToken,
    required super.refreshToken,
    required super.expiresAt,
    required super.issuedAt,
    required super.user,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;

    return AuthSessionModel(
      accessToken: json['accessToken'] ?? json['token'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString()) ??
              DateTime.now().add(const Duration(days: 7))
          : DateTime.now().add(const Duration(days: 7)),
      issuedAt: json['issuedAt'] != null
          ? DateTime.tryParse(json['issuedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      user: StudentUserModel.fromJson(userJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toIso8601String(),
      'issuedAt': issuedAt.toIso8601String(),
      'user': (user is StudentUserModel)
          ? (user as StudentUserModel).toJson()
          : StudentUserModel(
              id: user.id,
              name: user.name,
              email: user.email,
              rollNo: user.rollNo,
              university: user.university,
              major: user.major,
              batch: user.batch,
              role: user.role,
              isVerified: user.isVerified,
              token: user.token,
              sparksBalance: user.sparksBalance,
              currentStreak: user.currentStreak,
              streakShields: user.streakShields,
              isGuest: user.isGuest,
            ).toJson(),
    };
  }

  factory AuthSessionModel.fromEntity(AuthSession entity) {
    return AuthSessionModel(
      accessToken: entity.accessToken,
      refreshToken: entity.refreshToken,
      expiresAt: entity.expiresAt,
      issuedAt: entity.issuedAt,
      user: entity.user,
    );
  }
}
