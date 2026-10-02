class StudentProfile {
  final String id;
  final String name;
  final String email;
  final String rollNo;
  final String university;
  final String major;
  final String academicYear;
  final String semester;
  final String bio;
  final String avatarUrl;
  final String avatarPresetId;
  final bool soundEffectsEnabled;
  final bool hapticFeedbackEnabled;
  final double focusHours;
  final int sparksBalance;
  final int completedTasks;
  final int currentStreak;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const StudentProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.rollNo,
    required this.university,
    required this.major,
    this.academicYear = 'Senior Year',
    this.semester = 'Semester 7',
    this.bio = 'Software Engineering Scholar | Focused on Distributed Systems & AI',
    this.avatarUrl = '',
    this.avatarPresetId = 'preset_botanical',
    this.soundEffectsEnabled = true,
    this.hapticFeedbackEnabled = true,
    this.focusHours = 18.5,
    this.sparksBalance = 1240,
    this.completedTasks = 42,
    this.currentStreak = 7,
    this.isVerified = true,
    this.createdAt,
    this.updatedAt,
  });

  StudentProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? rollNo,
    String? university,
    String? major,
    String? academicYear,
    String? semester,
    String? bio,
    String? avatarUrl,
    String? avatarPresetId,
    bool? soundEffectsEnabled,
    bool? hapticFeedbackEnabled,
    double? focusHours,
    int? sparksBalance,
    int? completedTasks,
    int? currentStreak,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      rollNo: rollNo ?? this.rollNo,
      university: university ?? this.university,
      major: major ?? this.major,
      academicYear: academicYear ?? this.academicYear,
      semester: semester ?? this.semester,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarPresetId: avatarPresetId ?? this.avatarPresetId,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      hapticFeedbackEnabled:
          hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
      focusHours: focusHours ?? this.focusHours,
      sparksBalance: sparksBalance ?? this.sparksBalance,
      completedTasks: completedTasks ?? this.completedTasks,
      currentStreak: currentStreak ?? this.currentStreak,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory StudentProfile.initial() {
    return const StudentProfile(
      id: 'usr_ptut_042',
      name: 'Zain Ul Abedin',
      email: 'f21-bse-042@ptut.edu.pk',
      rollNo: 'PTUT-F21-BSE-042',
      university: 'Punjab Tianjin University of Technology',
      major: 'BS Software Engineering Technology',
      academicYear: 'Final Year (2021-2025)',
      semester: 'Semester 7',
      bio: 'Software Engineering Scholar | Focused on Distributed Systems & AI',
      avatarUrl: '',
      avatarPresetId: 'preset_botanical',
      soundEffectsEnabled: true,
      hapticFeedbackEnabled: true,
      focusHours: 18.5,
      sparksBalance: 1240,
      completedTasks: 42,
      currentStreak: 7,
      isVerified: true,
    );
  }
}
