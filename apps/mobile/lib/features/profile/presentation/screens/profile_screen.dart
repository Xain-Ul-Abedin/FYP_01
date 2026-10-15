import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/ink_drop_theme_transition.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../../core/widgets/server_settings_sheet.dart';
import '../../../../core/widgets/syncra_top_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../avatar/presentation/providers/avatar_provider.dart';
import '../../../avatar/presentation/widgets/profile_picture_picker_sheet.dart';
import '../../../avatar/presentation/widgets/student_avatar_widget.dart';
import '../../../store/presentation/providers/store_provider.dart';
import '../../domain/entities/student_profile.dart';
import '../providers/profile_provider.dart';
import '../providers/profile_state.dart';
import '../widgets/change_password_sheet.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/edit_profile_dialog.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final storeState = ref.watch(storeControllerProvider);
    final avatarState = ref.watch(avatarControllerProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            Theme.of(context).brightness == Brightness.dark);

    final StudentProfile profile = profileState is ProfileLoaded
        ? profileState.profile
        : StudentProfile.initial();

    return Scaffold(
      backgroundColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: _buildLoadedContent(
          context,
          ref,
          profile,
          isDark,
          storeState.sparksBalance,
          avatarState,
        ),
      ),
    );
  }

  Widget _buildLoadedContent(
    BuildContext context,
    WidgetRef ref,
    StudentProfile profile,
    bool isDark,
    int liveSparks,
    AvatarState avatarState,
  ) {
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 0. Unified Global Top Bar
          const SyncraTopBar(
            customTitle: 'Profile',
            customSubtitle: 'Student Identity',
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Student Profile',
                    style: AppTypography.bubbleHeading(
                      fontSize: 24,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Academic credentials and preferences',
                    style: AppTypography.lexendText(
                      fontSize: 13,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
              const InfoTooltipButton(
                title: 'Student Identity & Verification',
                description:
                    'Your profile links directly to institutional records for academic verification and sprint metrics.',
                bulletPoints: [
                  'Institutional email matches university domain',
                  'Session tokens stored in encrypted hardware keystore',
                  'Academic progress syncs to private database',
                ],
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Hero Identity Bento Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF222B25),
                        const Color(0xFF1B231D),
                      ]
                    : [
                        const Color(0xFFF0F7E6),
                        const Color(0xFFE2EED0),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark
                    ? MatchaColors.darkBorder
                    : const Color(0xFFD3E7B7),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 50 : 15),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  right: -25,
                  bottom: -35,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary.withAlpha(20)
                            : MatchaColors.matchaPrimary.withAlpha(20),
                        width: 18,
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    // Avatar with Edit Button
                    Center(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: () => ProfilePicturePickerSheet.show(context),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: MatchaColors.royalIris,
                                  width: 2.5,
                                ),
                              ),
                              child: StudentAvatarWidget(
                                config: avatarState.currentConfig,
                                size: 76,
                                showAura: true,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                ProfilePicturePickerSheet.show(context);
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: MatchaColors.royalIris,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isDark
                                        ? MatchaColors.surfaceCharcoal
                                        : Colors.white,
                                    width: 2.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.photo_camera_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      profile.name,
                      style: AppTypography.bubbleHeading(
                        fontSize: 20,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.email,
                      style: AppTypography.lexendText(
                        fontSize: 12.5,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (profile.bio.isNotEmpty) ...[
                      Text(
                        profile.bio,
                        textAlign: TextAlign.center,
                        style: AppTypography.lexendText(
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Verified Badge Row
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary.withAlpha(35)
                                : MatchaColors.softMint,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? MatchaColors.darkMatchaPrimary.withAlpha(50)
                                  : MatchaColors.matchaPrimary.withAlpha(40),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Verified Student Profile',
                                style: GoogleFonts.lexend(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? MatchaColors.darkMatchaPrimary
                                      : MatchaColors.matchaDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Academic Stats Bento Row
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  label: 'Focus Hours',
                  value: '${profile.focusHours}h',
                  icon: Icons.hourglass_top_rounded,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricTile(
                  label: 'Sparks',
                  value: '$liveSparks',
                  icon: Icons.bolt_rounded,
                  isDark: isDark,
                  accentColor: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricTile(
                  label: 'Completed',
                  value: '${profile.completedTasks}',
                  icon: Icons.check_circle_outline_rounded,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Academic Information Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Academic Verification',
                style: AppTypography.bubbleHeading(
                  fontSize: 16,
                  color: textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  EditProfileDialog.show(
                    context,
                    profile: profile,
                    onSave: ({
                      required academicYear,
                      required bio,
                      required major,
                      required name,
                      required rollNo,
                      required semester,
                      required university,
                    }) {
                      ref
                          .read(profileControllerProvider.notifier)
                          .updateProfileDetails(
                            name: name,
                            rollNo: rollNo,
                            university: university,
                            major: major,
                            academicYear: academicYear,
                            semester: semester,
                            bio: bio,
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Academic profile updated',
                            style: GoogleFonts.lexend(),
                          ),
                          backgroundColor: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaDeep,
                        ),
                      );
                    },
                  );
                },
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text(
                  'Edit Details',
                  style: GoogleFonts.lexend(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _buildInfoTile(
            icon: Icons.badge_rounded,
            title: 'Student ID / Roll Number',
            value: profile.rollNo,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildInfoTile(
            icon: Icons.account_balance_rounded,
            title: 'Institution',
            value: profile.university,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildInfoTile(
            icon: Icons.school_rounded,
            title: 'Major & Degree',
            value: profile.major,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildInfoTile(
            icon: Icons.calendar_month_rounded,
            title: 'Academic Standing',
            value: '${profile.academicYear} | ${profile.semester}',
            isDark: isDark,
          ),
          const SizedBox(height: 22),

          // Security & Password Section
          Text(
            'Account Security',
            style: AppTypography.bubbleHeading(
              fontSize: 16,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          Material(
            color:
                isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isDark
                    ? MatchaColors.darkBorder
                    : MatchaColors.lightBorder,
              ),
            ),
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.cardSurface
                      : MatchaColors.lightCardAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lock_reset_rounded,
                  color: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep,
                  size: 22,
                ),
              ),
              title: Text(
                'Change Password',
                style: AppTypography.lexendText(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              subtitle: Text(
                'Update your login credentials',
                style: AppTypography.lexendText(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                ChangePasswordSheet.show(
                  context,
                  onChangePassword: ({
                    required currentPassword,
                    required newPassword,
                  }) {
                    return ref
                        .read(profileControllerProvider.notifier)
                        .changePassword(
                          currentPassword: currentPassword,
                          newPassword: newPassword,
                        );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 22),

          // Preferences: Audio, Haptics & Appearance Section
          Text(
            'Preferences & Feedback',
            style: AppTypography.bubbleHeading(
              fontSize: 16,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color:
                  isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark
                    ? MatchaColors.darkBorder
                    : MatchaColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                // Sound Effects Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.volume_up_rounded,
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep,
                            size: 22,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sound Effects',
                                  style: GoogleFonts.lexend(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                                Text(
                                  'Audio cues for timer and completions',
                                  style: GoogleFonts.lexend(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch.adaptive(
                      value: profile.soundEffectsEnabled,
                      activeTrackColor: MatchaColors.darkMatchaPrimary,
                      onChanged: (val) {
                        ref
                            .read(profileControllerProvider.notifier)
                            .toggleSoundEffects(val);
                      },
                    ),
                  ],
                ),
                Divider(
                  color: isDark
                      ? MatchaColors.darkBorder
                      : MatchaColors.lightBorder,
                  height: 18,
                ),

                // Haptic Feedback Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.vibration_rounded,
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep,
                            size: 22,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Haptic Vibration',
                                  style: GoogleFonts.lexend(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                                Text(
                                  'Tactile button and habit toggles',
                                  style: GoogleFonts.lexend(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch.adaptive(
                      value: profile.hapticFeedbackEnabled,
                      activeTrackColor: MatchaColors.darkMatchaPrimary,
                      onChanged: (val) {
                        ref
                            .read(profileControllerProvider.notifier)
                            .toggleHaptics(val);
                      },
                    ),
                  ],
                ),
                Divider(
                  color: isDark
                      ? MatchaColors.darkBorder
                      : MatchaColors.lightBorder,
                  height: 18,
                ),

                // Dark Mode Switcher
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep,
                            size: 22,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dark Appearance',
                                  style: GoogleFonts.lexend(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                                Text(
                                  isDark ? 'Matcha Noir' : 'Matcha Sage',
                                  style: GoogleFonts.lexend(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Builder(
                      builder: (switchCtx) => Switch.adaptive(
                        value: isDark,
                        activeTrackColor: MatchaColors.darkMatchaPrimary,
                        onChanged: (val) {
                          InkDropThemeTransition.trigger(switchCtx, ref);
                        },
                      ),
                    ),
                  ],
                ),
                Divider(
                  color: isDark
                      ? MatchaColors.darkBorder
                      : MatchaColors.lightBorder,
                  height: 18,
                ),
                // Backend Server Hub Switcher
                GestureDetector(
                  onTap: () => ServerSettingsSheet.show(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.dns_rounded,
                              color: isDark
                                  ? MatchaColors.darkMatchaPrimary
                                  : MatchaColors.matchaDeep,
                              size: 22,
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Backend Server Hub',
                                  style: GoogleFonts.lexend(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                                Text(
                                  'Switch PC LAN IP / Emulator / Cloud',
                                  style: GoogleFonts.lexend(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sign Out Button
          ElevatedButton.icon(
            onPressed: () => _confirmSignOut(context, ref),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(
              'Sign Out',
              style: GoogleFonts.lexend(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark
                  ? const Color(0xFF2E2424)
                  : const Color(0xFFFDE8E8),
              foregroundColor: MatchaColors.alertDanger,
              padding: const EdgeInsets.symmetric(vertical: 15),
              elevation: 0,
              shape: const StadiumBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Delete Account Button
          OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await DeleteAccountDialog.show(
                context,
                studentEmail: profile.email,
                onDeleteConfirmed: (code) async {
                  return await ref
                      .read(profileControllerProvider.notifier)
                      .deleteAccount(code);
                },
              );

              if (confirmed == true && context.mounted) {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Your account and all associated data have been permanently deleted.',
                        style: GoogleFonts.lexend(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      backgroundColor: const Color(0xFF151C16),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  );
                }
              }
            },
            icon: const Icon(
              Icons.delete_forever_rounded,
              size: 18,
              color: MatchaColors.alertDanger,
            ),
            label: Text(
              'Delete Student Account',
              style: GoogleFonts.lexend(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: MatchaColors.alertDanger,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: BorderSide(
                color: MatchaColors.alertDanger.withAlpha(isDark ? 90 : 70),
                width: 1.2,
              ),
              shape: const StadiumBorder(),
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required bool isDark,
    Color? accentColor,
  }) {
    final effectiveAccent = accentColor ??
        (isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: effectiveAccent),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.bubbleHeading(
              fontSize: 17,
              color: isDark
                  ? MatchaColors.darkTextPrimary
                  : MatchaColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.lexendText(
              fontSize: 11,
              color: isDark
                  ? MatchaColors.darkTextSecondary
                  : MatchaColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: isDark
                ? MatchaColors.darkMatchaPrimary
                : MatchaColors.matchaPrimary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.lexend(
                    fontSize: 11,
                    color: isDark
                        ? MatchaColors.darkTextSecondary
                        : MatchaColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.lexend(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? MatchaColors.darkTextPrimary
                        : MatchaColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text(
                'Cancel',
                style: GoogleFonts.lexend(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                foregroundColor: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
                side: BorderSide(
                  color: isDark ? const Color(0xFF3E4742) : const Color(0xFFD1D5DB),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.of(context).pop();
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: Text(
                'Sign Out',
                style: GoogleFonts.lexend(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: MatchaColors.alertDanger,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                elevation: 0,
              ),
            ),
          ],
        );
      },
    );
  }
}
