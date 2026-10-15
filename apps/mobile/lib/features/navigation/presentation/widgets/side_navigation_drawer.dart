import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/ink_drop_theme_transition.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/server_settings_sheet.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../avatar/presentation/providers/avatar_provider.dart';
import '../../../avatar/presentation/widgets/profile_picture_picker_sheet.dart';
import '../../../avatar/presentation/widgets/student_avatar_widget.dart';
import '../../../habits/presentation/screens/focus_timer_screen.dart';
import '../../../habits/presentation/screens/streak_calendar_screen.dart';
import '../../../home/presentation/screens/docs_to_todo_screen.dart';
import '../../../home/presentation/screens/schedule_parser_screen.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../profile/presentation/providers/profile_state.dart';
import '../../../squads/presentation/widgets/share_the_vibe_dialog.dart';

class SideNavigationDrawer extends ConsumerWidget {
  final Function(int)? onNavigateTab;

  const SideNavigationDrawer({
    super.key,
    this.onNavigateTab,
  });

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor:
              isDark ? MatchaColors.surfaceCharcoal : Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Sign Out of Syncra?',
            style: GoogleFonts.lexend(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Your local session will be closed. You can sign back in anytime with your institutional credentials.',
            style: GoogleFonts.lexend(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Close drawer
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MatchaColors.alertDanger,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarState = ref.watch(avatarControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            Theme.of(context).brightness == Brightness.dark);

    final bg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    final studentName = profileState is ProfileLoaded
        ? profileState.profile.name
        : 'Zain Ul Abedin';
    final studentEmail = profileState is ProfileLoaded
        ? profileState.profile.email
        : 'f21-bse-042@ptut.edu.pk';
    final university = profileState is ProfileLoaded
        ? profileState.profile.university
        : 'PTUT Scholar';

    return Drawer(
      backgroundColor: bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Student Profile Header with Quick Theme Toggle Action
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: isDark
                    ? MatchaColors.cardSurface
                    : MatchaColors.lightBgSurface,
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          ProfilePicturePickerSheet.show(context);
                        },
                        child: StudentAvatarWidget(
                          config: avatarState.currentConfig,
                          size: 54,
                          showAura: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              studentName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.lexendText(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              studentEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.lexendText(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: MatchaColors.royalIris.withAlpha(25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                university.contains('PTUT')
                                    ? 'PTUT Scholar'
                                    : university,
                                style: AppTypography.lexendText(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: MatchaColors.royalIris,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Quick Theme Toggle Button at top header with Radial Ink Drop Animation
                      Builder(
                        builder: (toggleCtx) => Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              InkDropThemeTransition.trigger(toggleCtx, ref);
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF232B25)
                                    : const Color(0xFFE9F0E3),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isDark
                                      ? MatchaColors.darkBorder
                                      : MatchaColors.lightBorder,
                                ),
                              ),
                              child: Icon(
                                isDark
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                size: 20,
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Profile Picture & Sign Out Action Row
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            ProfilePicturePickerSheet.show(context);
                          },
                          icon: const Icon(Icons.photo_camera_rounded, size: 14),
                          label: Text(
                            'Change PFP',
                            style: AppTypography.lexendText(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MatchaColors.royalIris,
                            side: const BorderSide(color: MatchaColors.royalIris),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmSignOut(context, ref),
                          icon: const Icon(Icons.logout_rounded, size: 14),
                          label: Text(
                            'Sign Out',
                            style: AppTypography.lexendText(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MatchaColors.alertDanger,
                            side: BorderSide(color: MatchaColors.alertDanger.withAlpha(120)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. Streamlined Navigation List Items with Consumer-Friendly Labels
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                children: [
                  _buildSectionHeader('STUDY TOOLS', textSecondary),
                  _buildDrawerItem(
                    icon: Icons.calendar_today_rounded,
                    title: 'Class Timetable',
                    subtitle: 'Weekly schedules & lecture timings',
                    color: MatchaColors.energeticCoral,
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ScheduleParserScreen(),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.auto_stories_rounded,
                    title: 'Document AI Tasks',
                    subtitle: 'Convert lecture slides into tasks',
                    color: MatchaColors.electricCyan,
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DocsToTodoScreen(),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.local_fire_department_rounded,
                    title: 'Streak Calendar',
                    subtitle: 'Track daily momentum & history',
                    color: MatchaColors.radiantAmber,
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const StreakCalendarScreen(),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.timer_outlined,
                    title: 'Focus Timer',
                    subtitle: 'Pomodoro sprints & study sessions',
                    color: MatchaColors.appleMint,
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const FocusTimerScreen(),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),

                  const SizedBox(height: 8),
                  _buildSectionHeader('COMMUNITY & REWARDS', textSecondary),
                  _buildDrawerItem(
                    icon: Icons.favorite_rounded,
                    title: 'Invite Friends',
                    subtitle: 'Share your study streak vibe',
                    color: MatchaColors.sakuraBlush,
                    onTap: () {
                      Navigator.of(context).pop();
                      ShareTheVibeDialog.show(context);
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.storefront_rounded,
                    title: 'Sparks Store',
                    subtitle: 'Redeem study boosters & badges',
                    color: MatchaColors.radiantAmber,
                    onTap: () {
                      Navigator.of(context).pop();
                      onNavigateTab?.call(3); // Tab 3: Store
                    },
                    isDark: isDark,
                  ),

                  const SizedBox(height: 8),
                  _buildSectionHeader('PREFERENCES', textSecondary),
                  _buildDrawerItem(
                    icon: Icons.dns_rounded,
                    title: 'Server Hub',
                    subtitle: 'API connection settings',
                    color: MatchaColors.matchaPrimary,
                    onTap: () {
                      Navigator.of(context).pop();
                      ServerSettingsSheet.show(context);
                    },
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            // 3. Clean App Version Footer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                'Syncra v0.5.3 • PTUT Academic Edition',
                textAlign: TextAlign.center,
                style: AppTypography.lexendText(
                  fontSize: 11,
                  color: textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 10, bottom: 4),
      child: Text(
        title,
        style: AppTypography.lexendText(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
        title: Text(
          title,
          style: AppTypography.lexendText(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppTypography.lexendText(
            fontSize: 10.5,
            color: isDark
                ? MatchaColors.darkTextSecondary
                : MatchaColors.lightTextSecondary,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 16),
        onTap: onTap,
      ),
    );
  }
}
