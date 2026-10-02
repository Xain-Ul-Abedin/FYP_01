import 'student_user.dart';

/// Domain Entity: Auth Session (Represents active security session and JWT lifecycle)
class AuthSession {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final DateTime issuedAt;
  final StudentUser user;

  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.issuedAt,
    required this.user,
  });

  /// Check if the session is expired or within 60s of expiring
  bool get isExpired {
    return DateTime.now().isAfter(expiresAt.subtract(const Duration(seconds: 60)));
  }

  /// Guest Session Factory
  factory AuthSession.guest() {
    final now = DateTime.now();
    return AuthSession(
      accessToken: 'guest_access_token_${now.millisecondsSinceEpoch}',
      refreshToken: 'guest_refresh_token_${now.millisecondsSinceEpoch}',
      issuedAt: now,
      expiresAt: now.add(const Duration(days: 365)),
      user: StudentUser.guest(),
    );
  }

  AuthSession copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    DateTime? issuedAt,
    StudentUser? user,
  }) {
    return AuthSession(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
      issuedAt: issuedAt ?? this.issuedAt,
      user: user ?? this.user,
    );
  }
}
