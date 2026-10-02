import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/info_tooltip_button.dart';

class SquadsScreen extends StatelessWidget {
  const SquadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              // Header with Title and Info Tooltip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Study Squads',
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
                        'Collaborative accountability & contracts',
                        style: GoogleFonts.lexend(
                          fontSize: 13,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const InfoTooltipButton(
                        title: 'Study Squad Accountability',
                        description:
                            'Study squads link peer study sessions together through shared academic contracts.',
                        bulletPoints: [
                          'Sprint hours from Pomodoro sessions accumulate towards the squad goal',
                          'Squads reaching weekly targets earn bonus sparks and leaderboard crests',
                          'Members can ping inactive peers for real-time study sessions',
                        ],
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Join or Create Squad',
                        icon: Icon(
                          Icons.group_add_rounded,
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary
                              : MatchaColors.matchaPrimary,
                          size: 26,
                        ),
                        onPressed: () {
                          _showJoinSquadDialog(context, isDark);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Active Squad Primary Bento Card (Organic Concentric Styling)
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
                    // Concentric Decorative Ring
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary.withAlpha(35)
                                    : MatchaColors.softMint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'ACTIVE SPRINT CONTRACT',
                                style: GoogleFonts.lexend(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: isDark
                                      ? MatchaColors.darkMatchaPrimary
                                      : MatchaColors.matchaDeep,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  '4 Peers Active',
                                  style: GoogleFonts.lexend(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? MatchaColors.darkTextSecondary
                                        : MatchaColors.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const InfoTooltipButton(
                                  title: 'Sprint Contract Rules',
                                  description:
                                      'Target: 15 combined focus hours per week across all 4 squad members.',
                                  bulletPoints: [
                                    'Current progress: 10.8 / 15.0 hrs (72%)',
                                    'Target resets every Monday at 00:00 UTC',
                                    'Contract completion awards +100 Sparks to each peer',
                                  ],
                                  size: 16,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Algorithms & Systems Squad',
                          style: GoogleFonts.lexend(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? MatchaColors.darkTextPrimary
                                : MatchaColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Target: 15 combined study hours this sprint',
                          style: GoogleFonts.lexend(
                            fontSize: 12.5,
                            color: isDark
                                ? MatchaColors.darkTextSecondary
                                : MatchaColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: 0.72,
                            minHeight: 8,
                            backgroundColor: isDark
                                ? Colors.black26
                                : Colors.white.withAlpha(180),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDark
                                  ? MatchaColors.darkMatchaPrimary
                                  : MatchaColors.matchaDeep,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '10.8 / 15.0 hrs logged',
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? MatchaColors.darkTextSecondary
                                    : MatchaColors.lightTextSecondary,
                              ),
                            ),
                            Text(
                              '72%',
                              style: GoogleFonts.lexend(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Peer Activity Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Squad Leaderboard & Velocity',
                    style: GoogleFonts.lexend(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? MatchaColors.darkTextPrimary
                          : MatchaColors.lightTextPrimary,
                    ),
                  ),
                  const InfoTooltipButton(
                    title: 'Peer Velocity Calculation',
                    description:
                        'Velocity measures consistency and completed sprint sessions during the current academic sprint cycle.',
                    bulletPoints: [
                      'Hours are automatically credited when completing Focus Timer sessions',
                      'Daily streaks contribute to squad ranking badges',
                    ],
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Squad members list
              _buildSquadMember(
                name: 'Zain Ul Abedin (You)',
                role: 'Sprint Captain',
                hours: '3.8 hrs',
                streak: '7 days',
                isDark: isDark,
                isLead: true,
              ),
              const SizedBox(height: 10),
              _buildSquadMember(
                name: 'Bilal Ahmed',
                role: 'Member',
                hours: '3.2 hrs',
                streak: '5 days',
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _buildSquadMember(
                name: 'Hamza Malik',
                role: 'Member',
                hours: '2.4 hrs',
                streak: '6 days',
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _buildSquadMember(
                name: 'Areeba Tariq',
                role: 'Member',
                hours: '1.4 hrs',
                streak: '4 days',
                isDark: isDark,
              ),

              const SizedBox(height: 20),

              // Action Buttons
              OutlinedButton.icon(
                onPressed: () => _showJoinSquadDialog(context, isDark),
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                label: const Text('Join Squad via Code'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  foregroundColor: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.pillDark,
                  textStyle: GoogleFonts.lexend(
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

  Widget _buildSquadMember({
    required String name,
    required String role,
    required String hours,
    required String streak,
    required bool isDark,
    bool isLead = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isLead
              ? (isDark
                  ? MatchaColors.darkMatchaPrimary.withAlpha(120)
                  : MatchaColors.matchaPrimary.withAlpha(120))
              : (isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder),
          width: isLead ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 25 : 6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: isLead
                ? (isDark
                    ? MatchaColors.darkMatchaPrimary
                    : MatchaColors.matchaPrimary)
                : (isDark ? const Color(0xFF2C3530) : const Color(0xFFE5EDE0)),
            child: Text(
              name.substring(0, 1),
              style: GoogleFonts.lexend(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isLead
                    ? (isDark ? MatchaColors.obsidian : Colors.white)
                    : (isDark
                        ? MatchaColors.darkTextPrimary
                        : MatchaColors.lightTextPrimary),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.lexend(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? MatchaColors.darkTextPrimary
                            : MatchaColors.lightTextPrimary,
                      ),
                    ),
                    if (isLead) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark
                              ? MatchaColors.darkMatchaPrimary.withAlpha(30)
                              : MatchaColors.softMint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Captain',
                          style: GoogleFonts.lexend(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? MatchaColors.darkMatchaPrimary
                                : MatchaColors.matchaDeep,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$hours logged this week',
                  style: GoogleFonts.lexend(
                    fontSize: 11.5,
                    color: isDark
                        ? MatchaColors.darkTextSecondary
                        : MatchaColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2A281E)
                  : const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFF59E0B).withAlpha(80),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 14,
                  color: Color(0xFFD97706),
                ),
                const SizedBox(width: 4),
                Text(
                  streak,
                  style: GoogleFonts.lexend(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFD97706),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showJoinSquadDialog(BuildContext context, bool isDark) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor:
            isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          'Join Study Squad',
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: isDark
                ? MatchaColors.darkTextPrimary
                : MatchaColors.lightTextPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the 6-character squad code shared by your study lead:',
              style: GoogleFonts.lexend(
                fontSize: 13,
                color: isDark
                    ? MatchaColors.darkTextSecondary
                    : MatchaColors.lightTextSecondary,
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
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.lexend(
                color: isDark
                    ? MatchaColors.darkTextSecondary
                    : MatchaColors.lightTextSecondary,
              ),
            ),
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
                  backgroundColor: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark
                  ? MatchaColors.darkMatchaPrimary
                  : MatchaColors.matchaPrimary,
              foregroundColor:
                  isDark ? MatchaColors.obsidian : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Connect',
              style: GoogleFonts.lexend(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
