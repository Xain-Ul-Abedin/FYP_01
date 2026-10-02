import '../../domain/entities/habit_filter.dart';
import '../../domain/entities/paged_habits.dart';

sealed class HabitsState {
  const HabitsState();
}

class HabitsInitial extends HabitsState {
  const HabitsInitial();
}

class HabitsLoading extends HabitsState {
  const HabitsLoading();
}

class HabitsLoaded extends HabitsState {
  final PagedHabits pagedHabits;
  final HabitFilter filter;
  final int completedToday;
  final int totalDaily;
  final int currentStreak;
  final int sparksBalance;
  final bool isMutating;
  final String? toastMessage;
  final String? errorMessage;

  const HabitsLoaded({
    required this.pagedHabits,
    required this.filter,
    this.completedToday = 2,
    this.totalDaily = 7,
    this.currentStreak = 7,
    this.sparksBalance = 1240,
    this.isMutating = false,
    this.toastMessage,
    this.errorMessage,
  });

  int get velocityPercentage =>
      totalDaily > 0 ? ((completedToday / totalDaily) * 100).round() : 0;

  HabitsLoaded copyWith({
    PagedHabits? pagedHabits,
    HabitFilter? filter,
    int? completedToday,
    int? totalDaily,
    int? currentStreak,
    int? sparksBalance,
    bool? isMutating,
    String? toastMessage,
    String? errorMessage,
  }) {
    return HabitsLoaded(
      pagedHabits: pagedHabits ?? this.pagedHabits,
      filter: filter ?? this.filter,
      completedToday: completedToday ?? this.completedToday,
      totalDaily: totalDaily ?? this.totalDaily,
      currentStreak: currentStreak ?? this.currentStreak,
      sparksBalance: sparksBalance ?? this.sparksBalance,
      isMutating: isMutating ?? this.isMutating,
      toastMessage: toastMessage,
      errorMessage: errorMessage,
    );
  }
}

class HabitsError extends HabitsState {
  final String message;
  const HabitsError(this.message);
}
