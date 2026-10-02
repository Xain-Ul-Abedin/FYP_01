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
    required this.habits,
    required this.academicModules,
    this.heroSprintTitle = 'Coursework Sprint: Finals Prep',
    this.heroSprintSubtitle = '3 milestones due in 4 days • Sync with Squad',
  });

  List<AcademicModule> get modules => academicModules;
  String get upcomingTaskTitle => heroSprintTitle;
  String get upcomingTaskSubtitle => heroSprintSubtitle;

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
    List<HabitItem>? habits,
    List<AcademicModule>? academicModules,
    String? heroSprintTitle,
    String? heroSprintSubtitle,
  }) {
    return HomeSummary(
      studentName: studentName ?? this.studentName,
      rollNo: rollNo ?? this.rollNo,
      university: university ?? this.university,
      sparksBalance: sparksBalance ?? this.sparksBalance,
      currentStreak: currentStreak ?? this.currentStreak,
      streakShields: streakShields ?? this.streakShields,
      dailyGoalPercentage: dailyGoalPercentage ?? this.dailyGoalPercentage,
      completedHabitsCount: completedHabitsCount ?? this.completedHabitsCount,
      totalHabitsCount: totalHabitsCount ?? this.totalHabitsCount,
      weekDayStatuses: weekDayStatuses ?? this.weekDayStatuses,
      habits: habits ?? this.habits,
      academicModules: academicModules ?? this.academicModules,
      heroSprintTitle: heroSprintTitle ?? this.heroSprintTitle,
      heroSprintSubtitle: heroSprintSubtitle ?? this.heroSprintSubtitle,
    );
  }
}
