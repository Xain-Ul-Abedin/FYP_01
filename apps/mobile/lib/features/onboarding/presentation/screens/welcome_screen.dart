import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../providers/onboarding_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'onboarding_carousel_screen.dart';
import '../../../navigation/presentation/screens/main_navigation_shell.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    final bgColor = isDark ? MatchaColors.obsidian : MatchaColors.lightBg;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final textMuted = isDark ? MatchaColors.darkTextMuted : MatchaColors.lightTextMuted;
    final pillBg = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.pillDark;
    final pillFg = isDark ? MatchaColors.obsidian : Colors.white;
    final podBg = isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCardAccent.withAlpha(150);
    final borderCol = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Top Bar with Theme Toggle
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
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
                        ),

                        // Center Content Block
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Hero Flat Illustration inside Soft Botanical Pod
                            Container(
                              width: 270,
                              height: 220,
                              decoration: BoxDecoration(
                                color: podBg,
                                borderRadius: BorderRadius.circular(32),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: Center(
                                child: Image.asset(
                                  'assets/illustrations/onboarding_welcome.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => Icon(
                                    Icons.auto_awesome,
                                    size: 72,
                                    color: textPrimary.withAlpha(180),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 28),

                            // Brand Title & Tagline
                            Text(
                              'Syncra',
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                'Synchronize your daily habits, coursework sprints, and academic milestones seamlessly.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 14,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Bottom Actions Block
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 24),
                            // Primary "Let's Start" Pill Action Button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const OnboardingCarouselScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: pillBg,
                                  foregroundColor: pillFg,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Let's Start",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward_rounded, size: 20),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Secondary "Continue as Guest" Button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton(
                                onPressed: () async {
                                  await ref.read(onboardingControllerProvider.notifier).completeOnboarding();
                                  await ref.read(authControllerProvider.notifier).continueAsGuest();
                                  if (context.mounted) {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (_) => const MainNavigationShell(),
                                      ),
                                    );
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: textPrimary,
                                  side: BorderSide(color: borderCol, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Text(
                                  'Continue as Guest',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Footer Note
                            Text(
                              'By tapping Start you agree to our Terms and Privacy Policy',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: textMuted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
