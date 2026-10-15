import '../entities/habit_item.dart';
import '../repositories/home_repository.dart';

class AddQuickHabitUseCase {
  final HomeRepository _repository;

  AddQuickHabitUseCase(this._repository);

  Future<HabitItem> call({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
    String? userId,
  }) async {
    return await _repository.addHabit(
      title: title.trim(),
      category: category.trim(),
      targetDurationMinutes: targetDurationMinutes,
      userId: userId,
    );
  }
}
