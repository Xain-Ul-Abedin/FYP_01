import '../entities/habit_item.dart';
import '../entities/home_summary.dart';

/// Abstract Domain Repository Contract for Home Module
abstract class HomeRepository {
  /// Fetch student home summary and dashboard metrics
  Future<HomeSummary> getHomeSummary({String? userId});

  /// Toggle habit completion status
  Future<HabitItem> toggleHabit({
    required String habitId,
    required bool isDone,
    String? userId,
  });

  /// Add a new quick habit
  Future<HabitItem> addHabit({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
    String? userId,
  });

  /// Refresh cached home data
  Future<HomeSummary> refreshHomeSummary({String? userId});
}
