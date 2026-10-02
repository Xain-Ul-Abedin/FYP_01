import '../../domain/entities/home_summary.dart';
import 'academic_module_model.dart';
import 'habit_item_model.dart';

class HomeSummaryModel extends HomeSummary {
  const HomeSummaryModel({
    required super.studentName,
    required super.rollNo,
    required super.university,
    required super.sparksBalance,
    required super.currentStreak,
    required super.streakShields,
    required super.dailyGoalPercentage,
    required super.completedHabitsCount,
    required super.totalHabitsCount,
    required super.weekDayStatuses,
    required super.habits,
    required super.academicModules,
    super.heroSprintTitle,
    super.heroSprintSubtitle,
  });

  factory HomeSummaryModel.fromJson(Map<String, dynamic> json) {
    final habitsList = (json['habits'] as List<dynamic>?)
            ?.map((h) => HabitItemModel.fromJson(h as Map<String, dynamic>))
            .toList() ??
        [];

    final modulesList = (json['academicModules'] as List<dynamic>?)
            ?.map((m) => AcademicModuleModel.fromJson(m as Map<String, dynamic>))
            .toList() ??
        [];

    final weekDays = (json['weekDayStatuses'] as List<dynamic>?)
            ?.map((w) => w == true)
            .toList() ??
        [true, true, true, true, false, false, false];

    return HomeSummaryModel(
      studentName: json['studentName'] ?? 'Zain-Ul-Abedin',
      rollNo: json['rollNo'] ?? '24-ST-038',
      university: json['university'] ?? 'Punjab Tianjin University of Technology',
      sparksBalance: json['sparksBalance'] ?? 250,
      currentStreak: json['currentStreak'] ?? 14,
      streakShields: json['streakShields'] ?? 1,
      dailyGoalPercentage: json['dailyGoalPercentage'] ?? 75,
      completedHabitsCount: json['completedHabitsCount'] ?? habitsList.where((h) => h.isDone).length,
      totalHabitsCount: json['totalHabitsCount'] ?? habitsList.length,
      weekDayStatuses: weekDays,
      habits: habitsList,
      academicModules: modulesList,
      heroSprintTitle: json['heroSprintTitle'] ?? 'Coursework Sprint: Finals Prep',
      heroSprintSubtitle: json['heroSprintSubtitle'] ?? '3 milestones due in 4 days • Sync with Squad',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentName': studentName,
      'rollNo': rollNo,
      'university': university,
      'sparksBalance': sparksBalance,
      'currentStreak': currentStreak,
      'streakShields': streakShields,
      'dailyGoalPercentage': dailyGoalPercentage,
      'completedHabitsCount': completedHabitsCount,
      'totalHabitsCount': totalHabitsCount,
      'weekDayStatuses': weekDayStatuses,
      'habits': habits
          .map((h) => (h is HabitItemModel ? h : HabitItemModel.fromEntity(h)).toJson())
          .toList(),
      'academicModules': academicModules
          .map((m) => (m is AcademicModuleModel ? m : AcademicModuleModel(
                id: m.id,
                title: m.title,
                subtitle: m.subtitle,
                countText: m.countText,
                category: m.category,
                badgeText: m.badgeText,
                accentColorHex: m.accentColorHex,
                iconKey: m.iconKey,
              )).toJson())
          .toList(),
      'heroSprintTitle': heroSprintTitle,
      'heroSprintSubtitle': heroSprintSubtitle,
    };
  }
}
