import 'package:flutter_test/flutter_test.dart';
import 'package:syncra_mobile/features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import 'package:syncra_mobile/features/onboarding/domain/usecases/get_onboarding_steps_usecase.dart';
import 'package:syncra_mobile/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:syncra_mobile/features/onboarding/presentation/providers/onboarding_provider.dart';

void main() {
  group('Onboarding BLL & Domain Tests', () {
    late OnboardingRepositoryImpl repository;
    late GetOnboardingStepsUseCase getStepsUseCase;
    late CompleteOnboardingUseCase completeUseCase;
    late OnboardingController controller;

    setUp(() {
      repository = OnboardingRepositoryImpl();
      getStepsUseCase = GetOnboardingStepsUseCase(repository);
      completeUseCase = CompleteOnboardingUseCase(repository);
      controller = OnboardingController(
        getStepsUseCase: getStepsUseCase,
        completeUseCase: completeUseCase,
      );
    });

    test('should return 3 planned onboarding steps with correct metadata and asset paths', () {
      final steps = getStepsUseCase();

      expect(steps.length, equals(3));
      expect(steps[0].tag, equals('DAILY VELOCITY'));
      expect(steps[0].imagePath, contains('onboarding_habits.png'));
      expect(steps[1].tag, equals('TIMETABLE RADAR'));
      expect(steps[1].imagePath, contains('onboarding_timetable.png'));
      expect(steps[2].tag, equals('TEAM CONTRACTS'));
      expect(steps[2].imagePath, contains('onboarding_squad.png'));
    });

    test('should transition OnboardingController page index accurately', () {
      expect(controller.state.currentIndex, equals(0));
      expect(controller.state.isLastStep, isFalse);

      controller.setPageIndex(1);
      expect(controller.state.currentIndex, equals(1));
      expect(controller.state.isLastStep, isFalse);

      controller.setPageIndex(2);
      expect(controller.state.currentIndex, equals(2));
      expect(controller.state.isLastStep, isTrue);
    });

    test('should mark onboarding completed in controller state', () async {
      expect(controller.state.isCompleted, isFalse);

      await controller.completeOnboarding();

      expect(controller.state.isCompleted, isTrue);
    });
  });
}
