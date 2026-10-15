import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../features/avatar/presentation/providers/avatar_provider.dart';
import '../../features/avatar/presentation/widgets/profile_picture_picker_sheet.dart';
import '../../features/avatar/presentation/widgets/student_avatar_widget.dart';
import '../../features/home/presentation/providers/home_provider.dart';
import '../../features/home/presentation/providers/home_state.dart';
import '../../features/home/presentation/screens/notification_center_screen.dart';
import '../../features/store/presentation/providers/store_provider.dart';
import '../navigation/root_scaffold_key.dart';
import '../theme/colors.dart';
import '../theme/ink_drop_theme_transition.dart';
import '../theme/typography.dart';

class SyncraTopBar extends ConsumerWidget {
  final String? customTitle;
  final String? customSubtitle;
  final bool showAvatar;
  final bool showStats;
  final VoidCallback? onMenuTap;

  const SyncraTopBar({
    super.key,
    this.customTitle,
    this.customSubtitle,
    this.showAvatar = true,
    this.showStats = true,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avatarState = ref.watch(avatarControllerProvider);
    final storeState = ref.watch(storeControllerProvider);
    final homeState = ref.watch(homeControllerProvider);

    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    // Determine streak
    int streakCount = 14;
    if (homeState is HomeLoaded) {
      streakCount = homeState.summary.currentStreak;
    }

    final title = customTitle ?? 'Syncra Dashboard';
    final subtitle = customSubtitle ?? 'Academic Workspace';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? MatchaColors.surfaceCharcoal.withAlpha(220)
            : Colors.white.withAlpha(220),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? MatchaColors.darkBorder.withAlpha(160)
              : MatchaColors.lightBorder.withAlpha(200),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 50 : 12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Hamburger Menu Button
          IconButton(
            onPressed: onMenuTap ??
                () {
                  HapticFeedback.lightImpact();
                  openRootDrawer();
                },
            icon: Icon(
              Icons.menu_rounded,
              color: textPrimary,
              size: 22,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          const SizedBox(width: 8),

          // 2. Avatar Circle (Tap to open studio)
          if (showAvatar)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                ProfilePicturePickerSheet.show(context);
              },
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                        width: 1.8,
                      ),
                    ),
                    child: StudentAvatarWidget(
                      config: avatarState.currentConfig,
                      size: 36,
                      showBorder: false,
                    ),
                  ),
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: MatchaColors.appleMint,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? MatchaColors.surfaceCharcoal
                            : Colors.white,
                        width: 1.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(width: 10),

          // 3. Screen Title / Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bubbleHeading(
                    fontSize: 14.5,
                    color: textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.lexendText(
                    fontSize: 10.5,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // 4. Quick Counters: Streak, Sparks, Notifications
          if (showStats) ...[
            // Streak Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF332014)
                    : const Color(0xFFFFEDD5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF7C2D12)
                      : const Color(0xFFFDBA74),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    size: 14,
                    color: Color(0xFFEA580C),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${streakCount}d',
                    style: GoogleFonts.lexend(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFEA580C),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),

            // Sparks Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF262312)
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF785610)
                      : const Color(0xFFFDE68A),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 14,
                    color: MatchaColors.radiantAmber,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${storeState.sparksBalance}',
                    style: GoogleFonts.lexend(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? MatchaColors.radiantAmber
                          : const Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),

            // Notification Bell
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationCenterScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark
                    ? MatchaColors.cardSurface
                    : MatchaColors.lightBgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                    width: 1,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Icon(
                      Icons.notifications_outlined,
                      size: 16,
                      color: textPrimary,
                    ),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEA580C),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Theme Toggle Orb with Radial Ink Drop Animation
            Builder(
              builder: (btnCtx) => GestureDetector(
                onTap: () {
                  InkDropThemeTransition.trigger(btnCtx, ref);
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? MatchaColors.cardSurface
                        : MatchaColors.lightBgSurface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? MatchaColors.darkBorder
                          : MatchaColors.lightBorder,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    size: 16,
                    color: isDark
                        ? MatchaColors.appleMint
                        : MatchaColors.matchaDeep,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
