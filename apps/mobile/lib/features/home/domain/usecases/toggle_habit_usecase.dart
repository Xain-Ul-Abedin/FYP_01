import '../entities/habit_item.dart';
import '../repositories/home_repository.dart';

class ToggleHabitUseCase {
  final HomeRepository _repository;

  ToggleHabitUseCase(this._repository);

  Future<HabitItem> call({
    required String habitId,
    required bool isDone,
    String? userId,
  }) async {
    return await _repository.toggleHabit(
      habitId: habitId,
      isDone: isDone,
      userId: userId,
    );
  }
}
