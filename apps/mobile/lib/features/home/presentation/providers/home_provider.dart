import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/home_local_data_source.dart';
import '../../data/datasources/home_remote_data_source.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/usecases/add_quick_habit_usecase.dart';
import '../../domain/usecases/get_home_summary_usecase.dart';
import '../../domain/usecases/toggle_habit_usecase.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'home_state.dart';

final homeLocalDataSourceProvider = Provider<HomeLocalDataSource>((ref) {
  return HomeLocalDataSourceImpl(
    sharedPreferences: ref.watch(sharedPreferencesProvider),
  );
});

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  return HomeRemoteDataSourceImpl(dio: ref.watch(dioProvider));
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

  HomeController({
    required GetHomeSummaryUseCase getHomeSummaryUseCase,
    required ToggleHabitUseCase toggleHabitUseCase,
    required AddQuickHabitUseCase addQuickHabitUseCase,
  })  : _getHomeSummaryUseCase = getHomeSummaryUseCase,
        _toggleHabitUseCase = toggleHabitUseCase,
        _addQuickHabitUseCase = addQuickHabitUseCase,
        super(const HomeInitial()) {
    loadHomeData();
  }

  Future<void> refresh() => loadHomeData();

  Future<void> loadHomeData() async {
    state = const HomeLoading();
    try {
      final summary = await _getHomeSummaryUseCase();
      state = HomeLoaded(summary);
    } catch (e) {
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

  Future<void> logFocusSession(int durationMinutes, String sessionType) async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;
    final sparks = durationMinutes >= 50 ? 50 : 25;

    state = HomeLoaded(
      currentSummary.copyWith(
        sparksBalance: currentSummary.sparksBalance + sparks,
      ),
    );
  }

  Future<void> repairStreak() async {
    if (state is! HomeLoaded) return;
    final currentSummary = (state as HomeLoaded).summary;
    if (currentSummary.sparksBalance >= 50) {
      state = HomeLoaded(
        currentSummary.copyWith(
          sparksBalance: currentSummary.sparksBalance - 50,
          currentStreak: currentSummary.currentStreak + 1,
        ),
      );
    }
  }
}

final homeControllerProvider = StateNotifierProvider<HomeController, HomeState>((ref) {
  return HomeController(
    getHomeSummaryUseCase: ref.watch(getHomeSummaryUseCaseProvider),
    toggleHabitUseCase: ref.watch(toggleHabitUseCaseProvider),
    addQuickHabitUseCase: ref.watch(addQuickHabitUseCaseProvider),
  );
});
