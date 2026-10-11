import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';

class GuestAuthPromptSheet extends StatelessWidget {
  final String featureName;
  final String featureDescription;

  const GuestAuthPromptSheet({
    super.key,
    required this.featureName,
    required this.featureDescription,
  });

  static Future<void> show(
    BuildContext context, {
    required String featureName,
    required String featureDescription,
  }) {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GuestAuthPromptSheet(
        featureName: featureName,
        featureDescription: featureDescription,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;
    final pillBg = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.pillDark;
    final pillFg = isDark ? MatchaColors.obsidian : Colors.white;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Shield / Key Lock Icon
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: brandGreen.withAlpha(isDark ? 40 : 30),
                  border: Border.all(color: brandGreen.withAlpha(120), width: 1.5),
                ),
                child: Icon(
                  Icons.lock_person_rounded,
                  color: brandGreen,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header Title
            Text(
              'Student Account Required',
              textAlign: TextAlign.center,
              style: AppTypography.bubbleHeading(
                fontSize: 21,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),

            // Subtitle Description
            Text(
              'You are currently exploring Syncra as a Guest. Sign in or register your institutional profile to access $featureName and sync your coursework across devices.',
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                fontSize: 12.5,
                color: textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),

            // Feature Highlights Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? MatchaColors.obsidian.withAlpha(160)
                    : MatchaColors.softMint.withAlpha(60),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                ),
              ),
              child: Column(
                children: [
                  _buildBenefitRow(
                    icon: Icons.groups_rounded,
                    title: 'Peer Accountability Pods',
                    subtitle: 'Collaborate live with study squad members',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                  _buildBenefitRow(
                    icon: Icons.bolt_rounded,
                    title: 'Sparks & Store Rewards',
                    subtitle: 'Earn study tokens and customize glass avatars',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                  _buildBenefitRow(
                    icon: Icons.cloud_sync_rounded,
                    title: 'Cross-Device Cloud Sync',
                    subtitle: 'Never lose your habit streaks and focus logs',
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Primary Action: Sign In or Register (50% Radius Pill)
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WelcomeScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text(
                  'Sign In or Register',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: pillBg,
                  foregroundColor: pillFg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Secondary Action: Continue as Guest (50% Radius Pill)
            SizedBox(
              height: 46,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(23),
                  ),
                ),
                child: Text(
                  'Continue Exploring as Guest',
                  style: GoogleFonts.lexend(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: brandGreen.withAlpha(isDark ? 30 : 25),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: brandGreen, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.lexend(
                  fontSize: 10.5,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
