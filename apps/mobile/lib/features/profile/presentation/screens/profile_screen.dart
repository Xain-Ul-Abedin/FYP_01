import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../auth/presentation/screens/login_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            Theme.of(context).brightness == Brightness.dark);

    String name = 'Zain Ul Abedin';
    String email = 'f21-bse-042@ptut.edu.pk';
    String rollNo = 'PTUT-F21-BSE-042';
    String university = 'Punjab Tianjin University of Technology';
    String major = 'BS Software Engineering';

    if (authState is Authenticated) {
      final user = authState.session.user;
      name = user.name.isNotEmpty ? user.name : name;
      email = user.email.isNotEmpty ? user.email : email;
      rollNo = user.rollNo.isNotEmpty ? user.rollNo : rollNo;
      university = user.university.isNotEmpty ? user.university : university;
      major = user.major.isNotEmpty ? user.major : major;
    }

    return Scaffold(
      backgroundColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Text(
                'Student Profile',
                style: GoogleFonts.lexend(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? MatchaColors.darkTextPrimary
                      : MatchaColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Academic credentials and workspace preferences',
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  color: isDark
                      ? MatchaColors.darkTextSecondary
                      : MatchaColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Student Identity Bento Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.surfaceCharcoal
                      : MatchaColors.lightCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaPrimary,
                      child: Text(
                        name.substring(0, 1).toUpperCase(),
                        style: GoogleFonts.lexend(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: isDark ? MatchaColors.obsidian : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: GoogleFonts.lexend(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? MatchaColors.darkTextPrimary
                            : MatchaColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        color: isDark
                            ? MatchaColors.darkTextSecondary
                            : MatchaColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? MatchaColors.cardSurfaceLight
                            : MatchaColors.lightCardAccent.withAlpha(120),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Verified Student Profile',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? MatchaColors.darkMatchaAccent
                              : MatchaColors.matchaDeep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Academic Details Section
              Text(
                'Academic Verification',
                style: GoogleFonts.lexend(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? MatchaColors.darkTextPrimary
                      : MatchaColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 10),

              _buildInfoTile(
                icon: Icons.badge_rounded,
                title: 'Student ID / Roll No',
                value: rollNo,
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _buildInfoTile(
                icon: Icons.account_balance_rounded,
                title: 'Institution',
                value: university,
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _buildInfoTile(
                icon: Icons.school_rounded,
                title: 'Major & Degree',
                value: major,
                isDark: isDark,
              ),
              const SizedBox(height: 20),

              // Preferences Section
              Text(
                'Preferences',
                style: GoogleFonts.lexend(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? MatchaColors.darkTextPrimary
                      : MatchaColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 10),

              // Dark Theme Switcher Tile
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dark Appearance',
                              style: GoogleFonts.lexend(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? MatchaColors.darkTextPrimary
                                    : MatchaColors.lightTextPrimary,
                              ),
                            ),
                            Text(
                              isDark ? 'Professional Matcha Noir' : 'Calm Matcha Sage',
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                color: isDark
                                    ? MatchaColors.darkTextSecondary
                                    : MatchaColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Switch.adaptive(
                      value: isDark,
                      activeTrackColor: MatchaColors.darkMatchaPrimary,
                      onChanged: (val) {
                        ref.read(themeModeProvider.notifier).toggleTheme();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Sign Out Button
              ElevatedButton.icon(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF352020)
                      : const Color(0xFFFDE8E8),
                  foregroundColor: MatchaColors.alertDanger,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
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
        color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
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
                    fontSize: 14,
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
}
