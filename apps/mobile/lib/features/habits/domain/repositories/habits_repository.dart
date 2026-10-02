import '../../../home/domain/entities/habit_item.dart';
import '../entities/habit_filter.dart';
import '../entities/paged_habits.dart';

abstract class HabitsRepository {
  Future<PagedHabits> getPagedHabits(HabitFilter filter);
  Future<List<HabitItem>> getAllHabits();
  Future<HabitItem> createHabit({
    required String title,
    required String category,
    required int durationMinutes,
  });
  Future<HabitItem> updateHabit(HabitItem habit);
  Future<bool> deleteHabit(String id);
  Future<HabitItem> toggleHabit(String id);
}
