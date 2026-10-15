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
    super.dailyStudyHours,
    required super.habits,
    required super.academicModules,
    super.heroSprintTitle,
    super.heroSprintSubtitle,
  });

  factory HomeSummaryModel.fromEntity(HomeSummary entity) {
    return HomeSummaryModel(
      studentName: entity.studentName,
      rollNo: entity.rollNo,
      university: entity.university,
      sparksBalance: entity.sparksBalance,
      currentStreak: entity.currentStreak,
      streakShields: entity.streakShields,
      dailyGoalPercentage: entity.dailyGoalPercentage,
      completedHabitsCount: entity.completedHabitsCount,
      totalHabitsCount: entity.totalHabitsCount,
      weekDayStatuses: entity.weekDayStatuses,
      dailyStudyHours: entity.dailyStudyHours,
      habits: entity.habits.map((h) => h is HabitItemModel ? h : HabitItemModel.fromEntity(h)).toList(),
      academicModules: entity.academicModules.map((m) => m is AcademicModuleModel ? m : AcademicModuleModel(
        id: m.id,
        title: m.title,
        subtitle: m.subtitle,
        countText: m.countText,
        category: m.category,
        badgeText: m.badgeText,
        accentColorHex: m.accentColorHex,
        iconKey: m.iconKey,
      )).toList(),
      heroSprintTitle: entity.heroSprintTitle,
      heroSprintSubtitle: entity.heroSprintSubtitle,
    );
  }

  factory HomeSummaryModel.demo() => HomeSummaryModel.fromEntity(HomeSummary.demo());

  factory HomeSummaryModel.empty({
    required String studentName,
    required String rollNo,
    required String university,
    int sparksBalance = 0,
  }) =>
      HomeSummaryModel.fromEntity(
        HomeSummary.empty(
          studentName: studentName,
          rollNo: rollNo,
          university: university,
          sparksBalance: sparksBalance,
        ),
      );

  factory HomeSummaryModel.fromJson(Map<String, dynamic> json) {
    final habitsList = (json['habits'] as List<dynamic>?)
            ?.map((h) => HabitItemModel.fromJson(h as Map<String, dynamic>))
            .toList() ??
        [];

    final streakVal = json['currentStreak'] as int? ?? 0;

    final modulesList = (json['academicModules'] as List<dynamic>?)
            ?.map((m) => AcademicModuleModel.fromJson(m as Map<String, dynamic>))
            .toList() ??
        HomeSummary.buildAcademicModules(habits: habitsList, currentStreak: streakVal);

    final weekDays = (json['weekDayStatuses'] as List<dynamic>?)
            ?.map((w) => w == true)
            .toList() ??
        [false, false, false, false, false, false, false];

    final studyHoursList = (json['dailyStudyHours'] as List<dynamic>?)
            ?.map((h) => (h as num).toDouble())
            .toList() ??
        _computeDefaultStudyHours(habitsList, weekDays);

    return HomeSummaryModel(
      studentName: json['studentName'] ?? 'Student Scholar',
      rollNo: json['rollNo'] ?? 'Verified Scholar',
      university: json['university'] ?? 'University Campus',
      sparksBalance: json['sparksBalance'] ?? 0,
      currentStreak: streakVal,
      streakShields: json['streakShields'] ?? 0,
      dailyGoalPercentage: json['dailyGoalPercentage'] ??
          (habitsList.isEmpty ? 0 : ((habitsList.where((h) => h.isDone).length / habitsList.length) * 100).round()),
      completedHabitsCount: json['completedHabitsCount'] ?? habitsList.where((h) => h.isDone).length,
      totalHabitsCount: json['totalHabitsCount'] ?? habitsList.length,
      weekDayStatuses: weekDays,
      dailyStudyHours: studyHoursList,
      habits: habitsList,
      academicModules: modulesList,
      heroSprintTitle: json['heroSprintTitle'] ?? 'Coursework Sprint',
      heroSprintSubtitle: json['heroSprintSubtitle'] ?? 'Sync with Squad',
    );
  }

  static List<double> _computeDefaultStudyHours(List<HabitItemModel> habits, List<bool> weekDays) {
    final totalCompletedMinutes = habits
        .where((h) => h.isDone)
        .fold<int>(0, (sum, h) => sum + h.targetDurationMinutes);
    final hoursToday = totalCompletedMinutes > 0 ? (totalCompletedMinutes / 60.0) : 0.0;

    final todayIndex = DateTime.now().weekday - 1; // 0 = Mon, 6 = Sun
    final hours = List<double>.filled(7, 0.0);
    for (int i = 0; i < 7; i++) {
      if (i == todayIndex) {
        hours[i] = double.parse(hoursToday.toStringAsFixed(1));
      } else if (i < todayIndex && weekDays[i]) {
        hours[i] = double.parse((totalCompletedMinutes > 0 ? (totalCompletedMinutes / 60.0) : 0.0).toStringAsFixed(1));
      }
    }
    return hours;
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
      'dailyStudyHours': dailyStudyHours,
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
