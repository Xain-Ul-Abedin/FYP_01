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
    this.batch = '1st Semester',
    this.role = 'student',
    this.isVerified = false,
    this.token = '',
    this.sparksBalance = 0,
    this.currentStreak = 0,
    this.streakShields = 0,
    this.isGuest = false,
  });

  String get fullName => name;

  /// Guest Factory (Ephemeral Sandbox)
  factory StudentUser.guest() {
    return const StudentUser(
      id: 'guest_ephemeral_user',
      name: 'Guest Scholar',
      email: 'guest@syncra.local',
      rollNo: 'GUEST-SYNCRA',
      university: 'Syncra Open Academy',
      major: 'Autonomous Studies',
      batch: 'Open Guest',
      role: 'guest',
      isVerified: true,
      token: 'guest_session_token',
      sparksBalance: 0,
      currentStreak: 0,
      streakShields: 0,
      isGuest: true,
    );
  }

  /// Demo Factory (PTUT Sandbox Benchmark)
  factory StudentUser.demo() {
    return const StudentUser(
      id: 'usr_ptut_042',
      name: 'Zain Ul Abedin',
      email: 'f21-bse-042@ptut.edu.pk',
      rollNo: 'PTUT-F21-BSE-042',
      university: 'Punjab Tianjin University of Technology',
      major: 'BS Software Engineering Technology',
      batch: '21-BSE-Fall',
      role: 'student',
      isVerified: true,
      token: 'demo_session_token_ptut_042',
      sparksBalance: 2450,
      currentStreak: 14,
      streakShields: 2,
      isGuest: false,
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
