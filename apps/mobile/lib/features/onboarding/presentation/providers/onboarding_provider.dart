import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/onboarding_step.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../../domain/usecases/complete_onboarding_usecase.dart';
import '../../domain/usecases/get_onboarding_steps_usecase.dart';
import '../../data/repositories/onboarding_repository_impl.dart';

import '../../../auth/presentation/providers/auth_provider.dart';

// 1. DI Providers
final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  try {
    return OnboardingRepositoryImpl(prefs: ref.watch(sharedPreferencesProvider));
  } catch (_) {
    return OnboardingRepositoryImpl();
  }
});

final getOnboardingStepsUseCaseProvider = Provider<GetOnboardingStepsUseCase>((ref) {
  return GetOnboardingStepsUseCase(ref.watch(onboardingRepositoryProvider));
});

final completeOnboardingUseCaseProvider = Provider<CompleteOnboardingUseCase>((ref) {
  return CompleteOnboardingUseCase(ref.watch(onboardingRepositoryProvider));
});

// 2. Presentation State
class OnboardingState {
  final int currentIndex;
  final List<OnboardingStep> steps;
  final bool isCompleted;

  const OnboardingState({
    this.currentIndex = 0,
    required this.steps,
    this.isCompleted = false,
  });

  bool get isLastStep => currentIndex == steps.length - 1;

  OnboardingState copyWith({
    int? currentIndex,
    List<OnboardingStep>? steps,
    bool? isCompleted,
  }) {
    return OnboardingState(
      currentIndex: currentIndex ?? this.currentIndex,
      steps: steps ?? this.steps,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

// 3. Controller
class OnboardingController extends StateNotifier<OnboardingState> {
  final GetOnboardingStepsUseCase _getStepsUseCase;
  final CompleteOnboardingUseCase _completeUseCase;

  OnboardingController({
    required GetOnboardingStepsUseCase getStepsUseCase,
    required CompleteOnboardingUseCase completeUseCase,
  })  : _getStepsUseCase = getStepsUseCase,
        _completeUseCase = completeUseCase,
        super(OnboardingState(steps: getStepsUseCase())) {
    _init();
  }

  void _init() {
    final steps = _getStepsUseCase();
    state = state.copyWith(steps: steps);
  }

  void setPageIndex(int index) {
    state = state.copyWith(currentIndex: index);
  }

  Future<void> completeOnboarding() async {
    await _completeUseCase();
    state = state.copyWith(isCompleted: true);
  }
}

final onboardingControllerProvider = StateNotifierProvider<OnboardingController, OnboardingState>((ref) {
  return OnboardingController(
    getStepsUseCase: ref.watch(getOnboardingStepsUseCaseProvider),
    completeUseCase: ref.watch(completeOnboardingUseCaseProvider),
  );
});
