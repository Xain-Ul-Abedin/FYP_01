import '../../domain/entities/student_user.dart';

class StudentUserModel extends StudentUser {
  const StudentUserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.rollNo,
    required super.university,
    required super.major,
    super.batch,
    super.role,
    super.isVerified,
    super.token,
    super.sparksBalance,
    super.currentStreak,
    super.streakShields,
    super.isGuest,
  });

  factory StudentUserModel.fromJson(Map<String, dynamic> json) {
    return StudentUserModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      rollNo: json['rollNo'] ?? json['student_id'] ?? '',
      university: json['university'] ?? json['university_name'] ?? 'Punjab Tianjin University of Technology',
      major: json['major'] ?? json['academic_major'] ?? 'Software Engineering Technology',
      batch: json['batch'] ?? json['academic_year'] ?? '24-SET-Fall',
      role: json['role'] ?? 'student',
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
      token: json['token'] ?? '',
      sparksBalance: json['sparksBalance'] ?? json['sparks_balance'] ?? 250,
      currentStreak: json['currentStreak'] ?? json['current_streak'] ?? 0,
      streakShields: json['streakShields'] ?? json['streak_shields'] ?? 1,
      isGuest: json['isGuest'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'rollNo': rollNo,
      'university': university,
      'major': major,
      'batch': batch,
      'role': role,
      'isVerified': isVerified,
      'token': token,
      'sparksBalance': sparksBalance,
      'currentStreak': currentStreak,
      'streakShields': streakShields,
      'isGuest': isGuest,
    };
  }

  factory StudentUserModel.fromEntity(StudentUser user) {
    return StudentUserModel(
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
    );
  }
}
