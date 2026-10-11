import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/guest_auth_prompt_sheet.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../../core/widgets/syncra_top_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../auth/presentation/screens/register_screen.dart';
import '../../../avatar/domain/entities/student_avatar_config.dart';
import '../../../avatar/presentation/widgets/student_avatar_widget.dart';
import '../widgets/share_the_vibe_dialog.dart';

class SquadsScreen extends ConsumerStatefulWidget {
  const SquadsScreen({super.key});

  @override
  ConsumerState<SquadsScreen> createState() => _SquadsScreenState();
}

class _SquadsScreenState extends ConsumerState<SquadsScreen> {
  bool _isWeekly = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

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
              // 0. Unified Global Top Bar
              const SyncraTopBar(
                customTitle: 'Squads',
                customSubtitle: 'Study Teams',
              ),
              const SizedBox(height: 16),

              // Header with Bubble Title and Info Tooltip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Study Squads',
                        style: AppTypography.bubbleHeading(
                          fontSize: 24,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Collaborative sprint velocity and leaderboards',
                        style: AppTypography.lexendText(
                          fontSize: 12.5,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const InfoTooltipButton(
                        title: 'Study Squad Accountability',
                        description:
                            'Study squads link peer study sessions together through shared academic contracts and weekly sprint challenges.',
                        bulletPoints: [
                          'Focus hours from Pomodoro sessions accumulate towards the squad goal',
                          'Squads reaching weekly targets earn bonus sparks and leaderboard crests',
                          'Members can ping inactive peers for synchronized deep study sessions',
                        ],
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Invite Friends',
                        icon: const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: MatchaColors.royalIris,
                          size: 24,
                        ),
                        onPressed: () {
                          final authState = ref.read(authControllerProvider);
                          if (authState is Authenticated && authState.user.isGuest) {
                            GuestAuthPromptSheet.show(
                              context,
                              featureName: 'Peer Invitations',
                              featureDescription: 'Invite university classmates to your study accountability pods.',
                            );
                            return;
                          }
                          ShareTheVibeDialog.show(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (ref.watch(authControllerProvider) is Authenticated &&
                  (ref.watch(authControllerProvider) as Authenticated).user.isGuest) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: MatchaColors.royalIris.withAlpha(isDark ? 35 : 20),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: MatchaColors.royalIris.withAlpha(90)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MatchaColors.royalIris.withAlpha(50),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shield_outlined, color: MatchaColors.royalIris, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Guest Preview Mode',
                              style: GoogleFonts.lexend(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Create a verified student account to join live study squads and compete on leaderboards.',
                              style: GoogleFonts.lexend(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RegisterScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MatchaColors.royalIris,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Register', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],

              // Time Toggle (Weekly / Monthly)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? MatchaColors.surfaceCharcoal : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isWeekly = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _isWeekly
                                ? (isDark ? MatchaColors.royalIris : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: _isWeekly
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(isDark ? 30 : 10),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            'Weekly Velocity',
                            textAlign: TextAlign.center,
                            style: AppTypography.lexendText(
                              fontSize: 12.5,
                              fontWeight: _isWeekly ? FontWeight.w700 : FontWeight.w500,
                              color: _isWeekly
                                  ? (_isDarkColor(isDark))
                                  : textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isWeekly = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: !_isWeekly
                                ? (isDark ? MatchaColors.royalIris : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: !_isWeekly
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(isDark ? 30 : 10),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            'Monthly Sprint',
                            textAlign: TextAlign.center,
                            style: AppTypography.lexendText(
                              fontSize: 12.5,
                              fontWeight: !_isWeekly ? FontWeight.w700 : FontWeight.w500,
                              color: !_isWeekly
                                  ? (_isDarkColor(isDark))
                                  : textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // PODIUM LEADERBOARD BENTO HERO (Image 1 Style)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1E222D), const Color(0xFF16181F)]
                        : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isDark ? MatchaColors.darkBorder : const Color(0xFFC7D2FE),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Leaderboard Podium',
                          style: AppTypography.bubbleHeading(
                            fontSize: 17,
                            color: textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: MatchaColors.royalIris.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Active Tier',
                            style: AppTypography.lexendText(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: MatchaColors.royalIris,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Podium 3-Column Display (#2, #1, #3)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // #2 Rank (Sara Ahmed)
                        _buildPodiumColumn(
                          rank: '#2',
                          name: 'Sara Ahmed',
                          score: '6.5h (61%)',
                          heightOffset: 12,
                          config: StudentAvatarConfig.botanical(),
                          color: const Color(0xFF38BDF8),
                          isDark: isDark,
                        ),

                        // #1 Rank (Zain Ul Abedin - Crown Leader)
                        _buildPodiumColumn(
                          rank: '#1',
                          name: 'Zain (You)',
                          score: '9.2h (85%)',
                          heightOffset: 28,
                          isWinner: true,
                          config: StudentAvatarConfig.logicSystems(),
                          color: const Color(0xFFFFB800),
                          isDark: isDark,
                        ),

                        // #3 Rank (Hamza Tariq)
                        _buildPodiumColumn(
                          rank: '#3',
                          name: 'Hamza Tariq',
                          score: '5.1h (52%)',
                          heightOffset: 0,
                          config: StudentAvatarConfig.codeArchitect(),
                          color: const Color(0xFFF97316),
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Active Sprint Challenge Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(isDark ? 30 : 8),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: MatchaColors.appleMint.withAlpha(30),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'ACTIVE SPRINT CONTRACT',
                            style: AppTypography.lexendText(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: MatchaColors.appleMint,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Text(
                          'Due in 18 Hours',
                          style: AppTypography.lexendText(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: MatchaColors.energeticCoral,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Algorithms & Systems Squad',
                      style: AppTypography.lexendText(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Target: 15 combined study hours across 4 peers',
                      style: AppTypography.lexendText(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: 0.72,
                        minHeight: 8,
                        backgroundColor: isDark ? const Color(0xFF272C3A) : const Color(0xFFE2E8F0),
                        valueColor: const AlwaysStoppedAnimation<Color>(MatchaColors.appleMint),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '10.8 / 15.0 hrs logged',
                          style: AppTypography.lexendText(
                            fontSize: 11.5,
                            color: textSecondary,
                          ),
                        ),
                        Text(
                          '72% Complete',
                          style: AppTypography.lexendText(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: MatchaColors.appleMint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // "SHARE THE VIBE" COLLABORATIVE INVITE CARD (Image 2 Style)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF231C28), const Color(0xFF1B1822)]
                        : [const Color(0xFFFFF0F5), const Color(0xFFFDE8E8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? const Color(0xFF4A354E) : const Color(0xFFFED7D7),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCC00),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFCC00).withAlpha(60),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.group_add_rounded,
                        color: Color(0xFF1B1D24),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Share the vibe',
                            style: AppTypography.bubbleHeading(
                              fontSize: 18,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Invite classmates to activate squad streak recovery protection.',
                            style: AppTypography.lexendText(
                              fontSize: 11.5,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () => ShareTheVibeDialog.show(context),
                            child: Text(
                              '+ Invite Friends via Link >',
                              style: AppTypography.lexendText(
                                fontSize: 12,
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
              ),
              const SizedBox(height: 18),

              // Join Squad via Code Button
              OutlinedButton.icon(
                onPressed: () {
                  final authState = ref.read(authControllerProvider);
                  if (authState is Authenticated && authState.user.isGuest) {
                    GuestAuthPromptSheet.show(
                      context,
                      featureName: 'Study Squad Access',
                      featureDescription: 'Collaborate live with peers, share sprint velocity, and compete on student leaderboards.',
                    );
                    return;
                  }
                  _showJoinSquadDialog(context, isDark);
                },
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                label: const Text('Join Squad via Code'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(
                    color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  foregroundColor: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
                  textStyle: AppTypography.lexendText(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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

  Color _isDarkColor(bool isDark) {
    return isDark ? Colors.white : MatchaColors.royalIris;
  }

  Widget _buildPodiumColumn({
    required String rank,
    required String name,
    required String score,
    required double heightOffset,
    required StudentAvatarConfig config,
    required Color color,
    required bool isDark,
    bool isWinner = false,
  }) {
    return Column(
      children: [
        if (isWinner)
          const Icon(
            Icons.military_tech_rounded,
            color: Color(0xFFFFB800),
            size: 26,
          )
        else
          const SizedBox(height: 26),
        const SizedBox(height: 4),

        // Avatar
        StudentAvatarWidget(
          config: config,
          size: isWinner ? 54 : 44,
          showAura: isWinner,
        ),
        const SizedBox(height: 6),

        // Name
        Text(
          name,
          style: AppTypography.lexendText(
            fontSize: isWinner ? 12 : 11,
            fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500,
            color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
          ),
        ),

        // Score
        Text(
          score,
          style: AppTypography.lexendText(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 8),

        // Podium Block
        Container(
          width: 72,
          height: 48 + heightOffset,
          decoration: BoxDecoration(
            color: isWinner
                ? MatchaColors.royalIris
                : (isDark ? const Color(0xFF2E384D) : const Color(0xFFC7D2FE)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(15),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              rank,
              style: AppTypography.bubbleHeading(
                fontSize: 18,
                color: isWinner ? Colors.white : (isDark ? Colors.white : MatchaColors.royalIris),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showJoinSquadDialog(BuildContext context, bool isDark) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Join Study Squad',
          style: AppTypography.bubbleHeading(
            fontSize: 18,
            color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the 6-character squad code shared by your study lead:',
              style: AppTypography.lexendText(
                fontSize: 13,
                color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: 'e.g. SQ-9021',
                filled: true,
                fillColor: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Connected to squad ${controller.text.trim()}!',
                    style: GoogleFonts.lexend(),
                  ),
                  backgroundColor: MatchaColors.royalIris,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MatchaColors.royalIris,
              foregroundColor: Colors.white,
            ),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
}
