import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/domain/entities/habit_item.dart';
import '../../data/repositories/habits_repository_impl.dart';
import '../../domain/entities/habit_filter.dart';
import '../../domain/entities/paged_habits.dart';
import '../../domain/repositories/habits_repository.dart';
import '../../domain/usecases/create_habit_usecase.dart';
import '../../domain/usecases/delete_habit_usecase.dart';
import '../../domain/usecases/get_paged_habits_usecase.dart';
import '../../domain/usecases/toggle_habit_usecase.dart';
import '../../domain/usecases/update_habit_usecase.dart';
import 'habits_state.dart';

final habitsRepositoryProvider = Provider<HabitsRepository>((ref) {
  return HabitsRepositoryImpl();
});

final getPagedHabitsUseCaseProvider = Provider<GetPagedHabitsUseCase>((ref) {
  return GetPagedHabitsUseCase(ref.watch(habitsRepositoryProvider));
});

final createHabitUseCaseProvider = Provider<CreateHabitUseCase>((ref) {
  return CreateHabitUseCase(ref.watch(habitsRepositoryProvider));
});

final updateHabitUseCaseProvider = Provider<UpdateHabitUseCase>((ref) {
  return UpdateHabitUseCase(ref.watch(habitsRepositoryProvider));
});

final deleteHabitUseCaseProvider = Provider<DeleteHabitUseCase>((ref) {
  return DeleteHabitUseCase(ref.watch(habitsRepositoryProvider));
});

final toggleHabitUseCaseProvider = Provider<ToggleHabitUseCase>((ref) {
  return ToggleHabitUseCase(ref.watch(habitsRepositoryProvider));
});

class HabitsController extends StateNotifier<HabitsState> {
  final GetPagedHabitsUseCase _getPagedHabitsUseCase;
  final CreateHabitUseCase _createHabitUseCase;
  final UpdateHabitUseCase _updateHabitUseCase;
  final DeleteHabitUseCase _deleteHabitUseCase;
  final ToggleHabitUseCase _toggleHabitUseCase;
  final HabitsRepository _repository;

  HabitsController({
    required GetPagedHabitsUseCase getPagedHabitsUseCase,
    required CreateHabitUseCase createHabitUseCase,
    required UpdateHabitUseCase updateHabitUseCase,
    required DeleteHabitUseCase deleteHabitUseCase,
    required ToggleHabitUseCase toggleHabitUseCase,
    required HabitsRepository repository,
  })  : _getPagedHabitsUseCase = getPagedHabitsUseCase,
        _createHabitUseCase = createHabitUseCase,
        _updateHabitUseCase = updateHabitUseCase,
        _deleteHabitUseCase = deleteHabitUseCase,
        _toggleHabitUseCase = toggleHabitUseCase,
        _repository = repository,
        super(HabitsLoaded(
          pagedHabits: PagedHabits.empty(),
          filter: const HabitFilter(),
          completedToday: 0,
          totalDaily: 0,
        )) {
    loadHabits();
  }

  Future<void> loadHabits({HabitFilter? filter}) async {
    final activeFilter = filter ??
        (state is HabitsLoaded
            ? (state as HabitsLoaded).filter
            : const HabitFilter());

    try {
      final paged = await _getPagedHabitsUseCase.execute(activeFilter);
      final all = await _repository.getAllHabits();
      final completed = all.where((h) => h.isCompleted).length;

      if (!mounted) return;
      state = HabitsLoaded(
        pagedHabits: paged,
        filter: activeFilter,
        completedToday: completed,
        totalDaily: all.length,
      );
    } catch (e) {
      if (!mounted) return;
      state = HabitsError(e.toString());
    }
  }

  Future<void> setCategoryFilter(String category) async {
    final currentFilter = state is HabitsLoaded
        ? (state as HabitsLoaded).filter
        : const HabitFilter();

    final updated = currentFilter.copyWith(
      category: category,
      page: 1, // Reset to first page on filter switch
    );
    await loadHabits(filter: updated);
  }

  Future<void> setSearchQuery(String query) async {
    final currentFilter = state is HabitsLoaded
        ? (state as HabitsLoaded).filter
        : const HabitFilter();

    final updated = currentFilter.copyWith(
      searchQuery: query,
      page: 1, // Reset to first page on search
    );
    await loadHabits(filter: updated);
  }

  Future<void> goToPage(int page) async {
    final currentFilter = state is HabitsLoaded
        ? (state as HabitsLoaded).filter
        : const HabitFilter();

    final updated = currentFilter.copyWith(page: page);
    await loadHabits(filter: updated);
  }

  Future<bool> createHabit({
    required String title,
    required String category,
    required int durationMinutes,
  }) async {
    final currentState = state;
    if (currentState is! HabitsLoaded) return false;

    state = currentState.copyWith(isMutating: true);
    try {
      await _createHabitUseCase.execute(
        title: title,
        category: category,
        durationMinutes: durationMinutes,
      );
      await loadHabits();
      return true;
    } catch (e) {
      state = currentState.copyWith(
        isMutating: false,
        errorMessage: 'Failed to create habit: $e',
      );
      return false;
    }
  }

  Future<void> addHabitsBatch(List<HabitItem> newHabits) async {
    for (final h in newHabits) {
      try {
        await _repository.updateHabit(h);
      } catch (_) {}
    }
    await loadHabits();
  }

  Future<bool> updateHabit(HabitItem habit) async {
    final currentState = state;
    if (currentState is! HabitsLoaded) return false;

    state = currentState.copyWith(isMutating: true);
    try {
      await _updateHabitUseCase.execute(habit);
      await loadHabits();
      return true;
    } catch (e) {
      state = currentState.copyWith(
        isMutating: false,
        errorMessage: 'Failed to update habit: $e',
      );
      return false;
    }
  }

  Future<bool> deleteHabit(String id) async {
    final currentState = state;
    if (currentState is! HabitsLoaded) return false;

    state = currentState.copyWith(isMutating: true);
    try {
      final success = await _deleteHabitUseCase.execute(id);
      if (success) {
        await loadHabits();
        return true;
      }
      state = currentState.copyWith(isMutating: false);
      return false;
    } catch (e) {
      state = currentState.copyWith(
        isMutating: false,
        errorMessage: 'Failed to delete habit: $e',
      );
      return false;
    }
  }

  Future<bool> restoreHabit(HabitItem habit) async {
    final currentState = state;
    if (currentState is! HabitsLoaded) return false;

    state = currentState.copyWith(isMutating: true);
    try {
      await _repository.updateHabit(habit);
      await loadHabits();
      return true;
    } catch (_) {
      state = currentState.copyWith(isMutating: false);
      return false;
    }
  }

  Future<void> toggleHabit(String id) async {
    final currentState = state;
    if (currentState is! HabitsLoaded) return;

    // Optimistic UI update
    final currentItems = currentState.pagedHabits.items;
    final index = currentItems.indexWhere((h) => h.id == id);
    if (index != -1) {
      final toggledItem = currentItems[index].copyWith(
        isCompleted: !currentItems[index].isCompleted,
        streakCount: !currentItems[index].isCompleted
            ? currentItems[index].streakCount + 1
            : currentItems[index].streakCount,
      );
      final updatedList = List<HabitItem>.from(currentItems);
      updatedList[index] = toggledItem;

      state = currentState.copyWith(
        pagedHabits: PagedHabits(
          items: updatedList,
          currentPage: currentState.pagedHabits.currentPage,
          totalPages: currentState.pagedHabits.totalPages,
          totalCount: currentState.pagedHabits.totalCount,
          hasNextPage: currentState.pagedHabits.hasNextPage,
          hasPrevPage: currentState.pagedHabits.hasPrevPage,
        ),
      );
    }

    try {
      await _toggleHabitUseCase.execute(id);
      await loadHabits();
    } catch (_) {
      // Revert if error
      await loadHabits();
    }
  }
}

final habitsControllerProvider =
    StateNotifierProvider<HabitsController, HabitsState>((ref) {
  return HabitsController(
    getPagedHabitsUseCase: ref.watch(getPagedHabitsUseCaseProvider),
    createHabitUseCase: ref.watch(createHabitUseCaseProvider),
    updateHabitUseCase: ref.watch(updateHabitUseCaseProvider),
    deleteHabitUseCase: ref.watch(deleteHabitUseCaseProvider),
    toggleHabitUseCase: ref.watch(toggleHabitUseCaseProvider),
    repository: ref.watch(habitsRepositoryProvider),
  );
});
