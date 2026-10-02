import '../../../home/data/models/habit_item_model.dart';
import '../../../home/domain/entities/habit_item.dart';
import '../../domain/entities/habit_filter.dart';
import '../../domain/entities/paged_habits.dart';
import '../../domain/repositories/habits_repository.dart';
import '../datasources/habits_local_datasource.dart';
import '../datasources/habits_remote_datasource.dart';

class HabitsRepositoryImpl implements HabitsRepository {
  final HabitsLocalDataSource _localDataSource;
  final HabitsRemoteDataSource _remoteDataSource;

  HabitsRepositoryImpl({
    HabitsLocalDataSource? localDataSource,
    HabitsRemoteDataSource? remoteDataSource,
  })  : _localDataSource = localDataSource ?? HabitsLocalDataSource(),
        _remoteDataSource = remoteDataSource ?? HabitsRemoteDataSource();

  @override
  Future<PagedHabits> getPagedHabits(HabitFilter filter) async {
    try {
      final local = await _localDataSource.getPagedHabits(filter);
      // Attempt remote fetch
      try {
        final remote = await _remoteDataSource.getPagedHabits(filter);
        return remote;
      } catch (_) {
        return local;
      }
    } catch (_) {
      return PagedHabits.empty();
    }
  }

  @override
  Future<List<HabitItem>> getAllHabits() async {
    return await _localDataSource.getAllHabits();
  }

  @override
  Future<HabitItem> createHabit({
    required String title,
    required String category,
    required int durationMinutes,
  }) async {
    final localHabit = await _localDataSource.createHabit(
      title: title,
      category: category,
      durationMinutes: durationMinutes,
    );
    try {
      await _remoteDataSource.createHabit(
        title: title,
        category: category,
        durationMinutes: durationMinutes,
      );
    } catch (_) {}
    return localHabit;
  }

  @override
  Future<HabitItem> updateHabit(HabitItem habit) async {
    final updated = await _localDataSource.updateHabit(habit);
    try {
      await _remoteDataSource.updateHabit(HabitItemModel.fromEntity(habit));
    } catch (_) {}
    return updated;
  }

  @override
  Future<bool> deleteHabit(String id) async {
    final localSuccess = await _localDataSource.deleteHabit(id);
    try {
      await _remoteDataSource.deleteHabit(id);
    } catch (_) {}
    return localSuccess;
  }

  @override
  Future<HabitItem> toggleHabit(String id) async {
    final toggled = await _localDataSource.toggleHabit(id);
    try {
      await _remoteDataSource.toggleHabit(id);
    } catch (_) {}
    return toggled;
  }
}
