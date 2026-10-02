import '../../../home/domain/entities/habit_item.dart';
import '../repositories/habits_repository.dart';

class UpdateHabitUseCase {
  final HabitsRepository _repository;

  UpdateHabitUseCase(this._repository);

  Future<HabitItem> execute(HabitItem habit) async {
    return await _repository.updateHabit(habit);
  }
}
