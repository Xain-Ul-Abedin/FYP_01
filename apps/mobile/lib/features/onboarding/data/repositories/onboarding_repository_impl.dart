import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/onboarding_step.dart';
import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  final SharedPreferences? _prefs;
  static const _completedKey = 'syncra_onboarding_completed_v1';

  OnboardingRepositoryImpl({SharedPreferences? prefs}) : _prefs = prefs;

  @override
  List<OnboardingStep> getOnboardingSteps() {
    return const [
      OnboardingStep(
        stepIndex: 0,
        tag: 'DAILY VELOCITY',
        title: 'Build Lasting Study Habits',
        subtitle: 'Track your daily academic routines, technical reading, and wellness goals with automatic streak protection shields.',
        imagePath: 'assets/illustrations/onboarding_habits.png',
      ),
      OnboardingStep(
        stepIndex: 1,
        tag: 'TIMETABLE RADAR',
        title: 'Defend Your 75% Attendance',
        subtitle: 'Visualize your weekly lecture schedule, manage assignment milestones with Gantt bars, and receive proactive attendance deficit alerts.',
        imagePath: 'assets/illustrations/onboarding_timetable.png',
      ),
      OnboardingStep(
        stepIndex: 2,
        tag: 'TEAM CONTRACTS',
        title: 'Sync with Your Study Squad',
        subtitle: 'Collaborate in group capstone rooms, fulfill shared sprint contracts, earn Syncra Sparks, and unlock custom Matcha visual themes.',
        imagePath: 'assets/illustrations/onboarding_squad.png',
      ),
    ];
  }

  @override
  Future<bool> hasCompletedOnboarding() async {
    final prefs = _prefs;
    if (prefs == null) return false;
    return prefs.getBool(_completedKey) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted() async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.setBool(_completedKey, true);
    }
  }

  @override
  Future<void> resetOnboarding() async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.remove(_completedKey);
    }
  }
}
