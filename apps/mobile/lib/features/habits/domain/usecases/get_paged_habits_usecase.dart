import '../entities/habit_filter.dart';
import '../entities/paged_habits.dart';
import '../repositories/habits_repository.dart';

class GetPagedHabitsUseCase {
  final HabitsRepository _repository;

  GetPagedHabitsUseCase(this._repository);

  Future<PagedHabits> execute(HabitFilter filter) async {
    return await _repository.getPagedHabits(filter);
  }
}
