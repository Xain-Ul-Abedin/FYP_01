import '../../domain/entities/student_profile.dart';

class StudentProfileModel extends StudentProfile {
  const StudentProfileModel({
    required super.id,
    required super.name,
    required super.email,
    required super.rollNo,
    required super.university,
    required super.major,
    super.academicYear,
    super.semester,
    super.bio,
    super.avatarUrl,
    super.avatarPresetId,
    super.soundEffectsEnabled,
    super.hapticFeedbackEnabled,
    super.focusHours,
    super.sparksBalance,
    super.completedTasks,
    super.currentStreak,
    super.isVerified,
    super.createdAt,
    super.updatedAt,
  });

  factory StudentProfileModel.fromEntity(StudentProfile entity) {
    return StudentProfileModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      rollNo: entity.rollNo,
      university: entity.university,
      major: entity.major,
      academicYear: entity.academicYear,
      semester: entity.semester,
      bio: entity.bio,
      avatarUrl: entity.avatarUrl,
      avatarPresetId: entity.avatarPresetId,
      soundEffectsEnabled: entity.soundEffectsEnabled,
      hapticFeedbackEnabled: entity.hapticFeedbackEnabled,
      focusHours: entity.focusHours,
      sparksBalance: entity.sparksBalance,
      completedTasks: entity.completedTasks,
      currentStreak: entity.currentStreak,
      isVerified: entity.isVerified,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? 'usr_ptut_042',
      name: json['name'] as String? ?? 'Zain Ul Abedin',
      email: json['email'] as String? ?? 'f21-bse-042@ptut.edu.pk',
      rollNo: json['rollNo'] as String? ?? 'PTUT-F21-BSE-042',
      university: json['university'] as String? ??
          'Punjab Tianjin University of Technology',
      major: json['major'] as String? ?? 'BS Software Engineering Technology',
      academicYear: json['academicYear'] as String? ?? 'Senior Year',
      semester: json['semester'] as String? ?? 'Semester 7',
      bio: json['bio'] as String? ??
          'Software Engineering Scholar | Focused on Distributed Systems & AI',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      avatarPresetId: json['avatarPresetId'] as String? ?? 'preset_botanical',
      soundEffectsEnabled: json['soundEffectsEnabled'] as bool? ?? true,
      hapticFeedbackEnabled: json['hapticFeedbackEnabled'] as bool? ?? true,
      focusHours: (json['focusHours'] as num?)?.toDouble() ?? 18.5,
      sparksBalance: (json['sparksBalance'] as num?)?.toInt() ?? 1240,
      completedTasks: (json['completedTasks'] as num?)?.toInt() ?? 42,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 7,
      isVerified: json['isVerified'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  factory StudentProfileModel.fromMap(Map<String, dynamic> map) {
    return StudentProfileModel(
      id: map['id'] as String? ?? 'usr_ptut_042',
      name: map['name'] as String? ?? 'Zain Ul Abedin',
      email: map['email'] as String? ?? 'f21-bse-042@ptut.edu.pk',
      rollNo: map['roll_no'] as String? ?? map['rollNo'] as String? ?? 'PTUT-F21-BSE-042',
      university: map['university'] as String? ?? 'Punjab Tianjin University of Technology',
      major: map['major'] as String? ?? 'Software Engineering Technology',
      academicYear: map['academic_year'] as String? ?? map['academicYear'] as String? ?? '4th Year',
      semester: map['semester'] as String? ?? '4th Semester',
      bio: map['bio'] as String? ?? '',
      avatarUrl: map['custom_avatar_url'] as String? ?? map['avatarUrl'] as String? ?? '',
      avatarPresetId: map['avatar_preset_id'] as String? ?? map['avatarPresetId'] as String? ?? 'pfp_glass_bubble_01',
      soundEffectsEnabled: map['sound_effects_enabled'] as bool? ?? map['soundEffectsEnabled'] as bool? ?? true,
      hapticFeedbackEnabled: map['haptic_feedback_enabled'] as bool? ?? map['hapticFeedbackEnabled'] as bool? ?? true,
      focusHours: (map['focus_hours'] as num?)?.toDouble() ?? (map['focusHours'] as num?)?.toDouble() ?? 0.0,
      sparksBalance: (map['sparks_balance'] as num?)?.toInt() ?? (map['sparksBalance'] as num?)?.toInt() ?? 100,
      completedTasks: (map['completed_tasks'] as num?)?.toInt() ?? (map['completedTasks'] as num?)?.toInt() ?? 0,
      currentStreak: (map['current_streak'] as num?)?.toInt() ?? (map['currentStreak'] as num?)?.toInt() ?? 0,
      isVerified: map['is_verified'] as bool? ?? map['isVerified'] as bool? ?? false,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'] as String) : null,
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
      'academicYear': academicYear,
      'semester': semester,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'avatarPresetId': avatarPresetId,
      'soundEffectsEnabled': soundEffectsEnabled,
      'hapticFeedbackEnabled': hapticFeedbackEnabled,
      'focusHours': focusHours,
      'sparksBalance': sparksBalance,
      'completedTasks': completedTasks,
      'currentStreak': currentStreak,
      'isVerified': isVerified,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
