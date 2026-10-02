/// Domain Entity: Onboarding Step (Immutable Domain Model)
class OnboardingStep {
  final int stepIndex;
  final String tag;
  final String title;
  final String subtitle;
  final String imagePath;

  const OnboardingStep({
    required this.stepIndex,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });
}
