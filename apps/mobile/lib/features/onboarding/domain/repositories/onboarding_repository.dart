import '../entities/onboarding_step.dart';

abstract class OnboardingRepository {
  List<OnboardingStep> getOnboardingSteps();
  Future<bool> hasCompletedOnboarding();
  Future<void> setOnboardingCompleted();
  Future<void> resetOnboarding();
}
