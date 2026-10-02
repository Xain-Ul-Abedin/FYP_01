import 'package:dio/dio.dart';
import '../models/academic_module_model.dart';
import '../models/habit_item_model.dart';
import '../models/home_summary_model.dart';

abstract class HomeRemoteDataSource {
  Future<HomeSummaryModel> getHomeSummary();
  Future<HabitItemModel> toggleHabit({required String habitId, required bool isDone});
  Future<HabitItemModel> addHabit({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
  });
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio dio;
  final String baseUrl;

  HomeRemoteDataSourceImpl({
    required this.dio,
    this.baseUrl = 'https://syncra-api.vercel.app/api/student',
  });

  @override
  Future<HomeSummaryModel> getHomeSummary() async {
    try {
      final response = await dio.get('$baseUrl/summary');
      if (response.statusCode == 200 && response.data != null) {
        return HomeSummaryModel.fromJson(response.data);
      }
    } catch (_) {
      // Deterministic zero-cost fallback
    }

    return const HomeSummaryModel(
      studentName: 'Zain-Ul-Abedin',
      rollNo: '24-ST-038',
      university: 'Punjab Tianjin University of Technology',
      sparksBalance: 250,
      currentStreak: 14,
      streakShields: 1,
      dailyGoalPercentage: 75,
      completedHabitsCount: 3,
      totalHabitsCount: 4,
      weekDayStatuses: [true, true, true, true, false, false, false],
      habits: [
        HabitItemModel(
          id: 'h_01',
          title: 'Algorithms Problem Set',
          category: 'Academic',
          streakDays: 14,
          isDone: true,
          targetDurationMinutes: 45,
          iconName: 'code',
        ),
        HabitItemModel(
          id: 'h_02',
          title: 'Hydration Goal (2.5L)',
          category: 'Health',
          streakDays: 21,
          isDone: true,
          targetDurationMinutes: 15,
          iconName: 'water',
        ),
        HabitItemModel(
          id: 'h_03',
          title: 'Deep Work Session (45m)',
          category: 'Focus',
          streakDays: 14,
          isDone: true,
          targetDurationMinutes: 45,
          iconName: 'timer',
        ),
        HabitItemModel(
          id: 'h_04',
          title: 'Evening Reflection & Notes',
          category: 'Mindfulness',
          streakDays: 8,
          isDone: false,
          targetDurationMinutes: 20,
          iconName: 'note',
        ),
      ],
      academicModules: [
        AcademicModuleModel(
          id: 'm_01',
          title: 'Coursework Sprints',
          subtitle: 'Active Deadlines',
          countText: '3 Tasks',
          category: 'Deliverables',
          badgeText: 'DUE SOON',
          accentColorHex: 0xFFFF8A80, // Soft Salmon/Peach
          iconKey: 'assignment',
        ),
        AcademicModuleModel(
          id: 'm_02',
          title: 'Timetable Radar',
          subtitle: '75% Limit Guard',
          countText: '85% Safe',
          category: 'Attendance',
          badgeText: 'SECURE',
          accentColorHex: 0xFF81D4FA, // Sky Blue
          iconKey: 'schedule',
        ),
        AcademicModuleModel(
          id: 'm_03',
          title: 'Daily Velocity',
          subtitle: 'Synchronized Habits',
          countText: '4 Active',
          category: 'Habits',
          badgeText: 'ON TRACK',
          accentColorHex: 0xFFC7E298, // Matcha Lime
          iconKey: 'speed',
        ),
        AcademicModuleModel(
          id: 'm_04',
          title: 'Study Squads',
          subtitle: 'Team Contracts',
          countText: '2 Teams',
          category: 'Collaboration',
          badgeText: 'SYNCED',
          accentColorHex: 0xFFCE93D8, // Soft Lavender
          iconKey: 'groups',
        ),
      ],
      heroSprintTitle: 'Coursework Sprint: Finals Prep',
      heroSprintSubtitle: '3 milestones due in 4 days • Sync with Squad',
    );
  }

  @override
  Future<HabitItemModel> toggleHabit({
    required String habitId,
    required bool isDone,
  }) async {
    try {
      final response = await dio.post(
        '$baseUrl/habits/toggle',
        data: {'habitId': habitId, 'isDone': isDone},
      );
      if (response.statusCode == 200 && response.data != null) {
        return HabitItemModel.fromJson(response.data);
      }
    } catch (_) {}

    return HabitItemModel(
      id: habitId,
      title: 'Synchronized Habit',
      category: 'General',
      streakDays: isDone ? 15 : 14,
      isDone: isDone,
      targetDurationMinutes: 25,
    );
  }

  @override
  Future<HabitItemModel> addHabit({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
  }) async {
    try {
      final response = await dio.post(
        '$baseUrl/habits/create',
        data: {
          'title': title,
          'category': category,
          'targetDurationMinutes': targetDurationMinutes,
        },
      );
      if (response.statusCode == 201 && response.data != null) {
        return HabitItemModel.fromJson(response.data);
      }
    } catch (_) {}

    return HabitItemModel(
      id: 'h_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      streakDays: 1,
      isDone: false,
      targetDurationMinutes: targetDurationMinutes,
    );
  }
}
