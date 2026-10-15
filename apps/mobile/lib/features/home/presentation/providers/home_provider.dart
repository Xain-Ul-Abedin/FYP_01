import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/home_local_data_source.dart';
import '../../data/datasources/home_remote_data_source.dart';
import '../../data/models/home_summary_model.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/entities/habit_item.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/usecases/add_quick_habit_usecase.dart';
import '../../domain/usecases/get_home_summary_usecase.dart';
import '../../domain/usecases/toggle_habit_usecase.dart';
import '../../../../core/network/api_config.dart';
import '../../../auth/domain/entities/student_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import 'home_state.dart';

final homeLocalDataSourceProvider = Provider<HomeLocalDataSource>((ref) {
  return HomeLocalDataSourceImpl(
    sharedPreferences: ref.watch(sharedPreferencesProvider),
  );
});

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  final activeBaseUrl = ref.watch(activeBaseUrlProvider);
  return HomeRemoteDataSourceImpl(
    dio: ref.watch(dioProvider),
    baseUrl: '$activeBaseUrl/student',
  );
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
    remoteDataSource: ref.watch(homeRemoteDataSourceProvider),
    localDataSource: ref.watch(homeLocalDataSourceProvider),
  );
});

final getHomeSummaryUseCaseProvider = Provider<GetHomeSummaryUseCase>((ref) {
  return GetHomeSummaryUseCase(ref.watch(homeRepositoryProvider));
});

final toggleHabitUseCaseProvider = Provider<ToggleHabitUseCase>((ref) {
  return ToggleHabitUseCase(ref.watch(homeRepositoryProvider));
});

final addQuickHabitUseCaseProvider = Provider<AddQuickHabitUseCase>((ref) {
  return AddQuickHabitUseCase(ref.watch(homeRepositoryProvider));
});

class HomeController extends StateNotifier<HomeState> {
  final GetHomeSummaryUseCase _getHomeSummaryUseCase;
  final ToggleHabitUseCase _toggleHabitUseCase;
  final AddQuickHabitUseCase _addQuickHabitUseCase;
  final HomeLocalDataSource _localDataSource;
  String? _activeUserId;

  HomeController({
    required GetHomeSummaryUseCase getHomeSummaryUseCase,
    required ToggleHabitUseCase toggleHabitUseCase,
    required AddQuickHabitUseCase addQuickHabitUseCase,
    required HomeLocalDataSource localDataSource,
  })  : _getHomeSummaryUseCase = getHomeSummaryUseCase,
        _toggleHabitUseCase = toggleHabitUseCase,
        _addQuickHabitUseCase = addQuickHabitUseCase,
        _localDataSource = localDataSource,
        super(HomeLoaded(HomeSummary.empty(
          studentName: 'Guest Scholar',
          rollNo: 'GUEST-SYNCRA',
          university: 'Syncra Open Academy',
          sparksBalance: 0,
        ))) {
    loadHomeData();
  }

  Future<void> refresh() => loadHomeData(userId: _activeUserId);

  Future<void> loadHomeData({String? userId, StudentUser? user}) async {
    _activeUserId = userId ?? user?.id;
    if (state is! HomeLoaded) {
      if (!mounted) return;
      state = const HomeLoading();
    }
    try {
      if (user != null) {
        if (user.isGuest) {
          final summary = await _getHomeSummaryUseCase(userId: 'guest_ephemeral_user');
          if (!mounted) return;
          state = HomeLoaded(summary);
          return;
        }
        if (user.email == 'f21-bse-042@ptut.edu.pk' || user.id == 'usr_ptut_042') {
          final summary = await _getHomeSummaryUseCase(userId: 'usr_ptut_042');
          if (!mounted) return;
          state = HomeLoaded(summary);
          return;
        }
        // Specific registered student
        var summary = await _getHomeSummaryUseCase(userId: user.id);
        if (!mounted) return;
        if (user.email != 'f21-bse-042@ptut.edu.pk') {
          if (summary.habits.isEmpty ||
              summary.studentName == 'Zain Ul Abedin' ||
              summary.studentName == 'Student Scholar') {
            summary = HomeSummary.empty(
              studentName: user.name.isNotEmpty ? user.name : 'Student Scholar',
              rollNo: user.rollNo.isNotEmpty ? user.rollNo : 'Verified Student',
              university: user.university.isNotEmpty ? user.university : 'University Campus',
              sparksBalance: user.sparksBalance,
            );
          } else {
            summary = summary.copyWith(
              studentName: user.name.isNotEmpty ? user.name : summary.studentName,
              rollNo: user.rollNo.isNotEmpty ? user.rollNo : summary.rollNo,
              university: user.university.isNotEmpty ? user.university : summary.university,
              sparksBalance: user.sparksBalance,
            );
          }
        }
        if (!mounted) return;
        state = HomeLoaded(summary);
        return;
      }

      final summary = await _getHomeSummaryUseCase(userId: userId);
      if (!mounted) return;
      state = HomeLoaded(summary);
    } catch (e) {
      if (!mounted) return;
      state = HomeError(e.toString());
    }
  }

  Future<void> toggleHabit(String habitId, [bool? isDone]) async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;

    final existing = currentSummary.habits.firstWhere(
      (h) => h.id == habitId,
      orElse: () => currentSummary.habits.first,
    );
    final targetDone = isDone ?? !existing.isDone;

    final updatedHabits = currentSummary.habits.map((h) {
      if (h.id == habitId) {
        return h.copyWith(
          isDone: targetDone,
          streakDays: targetDone ? h.streakDays + 1 : (h.streakDays > 0 ? h.streakDays - 1 : 0),
        );
      }
      return h;
    }).toList();

    final completed = updatedHabits.where((h) => h.isDone).length;
    final total = updatedHabits.length;
    final pct = total > 0 ? ((completed / total) * 100).round() : 0;

    // Optimistic UI update
    final optimisticSummary = currentSummary.copyWith(
      habits: updatedHabits,
      completedHabitsCount: completed,
      dailyGoalPercentage: pct,
    );
    state = HomeLoaded(optimisticSummary);

    try {
      await _toggleHabitUseCase(habitId: habitId, isDone: targetDone);
    } catch (_) {
      // Revert if error
      if (!mounted) return;
      state = HomeLoaded(currentSummary);
    }
  }

  Future<void> addHabit(String title, String category, [int durationMinutes = 25]) async {
    if (state is! HomeLoaded) return;
    try {
      final newHabit = await _addQuickHabitUseCase(
        title: title,
        category: category,
        targetDurationMinutes: durationMinutes,
      );
      if (!mounted) return;
      final currentSummary = (state as HomeLoaded).summary;
      final updatedHabits = [...currentSummary.habits, newHabit];
      final completed = updatedHabits.where((h) => h.isDone).length;
      final total = updatedHabits.length;
      final pct = total > 0 ? ((completed / total) * 100).round() : 0;

      state = HomeLoaded(
        currentSummary.copyWith(
          habits: updatedHabits,
          totalHabitsCount: total,
          completedHabitsCount: completed,
          dailyGoalPercentage: pct,
        ),
      );
    } catch (_) {}
  }

  Future<void> addHabitsBatch(List<HabitItem> newHabits) async {
    if (state is! HomeLoaded || newHabits.isEmpty) return;
    final currentSummary = (state as HomeLoaded).summary;
    final updatedHabits = [...currentSummary.habits, ...newHabits];
    final completed = updatedHabits.where((h) => h.isDone).length;
    final total = updatedHabits.length;
    final pct = total > 0 ? ((completed / total) * 100).round() : 0;

    final updatedSummary = currentSummary.copyWith(
      habits: updatedHabits,
      totalHabitsCount: total,
      completedHabitsCount: completed,
      dailyGoalPercentage: pct,
    );
    state = HomeLoaded(updatedSummary);

    // Persist locally
    await _localDataSource.saveHomeSummary(
      HomeSummaryModel.fromEntity(updatedSummary),
      userId: _activeUserId,
    );

    // Synchronize to remote if student session
    for (final h in newHabits) {
      try {
        await _addQuickHabitUseCase(
          title: h.title,
          category: h.category,
          targetDurationMinutes: h.targetDurationMinutes,
          userId: _activeUserId,
        );
      } catch (_) {}
    }
  }

  Future<void> updateHabit(String habitId, String title, String category, int duration) async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;

    final updatedHabits = currentSummary.habits.map((h) {
      if (h.id == habitId) {
        return h.copyWith(
          title: title,
          category: category,
          targetDurationMinutes: duration,
        );
      }
      return h;
    }).toList();

    state = HomeLoaded(
      currentSummary.copyWith(habits: updatedHabits),
    );
  }

  Future<void> deleteHabit(String habitId) async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;

    final updatedHabits = currentSummary.habits.where((h) => h.id != habitId).toList();
    final completed = updatedHabits.where((h) => h.isDone).length;
    final total = updatedHabits.length;
    final pct = total > 0 ? ((completed / total) * 100).round() : 0;

    state = HomeLoaded(
      currentSummary.copyWith(
        habits: updatedHabits,
        totalHabitsCount: total,
        completedHabitsCount: completed,
        dailyGoalPercentage: pct,
      ),
    );
  }

  Future<void> restoreHabit(HabitItem habit) async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;
    final updatedHabits = [habit, ...currentSummary.habits];
    final completed = updatedHabits.where((h) => h.isDone).length;
    final total = updatedHabits.length;
    final pct = total > 0 ? ((completed / total) * 100).round() : 0;

    final updatedSummary = currentSummary.copyWith(
      habits: updatedHabits,
      totalHabitsCount: total,
      completedHabitsCount: completed,
      dailyGoalPercentage: pct,
    );

    state = HomeLoaded(updatedSummary);
    await _localDataSource.saveHomeSummary(
      HomeSummaryModel.fromEntity(updatedSummary),
      userId: _activeUserId,
    );
  }

  Future<void> logFocusSession(int durationMinutes, String sessionType) async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;
    final sparks = durationMinutes >= 50 ? 50 : (durationMinutes >= 25 ? 25 : 10);

    final todayIndex = DateTime.now().weekday - 1; // 0=Mon, 6=Sun
    final updatedHours = List<double>.from(currentSummary.dailyStudyHours);
    final sessionHours = double.parse((durationMinutes / 60.0).toStringAsFixed(1));
    if (todayIndex >= 0 && todayIndex < 7) {
      updatedHours[todayIndex] = double.parse((updatedHours[todayIndex] + sessionHours).toStringAsFixed(1));
    }

    final updatedWeekDays = List<bool>.from(currentSummary.weekDayStatuses);
    final wasActiveToday = todayIndex >= 0 && todayIndex < 7 ? updatedWeekDays[todayIndex] : true;
    if (todayIndex >= 0 && todayIndex < 7) {
      updatedWeekDays[todayIndex] = true;
    }

    final newStreak = wasActiveToday ? currentSummary.currentStreak : currentSummary.currentStreak + 1;

    final updatedSummary = currentSummary.copyWith(
      sparksBalance: currentSummary.sparksBalance + sparks,
      dailyStudyHours: updatedHours,
      weekDayStatuses: updatedWeekDays,
      currentStreak: newStreak,
    );

    state = HomeLoaded(updatedSummary);
    await _localDataSource.saveHomeSummary(
      HomeSummaryModel.fromEntity(updatedSummary),
      userId: _activeUserId,
    );
  }

  Future<void> repairStreak() async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;
    if (currentSummary.sparksBalance >= 50) {
      final updatedSummary = currentSummary.copyWith(
        sparksBalance: currentSummary.sparksBalance - 50,
        currentStreak: currentSummary.currentStreak + 1,
      );
      state = HomeLoaded(updatedSummary);
      await _localDataSource.saveHomeSummary(
        HomeSummaryModel.fromEntity(updatedSummary),
        userId: _activeUserId,
      );
    }
  }
}

final homeControllerProvider = StateNotifierProvider<HomeController, HomeState>((ref) {
  final controller = HomeController(
    getHomeSummaryUseCase: ref.watch(getHomeSummaryUseCaseProvider),
    toggleHabitUseCase: ref.watch(toggleHabitUseCaseProvider),
    addQuickHabitUseCase: ref.watch(addQuickHabitUseCaseProvider),
    localDataSource: ref.watch(homeLocalDataSourceProvider),
  );

  ref.listen<AuthState>(authControllerProvider, (previous, next) {
    if (next is Authenticated) {
      controller.loadHomeData(userId: next.session.user.id, user: next.session.user);
    } else if (next is Unauthenticated) {
      controller.loadHomeData(userId: 'guest_ephemeral_user');
    }
  });

  final currentAuth = ref.read(authControllerProvider);
  if (currentAuth is Authenticated) {
    controller.loadHomeData(userId: currentAuth.session.user.id, user: currentAuth.session.user);
  }

  return controller;
});
