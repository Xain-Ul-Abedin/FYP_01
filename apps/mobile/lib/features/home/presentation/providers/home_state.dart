import '../../domain/entities/home_summary.dart';

sealed class HomeState {
  const HomeState();

  T when<T>({
    required T Function() initial,
    required T Function() loading,
    required T Function(HomeSummary summary) loaded,
    required T Function(String message) error,
  }) {
    final s = this;
    if (s is HomeInitial) return initial();
    if (s is HomeLoading) return loading();
    if (s is HomeLoaded) return loaded(s.summary);
    if (s is HomeError) return error(s.message);
    throw UnimplementedError('Unknown HomeState: $this');
  }
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final HomeSummary summary;
  const HomeLoaded(this.summary);
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
}
