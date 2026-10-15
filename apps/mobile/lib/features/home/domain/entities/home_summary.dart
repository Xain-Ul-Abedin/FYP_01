import 'academic_module.dart';
import 'habit_item.dart';

/// Domain Entity: Home Summary (Aggregates all Home screen telemetry and widgets)
class HomeSummary {
  final String studentName;
  final String rollNo;
  final String university;
  final int sparksBalance;
  final int currentStreak;
  final int streakShields;
  final int dailyGoalPercentage;
  final int completedHabitsCount;
  final int totalHabitsCount;
  final List<bool> weekDayStatuses; // 7 days Mon..Sun
  final List<double> dailyStudyHours; // 7 days Mon..Sun (Hours completed)
  final List<HabitItem> habits;
  final List<AcademicModule> academicModules;
  final String heroSprintTitle;
  final String heroSprintSubtitle;

  const HomeSummary({
    required this.studentName,
    required this.rollNo,
    required this.university,
    required this.sparksBalance,
    required this.currentStreak,
    required this.streakShields,
    required this.dailyGoalPercentage,
    required this.completedHabitsCount,
    required this.totalHabitsCount,
    required this.weekDayStatuses,
    this.dailyStudyHours = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    required this.habits,
    required this.academicModules,
    this.heroSprintTitle = 'Coursework Sprint: Finals Prep',
    this.heroSprintSubtitle = '3 milestones due in 4 days • Sync with Squad',
  });

  List<AcademicModule> get modules => academicModules;
  String get upcomingTaskTitle => heroSprintTitle;
  String get upcomingTaskSubtitle => heroSprintSubtitle;

  /// Helper to dynamically compute all 4 living academic modules
  static List<AcademicModule> buildAcademicModules({
    required List<HabitItem> habits,
    required int currentStreak,
  }) {
    final pendingCount = habits.where((h) => !h.isCompleted).length;
    final speedMultiplier = currentStreak >= 30
        ? '2.0'
        : currentStreak >= 14
            ? '1.5'
            : currentStreak >= 7
                ? '1.2'
                : currentStreak > 0
                    ? '1.1'
                    : '0';

    return [
      AcademicModule(
        id: 'm_01',
        title: 'Coursework Sprints',
        subtitle: 'Active Syllabi',
        countText: pendingCount > 0 ? '$pendingCount Tasks' : 'All Clear',
        category: 'Deliverables',
        badgeText: pendingCount > 0 ? '$pendingCount ACTIVE' : 'ALL CLEAR',
        accentColorHex: 0xFFFF8A80,
        iconKey: 'assignment',
      ),
      const AcademicModule(
        id: 'm_02',
        title: 'Timetable Radar',
        subtitle: '75% Limit Guard',
        countText: 'Class Schedule',
        category: 'Attendance',
        badgeText: 'AI PARSER',
        accentColorHex: 0xFF81D4FA,
        iconKey: 'schedule',
      ),
      AcademicModule(
        id: 'm_03',
        title: 'Daily Velocity',
        subtitle: 'Momentum Index',
        countText: currentStreak > 0 ? '$currentStreak Day Streak' : '0 Days',
        category: 'Habits',
        badgeText: currentStreak > 0 ? '${speedMultiplier}x SPEED' : '0x SPEED',
        accentColorHex: 0xFFA8CF80,
        iconKey: 'trending_up',
      ),
      const AcademicModule(
        id: 'm_04',
        title: 'Study Squads',
        subtitle: 'Peer Accountability',
        countText: 'Campus Pods',
        category: 'Squads',
        badgeText: 'CAMPUS RADAR',
        accentColorHex: 0xFFCE93D8,
        iconKey: 'group',
      ),
    ];
  }

  HomeSummary copyWith({
    String? studentName,
    String? rollNo,
    String? university,
    int? sparksBalance,
    int? currentStreak,
    int? streakShields,
    int? dailyGoalPercentage,
    int? completedHabitsCount,
    int? totalHabitsCount,
    List<bool>? weekDayStatuses,
    List<double>? dailyStudyHours,
    List<HabitItem>? habits,
    List<AcademicModule>? academicModules,
    String? heroSprintTitle,
    String? heroSprintSubtitle,
  }) {
    final updatedHabits = habits ?? this.habits;
    final updatedStreak = currentStreak ?? this.currentStreak;

    return HomeSummary(
      studentName: studentName ?? this.studentName,
      rollNo: rollNo ?? this.rollNo,
      university: university ?? this.university,
      sparksBalance: sparksBalance ?? this.sparksBalance,
      currentStreak: updatedStreak,
      streakShields: streakShields ?? this.streakShields,
      dailyGoalPercentage: dailyGoalPercentage ?? this.dailyGoalPercentage,
      completedHabitsCount: completedHabitsCount ?? this.completedHabitsCount,
      totalHabitsCount: totalHabitsCount ?? this.totalHabitsCount,
      weekDayStatuses: weekDayStatuses ?? this.weekDayStatuses,
      dailyStudyHours: dailyStudyHours ?? this.dailyStudyHours,
      habits: updatedHabits,
      academicModules: academicModules ??
          buildAcademicModules(
            habits: updatedHabits,
            currentStreak: updatedStreak,
          ),
      heroSprintTitle: heroSprintTitle ?? this.heroSprintTitle,
      heroSprintSubtitle: heroSprintSubtitle ?? this.heroSprintSubtitle,
    );
  }

  /// Demo Home Summary (Zain Ul Abedin with full preview stats)
  factory HomeSummary.demo() {
    const demoHabits = [
      HabitItem(
        id: 'h_01',
        title: 'Algorithms Problem Set',
        category: 'Study',
        streakDays: 14,
        isDone: true,
        targetDurationMinutes: 45,
        iconName: 'code',
      ),
      HabitItem(
        id: 'h_02',
        title: 'Distributed Systems Lab',
        category: 'Coding',
        streakDays: 21,
        isDone: true,
        targetDurationMinutes: 60,
        iconName: 'terminal',
      ),
      HabitItem(
        id: 'h_03',
        title: 'Architecture Review (50m)',
        category: 'Revision',
        streakDays: 14,
        isDone: true,
        targetDurationMinutes: 50,
        iconName: 'timer',
      ),
      HabitItem(
        id: 'h_04',
        title: 'Campus Walk & Hydration',
        category: 'Wellness',
        streakDays: 8,
        isDone: false,
        targetDurationMinutes: 20,
        iconName: 'favorite',
      ),
    ];

    return HomeSummary(
      studentName: 'Zain Ul Abedin',
      rollNo: 'PTUT-F21-BSE-042',
      university: 'Punjab Tianjin University of Technology',
      sparksBalance: 2450,
      currentStreak: 14,
      streakShields: 2,
      dailyGoalPercentage: 75,
      completedHabitsCount: 3,
      totalHabitsCount: 4,
      weekDayStatuses: const [true, true, true, true, false, false, false],
      dailyStudyHours: const [2.5, 3.0, 2.0, 2.75, 0.0, 0.0, 0.0],
      habits: demoHabits,
      academicModules: buildAcademicModules(habits: demoHabits, currentStreak: 14),
      heroSprintTitle: 'Coursework Sprint: Finals Prep',
      heroSprintSubtitle: '3 milestones due in 4 days • Sync with Squad',
    );
  }

  /// Fresh Empty Baseline for newly registered student or guest
  factory HomeSummary.empty({
    required String studentName,
    required String rollNo,
    required String university,
    int sparksBalance = 0,
  }) {
    return HomeSummary(
      studentName: studentName,
      rollNo: rollNo,
      university: university,
      sparksBalance: sparksBalance,
      currentStreak: 0,
      streakShields: 0,
      dailyGoalPercentage: 0,
      completedHabitsCount: 0,
      totalHabitsCount: 0,
      weekDayStatuses: const [false, false, false, false, false, false, false],
      dailyStudyHours: const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
      habits: const [],
      academicModules: buildAcademicModules(habits: const [], currentStreak: 0),
      heroSprintTitle: 'Welcome to Syncra',
      heroSprintSubtitle: 'Tap + below to create your first academic habit',
    );
  }

  /// Default fallback
  factory HomeSummary.initial() => HomeSummary.demo();
}
