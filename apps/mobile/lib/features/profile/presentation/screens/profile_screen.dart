import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../store/presentation/providers/store_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final storeState = ref.watch(storeControllerProvider);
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        'Academic credentials and preferences',
                        style: GoogleFonts.lexend(
                          fontSize: 13,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const InfoTooltipButton(
                    title: 'Student Identity & Verification',
                    description:
                        'Your profile links directly to institutional records for academic verification.',
                    bulletPoints: [
                      'Institutional email matches domain whitelist',
                      'Session tokens stored in encrypted hardware keystore',
                      'Academic progress syncs to private cloud database',
                    ],
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Student Identity Bento Card (Concentric Matcha Curve)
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
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? MatchaColors.darkTextPrimary
                                : MatchaColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email,
                          style: GoogleFonts.lexend(
                            fontSize: 12.5,
                            color: isDark
                                ? MatchaColors.darkTextSecondary
                                : MatchaColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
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
                            const SizedBox(width: 4),
                            const InfoTooltipButton(
                              title: 'Verified Student Badge',
                              description:
                                  'Confirms authentic enrolment in Punjab Tianjin University of Technology.',
                              bulletPoints: [
                                'Grants access to university-wide study squad challenges',
                                'Enables academic sprint analytics verification',
                              ],
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Academic Statistics Bento Row
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      label: 'Focus Hours',
                      value: '18.5h',
                      icon: Icons.hourglass_top_rounded,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricTile(
                      label: 'Sparks',
                      value: '${storeState.sparksBalance}',
                      icon: Icons.electric_bolt_rounded,
                      isDark: isDark,
                      accentColor: const Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricTile(
                      label: 'Completed',
                      value: '42',
                      icon: Icons.check_circle_outline_rounded,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Academic Details Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                  const InfoTooltipButton(
                    title: 'Academic Verification',
                    description:
                        'These credentials are authenticated against institution registrar databases.',
                    size: 18,
                  ),
                ],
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
                'Appearance & Theme',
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
                  color: isDark ? MatchaColors.surfaceCharcoal : MatchaColors.lightCard,
                  borderRadius: BorderRadius.circular(20),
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
                              isDark ? 'Matcha Noir' : 'Matcha Sage',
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
                  elevation: 0,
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
            style: GoogleFonts.lexend(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark
                  ? MatchaColors.darkTextPrimary
                  : MatchaColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.lexend(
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
}
