import 'dart:math';
import 'package:dio/dio.dart';
import '../../../../core/network/supabase_config.dart';
import '../models/academic_module_model.dart';
import '../models/habit_item_model.dart';
import '../models/home_summary_model.dart';

abstract class HomeRemoteDataSource {
  Future<HomeSummaryModel> getHomeSummary({String? userId});
  Future<HabitItemModel> toggleHabit({required String habitId, required bool isDone, String? userId});
  Future<HabitItemModel> addHabit({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
    String? userId,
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
  Future<HomeSummaryModel> getHomeSummary({String? userId}) async {
    // 1. Ephemeral Guest Mode - Clean 0-State
    if (userId == null || userId.isEmpty || userId == 'guest_ephemeral_user') {
      return HomeSummaryModel.empty(
        studentName: 'Guest Scholar',
        rollNo: 'GUEST-SYNCRA',
        university: 'Syncra Open Academy',
        sparksBalance: 0,
      );
    }

    // 2. Supabase PostgreSQL Queries for Authentic Student
    if (SupabaseConfig.client != null) {
      try {
        final profile = await SupabaseConfig.client!
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle();

        final habitsData = await SupabaseConfig.client!
            .from('habits')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: true);

        final habits = (habitsData as List<dynamic>?)?.map((h) {
          final map = h as Map<String, dynamic>;
          return HabitItemModel(
            id: map['id'] as String? ?? 'h_unknown',
            title: map['title'] as String? ?? 'Habit Sprint',
            category: map['category'] as String? ?? 'Academic',
            streakDays: (map['streak'] as num?)?.toInt() ?? 0,
            isDone: map['is_completed'] as bool? ?? false,
            targetDurationMinutes: (map['target_duration_minutes'] as num?)?.toInt() ?? 25,
          );
        }).toList() ?? [];

        final completedCount = habits.where((h) => h.isDone).length;
        final totalCount = habits.length;
        final dailyGoal = totalCount > 0 ? ((completedCount / totalCount) * 100).round() : 0;

        final studentName = profile?['name'] as String? ?? 'Student Scholar';
        final rollNo = profile?['roll_no'] as String? ?? '';
        final university = profile?['university'] as String? ?? 'Punjab Tianjin University of Technology';
        final sparks = (profile?['sparks_balance'] as num?)?.toInt() ?? 0;
        final streak = (profile?['current_streak'] as num?)?.toInt() ?? 0;
        final shields = (profile?['streak_shields'] as num?)?.toInt() ?? 0;

        return HomeSummaryModel(
          studentName: studentName,
          rollNo: rollNo,
          university: university,
          sparksBalance: sparks,
          currentStreak: streak,
          streakShields: shields,
          dailyGoalPercentage: dailyGoal,
          completedHabitsCount: completedCount,
          totalHabitsCount: totalCount,
          weekDayStatuses: const [false, false, false, false, false, false, false],
          habits: habits,
          academicModules: const [
            AcademicModuleModel(
              id: 'm_01',
              title: 'Coursework Sprints',
              subtitle: 'Class Milestones',
              countText: '0 Tasks',
              category: 'Deliverables',
              badgeText: 'FRESH',
              accentColorHex: 0xFFFF8A80,
              iconKey: 'assignment',
            ),
            AcademicModuleModel(
              id: 'm_02',
              title: 'Timetable Radar',
              subtitle: 'Class Schedules',
              countText: 'Ready',
              category: 'Attendance',
              badgeText: 'SETUP',
              accentColorHex: 0xFF81C784,
              iconKey: 'schedule',
            ),
          ],
          heroSprintTitle: habits.isEmpty ? 'Welcome to Syncra' : 'Daily Academic Sprint',
          heroSprintSubtitle: habits.isEmpty
              ? 'Add your first habit below to kick off your streak'
              : '$completedCount of $totalCount habits completed today',
        );
      } catch (_) {}
    }

    return HomeSummaryModel.empty(
      studentName: 'Student Scholar',
      rollNo: '',
      university: 'Punjab Tianjin University of Technology',
      sparksBalance: 0,
    );
  }

  @override
  Future<HabitItemModel> toggleHabit({
    required String habitId,
    required bool isDone,
    String? userId,
  }) async {
    if (SupabaseConfig.client != null && userId != null && userId.isNotEmpty && userId != 'guest_ephemeral_user') {
      try {
        await SupabaseConfig.client!
            .from('habits')
            .update({'is_completed': isDone})
            .eq('id', habitId)
            .eq('user_id', userId);
      } catch (_) {}
    }

    return HabitItemModel(
      id: habitId,
      title: 'Synchronized Habit',
      category: 'General',
      streakDays: isDone ? 1 : 0,
      isDone: isDone,
      targetDurationMinutes: 25,
    );
  }

  @override
  Future<HabitItemModel> addHabit({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
    String? userId,
  }) async {
    final habitId = 'h_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(999999)}';

    if (SupabaseConfig.client != null && userId != null && userId.isNotEmpty && userId != 'guest_ephemeral_user') {
      try {
        await SupabaseConfig.client!.from('habits').insert({
          'id': habitId,
          'user_id': userId,
          'title': title,
          'category': category,
          'target_duration_minutes': targetDurationMinutes,
          'is_completed': false,
          'streak': 0,
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (_) {}
    }

    return HabitItemModel(
      id: habitId,
      title: title,
      category: category,
      streakDays: 0,
      isDone: false,
      targetDurationMinutes: targetDurationMinutes,
    );
  }
}
