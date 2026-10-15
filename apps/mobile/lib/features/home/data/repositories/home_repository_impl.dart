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
  Future<HomeSummary> getHomeSummary({String? userId}) async {
    final cached = await localDataSource.getHomeSummary(userId: userId);
    if (cached != null) {
      return cached;
    }

    // If online, fetch from remote
    try {
      final remote = await remoteDataSource.getHomeSummary(userId: userId);
      await localDataSource.saveHomeSummary(remote, userId: userId);
      return remote;
    } catch (_) {}

    return HomeSummary.empty(
      studentName: userId == 'guest_ephemeral_user' ? 'Guest Scholar' : 'Student Scholar',
      rollNo: userId == 'guest_ephemeral_user' ? 'GUEST-SYNCRA' : '24-ST-001',
      university: userId == 'guest_ephemeral_user' ? 'Syncra Open Academy' : 'Punjab Tianjin University of Technology',
      sparksBalance: 0,
    );
  }

  @override
  Future<HabitItem> toggleHabit({
    required String habitId,
    required bool isDone,
    String? userId,
  }) async {
    final model = await remoteDataSource.toggleHabit(
      habitId: habitId,
      isDone: isDone,
      userId: userId,
    );
    await localDataSource.updateHabit(model, userId: userId);
    return model;
  }

  @override
  Future<HabitItem> addHabit({
    required String title,
    required String category,
    int targetDurationMinutes = 25,
    String? userId,
  }) async {
    final model = await remoteDataSource.addHabit(
      title: title,
      category: category,
      targetDurationMinutes: targetDurationMinutes,
      userId: userId,
    );
    await localDataSource.addHabit(model, userId: userId);
    return model;
  }

  @override
  Future<HomeSummary> refreshHomeSummary({String? userId}) async {
    try {
      final remote = await remoteDataSource.getHomeSummary(userId: userId);
      await localDataSource.saveHomeSummary(remote, userId: userId);
      return remote;
    } catch (_) {
      return await getHomeSummary(userId: userId);
    }
  }
}
