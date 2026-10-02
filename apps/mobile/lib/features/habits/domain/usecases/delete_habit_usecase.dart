import '../repositories/habits_repository.dart';

class DeleteHabitUseCase {
  final HabitsRepository _repository;

  DeleteHabitUseCase(this._repository);

  Future<bool> execute(String id) async {
    return await _repository.deleteHabit(id);
  }
}
