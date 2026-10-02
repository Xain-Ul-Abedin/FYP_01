import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/typography.dart';
import '../../../avatar/presentation/providers/avatar_provider.dart';
import '../../../avatar/presentation/widgets/avatar_customizer_sheet.dart';
import '../../../avatar/presentation/widgets/student_avatar_widget.dart';
import '../../../habits/presentation/widgets/focus_timer_sheet.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../profile/presentation/providers/profile_state.dart';
import '../../../squads/presentation/widgets/share_the_vibe_dialog.dart';

class SideNavigationDrawer extends ConsumerWidget {
  final Function(int)? onNavigateTab;

  const SideNavigationDrawer({
    super.key,
    this.onNavigateTab,
  });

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
            // Student Profile Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
                          AvatarCustomizerSheet.show(context);
                        },
                        child: StudentAvatarWidget(
                          config: avatarState.currentConfig,
                          size: 58,
                          showAura: true,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              studentName,
                              style: AppTypography.lexendText(
                                fontSize: 16,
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
                                fontSize: 11.5,
                                color: textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: MatchaColors.royalIris.withAlpha(25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                university.contains('PTUT')
                                    ? 'PTUT Scholar • 8th Sem'
                                    : university,
                                style: AppTypography.lexendText(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: MatchaColors.royalIris,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Avatar Studio CTA Pill
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        AvatarCustomizerSheet.show(context);
                      },
                      icon: const Icon(Icons.palette_outlined, size: 16),
                      label: Text(
                        'Customize Student Avatar',
                        style: AppTypography.lexendText(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: MatchaColors.royalIris,
                        side: const BorderSide(color: MatchaColors.royalIris),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Navigation List Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                children: [
                  _buildSectionHeader('ACADEMIC COMMAND', textSecondary),
                  _buildDrawerItem(
                    icon: Icons.track_changes_rounded,
                    title: 'Coursework Sprint Radar',
                    subtitle: 'Finals Prep & Milestones Due',
                    color: MatchaColors.energeticCoral,
                    onTap: () {
                      Navigator.of(context).pop();
                      _showFeatureSheet(context, 'Coursework Sprint Radar',
                          'Real-time sprint tracker synchronizing course deliverables and thesis milestones with your squad.');
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.auto_stories_rounded,
                    title: 'Document & Resource Vault',
                    subtitle: 'Syllabus, Past Papers & Notes',
                    color: MatchaColors.electricCyan,
                    onTap: () {
                      Navigator.of(context).pop();
                      _showFeatureSheet(context, 'Document & Resource Vault',
                          'Encrypted local and cloud cache for academic PDFs, lecture slides, and student resources.');
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.psychology_rounded,
                    title: 'AI Study Assistant',
                    subtitle: 'Summarize Papers & Research',
                    color: MatchaColors.royalIris,
                    onTap: () {
                      Navigator.of(context).pop();
                      _showFeatureSheet(context, 'AI Study Assistant',
                          'Autonomous academic summarizer and concept breakdown engine trained on engineering coursework.');
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.timer_outlined,
                    title: 'Deep Work Focus Timer',
                    subtitle: 'Pomodoro & Deep Study Modes',
                    color: MatchaColors.appleMint,
                    onTap: () {
                      Navigator.of(context).pop();
                      FocusTimerSheet.show(
                        context,
                        onSessionCompleted: (duration, mode) {},
                      );
                    },
                    isDark: isDark,
                  ),

                  const SizedBox(height: 10),
                  _buildSectionHeader('COMMUNITY & REWARDS', textSecondary),
                  _buildDrawerItem(
                    icon: Icons.favorite_rounded,
                    title: 'Invite Friends ("Share the Vibe")',
                    subtitle: 'Unlock Team Streak Shields',
                    color: MatchaColors.sakuraBlush,
                    onTap: () {
                      Navigator.of(context).pop();
                      ShareTheVibeDialog.show(context);
                    },
                    isDark: isDark,
                  ),
                  _buildDrawerItem(
                    icon: Icons.storefront_rounded,
                    title: 'Sparks Rewards Store',
                    subtitle: 'Redeem Boosters & Badges',
                    color: MatchaColors.radiantAmber,
                    onTap: () {
                      Navigator.of(context).pop();
                      onNavigateTab?.call(2); // Tab 2: Store
                    },
                    isDark: isDark,
                  ),

                  const SizedBox(height: 10),
                  _buildSectionHeader('PREFERENCES & SYSTEM', textSecondary),
                  _buildDrawerItem(
                    icon: isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    title: 'Appearance Theme',
                    subtitle: isDark ? 'Obsidian Slate (Dark)' : 'Snow Oyster (Light)',
                    color: MatchaColors.royalIris,
                    trailing: Switch.adaptive(
                      value: isDark,
                      activeTrackColor: MatchaColors.royalIris,
                      onChanged: (val) {
                        ref.read(themeModeProvider.notifier).toggleTheme();
                      },
                    ),
                    onTap: () {
                      ref.read(themeModeProvider.notifier).toggleTheme();
                    },
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                'Syncra v0.1.0 • Built for PTUT Scholars',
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
      padding: const EdgeInsets.only(left: 12, top: 12, bottom: 6),
      child: Text(
        title,
        style: AppTypography.lexendText(
          fontSize: 10.5,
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
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: AppTypography.lexendText(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppTypography.lexendText(
            fontSize: 11,
            color: isDark
                ? MatchaColors.darkTextSecondary
                : MatchaColors.lightTextSecondary,
          ),
        ),
        trailing: trailing ??
            const Icon(Icons.chevron_right_rounded, size: 18),
        onTap: onTap,
      ),
    );
  }

  void _showFeatureSheet(
      BuildContext context, String title, String description) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: AppTypography.bubbleHeading(
                  fontSize: 22,
                  color: isDark
                      ? MatchaColors.darkTextPrimary
                      : MatchaColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: AppTypography.lexendText(
                  fontSize: 13.5,
                  color: isDark
                      ? MatchaColors.darkTextSecondary
                      : MatchaColors.lightTextSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MatchaColors.royalIris,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('Got it'),
              ),
            ],
          ),
        );
      },
    );
  }
}
