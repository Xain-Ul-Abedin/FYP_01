import '../../domain/entities/habit_item.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_data_source.dart';
import '../datasources/home_remote_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;
  final HomeLocalDataSource localDataSource;

  HomeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<HomeSummary> getHomeSummary() async {
    final cached = await localDataSource.getHomeSummary();
    if (cached != null) {
      return cached;
    }

    final remote = await remoteDataSource.getHomeSummary();
    await localDataSource.saveHomeSummary(remote);
    return remote;
  }

  @override
  Future<HabitItem> toggleHabit({
    required String habitId,
    required bool isDone,
  }) async {
    final model = await remoteDataSource.toggleHabit(
      habitId: habitId,
      isDone: isDone,
    );
    await localDataSource.updateHabit(model);
    return model;
  }

  @override
  Future<HabitItem> addHabit({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
  }) async {
    final model = await remoteDataSource.addHabit(
      title: title,
      category: category,
      targetDurationMinutes: targetDurationMinutes,
    );
    await localDataSource.addHabit(model);
    return model;
  }

  @override
  Future<HomeSummary> refreshHomeSummary() async {
    final remote = await remoteDataSource.getHomeSummary();
    await localDataSource.saveHomeSummary(remote);
    return remote;
  }
}
