/// Domain Entity: Student User (Immutable Domain Model)
class StudentUser {
  final String id;
  final String name;
  final String email;
  final String rollNo;
  final String university;
  final String major;
  final String batch;
  final String role;
  final bool isVerified;
  final String token;
  final int sparksBalance;
  final int currentStreak;
  final int streakShields;
  final bool isGuest;

  const StudentUser({
    required this.id,
    required this.name,
    required this.email,
    required this.rollNo,
    required this.university,
    required this.major,
    this.batch = '24-SET-Fall',
    this.role = 'student',
    this.isVerified = false,
    this.token = '',
    this.sparksBalance = 250,
    this.currentStreak = 0,
    this.streakShields = 1,
    this.isGuest = false,
  });

  String get fullName => name;

  /// Guest Factory
  factory StudentUser.guest() {
    return const StudentUser(
      id: 'guest_local_01',
      name: 'Guest Scholar',
      email: 'guest@syncra.local',
      rollNo: 'GUEST-001',
      university: 'Punjab Tianjin University of Technology',
      major: 'Software Engineering Technology',
      role: 'student',
      isVerified: true,
      token: 'guest_session_token',
      sparksBalance: 100,
      currentStreak: 0,
      streakShields: 1,
      isGuest: true,
    );
  }

  StudentUser copyWith({
    String? id,
    String? name,
    String? email,
    String? rollNo,
    String? university,
    String? major,
    String? batch,
    String? role,
    bool? isVerified,
    String? token,
    int? sparksBalance,
    int? currentStreak,
    int? streakShields,
    bool? isGuest,
  }) {
    return StudentUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      rollNo: rollNo ?? this.rollNo,
      university: university ?? this.university,
      major: major ?? this.major,
      batch: batch ?? this.batch,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      token: token ?? this.token,
      sparksBalance: sparksBalance ?? this.sparksBalance,
      currentStreak: currentStreak ?? this.currentStreak,
      streakShields: streakShields ?? this.streakShields,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}
