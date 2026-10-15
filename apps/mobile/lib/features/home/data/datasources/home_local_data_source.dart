import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/home_summary.dart';
import '../models/habit_item_model.dart';
import '../models/home_summary_model.dart';

abstract class HomeLocalDataSource {
  Future<void> saveHomeSummary(HomeSummaryModel summary, {String? userId});
  Future<HomeSummaryModel?> getHomeSummary({String? userId});
  Future<void> updateHabit(HabitItemModel habit, {String? userId});
  Future<void> addHabit(HabitItemModel habit, {String? userId});
  Future<void> clearGuestData();
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _keyHomeCache = 'syncra_home_summary_cache';

  HomeLocalDataSourceImpl({required this.sharedPreferences});

  String _getUserKey(String? userId) {
    if (userId == null || userId.isEmpty) return _keyHomeCache;
    if (userId == 'guest_ephemeral_user' || userId == 'guest') {
      return 'syncra_guest_temp_summary';
    }
    return 'syncra_user_${userId}_home_summary';
  }

  @override
  Future<void> saveHomeSummary(HomeSummaryModel summary, {String? userId}) async {
    final str = jsonEncode(summary.toJson());
    final key = _getUserKey(userId);
    await sharedPreferences.setString(key, str);
    await sharedPreferences.setString(_keyHomeCache, str);
  }

  @override
  Future<HomeSummaryModel?> getHomeSummary({String? userId}) async {
    final key = _getUserKey(userId);
    final str = sharedPreferences.getString(key);
    if (str != null && str.isNotEmpty) {
      try {
        final decoded = jsonDecode(str);
        return HomeSummaryModel.fromJson(decoded);
      } catch (_) {
        return null;
      }
    }

    // Baseline fallbacks per tier
    if (userId == 'usr_ptut_042' || userId == 'demo') {
      final demo = HomeSummaryModel.demo();
      await saveHomeSummary(demo, userId: userId);
      return demo;
    }

    if (userId == 'guest_ephemeral_user' || userId == 'guest') {
      final guest = HomeSummaryModel.fromEntity(
        HomeSummary.empty(
          studentName: 'Guest Scholar',
          rollNo: 'GUEST-SYNCRA',
          university: 'Syncra Open Academy',
          sparksBalance: 0,
        ),
      );
      return guest;
    }

    return null;
  }

  @override
  Future<void> updateHabit(HabitItemModel habit, {String? userId}) async {
    final current = await getHomeSummary(userId: userId);
    if (current != null) {
      final updatedHabits = current.habits.map((h) {
        if (h.id == habit.id) return habit;
        return h;
      }).toList();

      final completed = updatedHabits.where((h) => h.isDone).length;
      final total = updatedHabits.length;
      final pct = total > 0 ? ((completed / total) * 100).round() : 0;

      final updatedSummary = HomeSummaryModel(
        studentName: current.studentName,
        rollNo: current.rollNo,
        university: current.university,
        sparksBalance: current.sparksBalance,
        currentStreak: current.currentStreak,
        streakShields: current.streakShields,
        dailyGoalPercentage: pct,
        completedHabitsCount: completed,
        totalHabitsCount: total,
        weekDayStatuses: current.weekDayStatuses,
        habits: updatedHabits,
        academicModules: current.academicModules,
        heroSprintTitle: current.heroSprintTitle,
        heroSprintSubtitle: current.heroSprintSubtitle,
      );

      await saveHomeSummary(updatedSummary, userId: userId);
    }
  }

  @override
  Future<void> addHabit(HabitItemModel habit, {String? userId}) async {
    final current = await getHomeSummary(userId: userId) ??
        HomeSummaryModel.fromEntity(
          HomeSummary.empty(
            studentName: 'Student Scholar',
            rollNo: '24-ST-001',
            university: 'Punjab Tianjin University of Technology',
          ),
        );

    final updatedHabits = [...current.habits, habit];
    final completed = updatedHabits.where((h) => h.isDone).length;
    final total = updatedHabits.length;
    final pct = total > 0 ? ((completed / total) * 100).round() : 0;

    final updatedSummary = HomeSummaryModel(
      studentName: current.studentName,
      rollNo: current.rollNo,
      university: current.university,
      sparksBalance: current.sparksBalance,
      currentStreak: current.currentStreak,
      streakShields: current.streakShields,
      dailyGoalPercentage: pct,
      completedHabitsCount: completed,
      totalHabitsCount: total,
      weekDayStatuses: current.weekDayStatuses,
      habits: updatedHabits,
      academicModules: current.academicModules,
      heroSprintTitle: current.heroSprintTitle,
      heroSprintSubtitle: current.heroSprintSubtitle,
    );

    await saveHomeSummary(updatedSummary, userId: userId);
  }

  @override
  Future<void> clearGuestData() async {
    await sharedPreferences.remove('syncra_guest_temp_summary');
  }
}
