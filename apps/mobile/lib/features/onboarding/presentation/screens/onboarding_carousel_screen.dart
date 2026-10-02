import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../providers/onboarding_provider.dart';
import '../../../auth/presentation/screens/login_screen.dart';

class OnboardingCarouselScreen extends ConsumerStatefulWidget {
  const OnboardingCarouselScreen({super.key});

  @override
  ConsumerState<OnboardingCarouselScreen> createState() => _OnboardingCarouselScreenState();
}

class _OnboardingCarouselScreenState extends ConsumerState<OnboardingCarouselScreen> {
  final PageController _pageController = PageController();

  void _onNext(int currentIndex, int totalSteps) {
    if (currentIndex < totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToAuth();
    }
  }

  void _onBack(int currentIndex) {
    if (currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  void _navigateToAuth() {
    ref.read(onboardingControllerProvider.notifier).completeOnboarding();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final onboardingState = ref.watch(onboardingControllerProvider);
    final steps = onboardingState.steps;
    final currentIndex = onboardingState.currentIndex;

    final bgColor = isDark ? MatchaColors.obsidian : MatchaColors.lightBg;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final pillColor = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.pillDark;
    final pillTextColor = isDark ? MatchaColors.obsidian : Colors.white;
    final badgeBg = isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCardAccent;
    final badgeText = isDark ? MatchaColors.darkMatchaAccent : MatchaColors.matchaDeep;
    final dotInactive = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final podBg = isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCardAccent.withAlpha(150);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar (Back, Theme Toggle, Skip)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _onBack(currentIndex),
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: textPrimary,
                      size: 20,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Refined Dark / Light Theme Toggle Action Button
                      IconButton(
                        tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
                        onPressed: () {
                          ref.read(themeModeProvider.notifier).toggleTheme();
                        },
                        icon: Icon(
                          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                          color: textPrimary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 4),
                      TextButton(
                        onPressed: _navigateToAuth,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Middle Carousel PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: steps.length,
                onPageChanged: (index) {
                  ref.read(onboardingControllerProvider.notifier).setPageIndex(index);
                },
                itemBuilder: (context, index) {
                  final step = steps[index];
                  return Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 8),

                          // Tag Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              step.tag,
                              style: TextStyle(
                                color: badgeText,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Flat Botanical Illustration Pod
                          Container(
                            width: 280,
                            height: 230,
                            decoration: BoxDecoration(
                              color: podBg,
                              borderRadius: BorderRadius.circular(32),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: Center(
                              child: Image.asset(
                                step.imagePath,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => Icon(
                                  Icons.school_outlined,
                                  size: 64,
                                  color: textPrimary.withAlpha(160),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Slide Title
                          Text(
                            step.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Slide Subtitle
                          Text(
                            step.subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Navigation Controls & Animated Indicator Capsules
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                children: [
                  // Animated Indicator Capsules
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      steps.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        height: 8,
                        width: currentIndex == index ? 28 : 8,
                        decoration: BoxDecoration(
                          color: currentIndex == index ? pillColor : dotInactive,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bottom Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _onNext(currentIndex, steps.length),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pillColor,
                        foregroundColor: pillTextColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        currentIndex == steps.length - 1 ? 'Get Started' : 'Continue',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
