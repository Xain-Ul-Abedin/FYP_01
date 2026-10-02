import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit_item_model.dart';
import '../models/home_summary_model.dart';

abstract class HomeLocalDataSource {
  Future<void> saveHomeSummary(HomeSummaryModel summary);
  Future<HomeSummaryModel?> getHomeSummary();
  Future<void> updateHabit(HabitItemModel habit);
  Future<void> addHabit(HabitItemModel habit);
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _keyHomeCache = 'syncra_home_summary_cache';

  HomeLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> saveHomeSummary(HomeSummaryModel summary) async {
    final str = jsonEncode(summary.toJson());
    await sharedPreferences.setString(_keyHomeCache, str);
  }

  @override
  Future<HomeSummaryModel?> getHomeSummary() async {
    final str = sharedPreferences.getString(_keyHomeCache);
    if (str != null && str.isNotEmpty) {
      try {
        final decoded = jsonDecode(str);
        return HomeSummaryModel.fromJson(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> updateHabit(HabitItemModel habit) async {
    final current = await getHomeSummary();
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

      await saveHomeSummary(updatedSummary);
    }
  }

  @override
  Future<void> addHabit(HabitItemModel habit) async {
    final current = await getHomeSummary();
    if (current != null) {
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

      await saveHomeSummary(updatedSummary);
    }
  }
}
