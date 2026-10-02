import '../../../home/domain/entities/habit_item.dart';
import '../repositories/habits_repository.dart';

class CreateHabitUseCase {
  final HabitsRepository _repository;

  CreateHabitUseCase(this._repository);

  Future<HabitItem> execute({
    required String title,
    required String category,
    required int durationMinutes,
  }) async {
    return await _repository.createHabit(
      title: title,
      category: category,
      durationMinutes: durationMinutes,
    );
  }
}
