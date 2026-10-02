import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../profile/presentation/providers/profile_state.dart';
import '../../domain/entities/home_summary.dart';

class StreakStatusBar extends ConsumerWidget {
  final String studentName;
  final String university;
  final int sparksBalance;
  final int streakDays;
  final int streakShields;
  final bool isDark;
  final VoidCallback? onProfileTap;

  const StreakStatusBar({
    super.key,
    required this.studentName,
    required this.university,
    required this.sparksBalance,
    required this.streakDays,
    required this.streakShields,
    this.isDark = false,
    this.onProfileTap,
  });

  factory StreakStatusBar.fromSummary({
    Key? key,
    required HomeSummary summary,
    bool isDark = false,
    VoidCallback? onProfileTap,
  }) {
    return StreakStatusBar(
      key: key,
      studentName: summary.studentName,
      university: summary.university,
      sparksBalance: summary.sparksBalance,
      streakDays: summary.currentStreak,
      streakShields: summary.streakShields,
      isDark: isDark,
      onProfileTap: onProfileTap,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final badgeBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final brandGreen =
        isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep;

    String displayName = studentName;
    String presetId = 'preset_botanical';

    if (profileState is ProfileLoaded) {
      displayName = profileState.profile.name.isNotEmpty
          ? profileState.profile.name
          : studentName;
      presetId = profileState.profile.avatarPresetId;
    }

    final firstName = displayName.split(' ').first;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar + Student Name
          Expanded(
            child: GestureDetector(
              onTap: onProfileTap,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  _buildAvatarBadge(presetId, isDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Hello, $firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.lexend(
                            color: textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 13,
                              color: brandGreen,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                university.contains('PTUT')
                                    ? 'PTUT Scholar'
                                    : university,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.lexend(
                                  color: textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Streak Days Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderCol),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 30 : 6),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFF7A00),
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '$streakDays',
                  style: GoogleFonts.lexend(
                    color: textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Sparks Balance Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderCol),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 30 : 6),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: Color(0xFFF59E0B),
                  size: 18,
                ),
                const SizedBox(width: 3),
                Text(
                  '$sparksBalance',
                  style: GoogleFonts.lexend(
                    color: textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarBadge(String presetId, bool isDark) {
    IconData presetIcon = Icons.eco_rounded;
    Color iconColor =
        isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary;

    switch (presetId) {
      case 'preset_terminal':
        presetIcon = Icons.terminal_rounded;
        iconColor = const Color(0xFFF59E0B);
        break;
      case 'preset_math':
        presetIcon = Icons.calculate_rounded;
        iconColor = const Color(0xFF60A5FA);
        break;
      case 'preset_design':
        presetIcon = Icons.palette_rounded;
        iconColor = const Color(0xFFA78BFA);
        break;
      case 'preset_research':
        presetIcon = Icons.biotech_rounded;
        iconColor = const Color(0xFF34D399);
        break;
      case 'preset_nomad':
        presetIcon = Icons.explore_rounded;
        iconColor = const Color(0xFFFB923C);
        break;
      case 'preset_botanical':
      default:
        presetIcon = Icons.eco_rounded;
        iconColor =
            isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep;
        break;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: iconColor.withAlpha(35),
        shape: BoxShape.circle,
        border: Border.all(
          color: iconColor.withAlpha(120),
          width: 1.5,
        ),
      ),
      child: Center(
        child: Icon(
          presetIcon,
          color: iconColor,
          size: 22,
        ),
      ),
    );
  }
}
