import '../../../home/domain/entities/habit_item.dart';
import '../repositories/habits_repository.dart';

class ToggleHabitUseCase {
  final HabitsRepository _repository;

  ToggleHabitUseCase(this._repository);

  Future<HabitItem> execute(String id) async {
    return await _repository.toggleHabit(id);
  }
}
