import '../entities/onboarding_step.dart';
import '../repositories/onboarding_repository.dart';

class GetOnboardingStepsUseCase {
  final OnboardingRepository _repository;

  const GetOnboardingStepsUseCase(this._repository);

  List<OnboardingStep> call() {
    return _repository.getOnboardingSteps();
  }
}
