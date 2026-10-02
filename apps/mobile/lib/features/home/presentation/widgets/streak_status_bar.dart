import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../avatar/presentation/providers/avatar_provider.dart';
import '../../../avatar/presentation/widgets/avatar_customizer_sheet.dart';
import '../../../avatar/presentation/widgets/student_avatar_widget.dart';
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
  final VoidCallback? onMenuTap;

  const StreakStatusBar({
    super.key,
    required this.studentName,
    required this.university,
    required this.sparksBalance,
    required this.streakDays,
    required this.streakShields,
    this.isDark = false,
    this.onProfileTap,
    this.onMenuTap,
  });

  factory StreakStatusBar.fromSummary({
    Key? key,
    required HomeSummary summary,
    bool isDark = false,
    VoidCallback? onProfileTap,
    VoidCallback? onMenuTap,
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
      onMenuTap: onMenuTap,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarState = ref.watch(avatarControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final badgeBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;

    String displayName = studentName;
    if (profileState is ProfileLoaded) {
      displayName = profileState.profile.name.isNotEmpty
          ? profileState.profile.name
          : studentName;
    }

    final firstName = displayName.split(' ').first;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Hamburger Menu Button
          GestureDetector(
            onTap: onMenuTap ??
                () {
                  Scaffold.maybeOf(context)?.openDrawer();
                },
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 40,
              height: 40,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderCol),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 30 : 6),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.menu_rounded,
                  size: 20,
                  color: textPrimary,
                ),
              ),
            ),
          ),

          // Student Identity (Avatar + Name)
          Expanded(
            child: GestureDetector(
              onTap: onProfileTap ?? () => AvatarCustomizerSheet.show(context),
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  StudentAvatarWidget(
                    config: avatarState.currentConfig,
                    size: 40,
                    showAura: false,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Hello, $firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bubbleHeading(
                            color: textPrimary,
                            fontSize: 15.5,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 12,
                              color: MatchaColors.appleMint,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                university.contains('PTUT')
                                    ? 'PTUT Scholar'
                                    : university,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.lexend(
                                  color: textSecondary,
                                  fontSize: 11.5,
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
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5.5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(16),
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
                  size: 16,
                ),
                const SizedBox(width: 3),
                Text(
                  '$streakDays',
                  style: GoogleFonts.lexend(
                    color: textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 6),

          // Sparks Balance Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5.5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(16),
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
                  size: 16,
                ),
                const SizedBox(width: 2),
                Text(
                  '$sparksBalance',
                  style: GoogleFonts.lexend(
                    color: textPrimary,
                    fontSize: 12,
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
}
