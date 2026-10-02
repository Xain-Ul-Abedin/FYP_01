import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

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
              // Header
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
                        'Collaborative accountability & shared contracts',
                        style: GoogleFonts.lexend(
                          fontSize: 13,
                          color: isDark
                              ? MatchaColors.darkTextSecondary
                              : MatchaColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.group_add_rounded,
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaPrimary,
                      size: 28,
                    ),
                    onPressed: () {
                      _showJoinSquadDialog(context, isDark);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Active Squad Primary Bento Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            const Color(0xFF222B25),
                            const Color(0xFF1B231D),
                          ]
                        : [
                            const Color(0xFFF2EAF9),
                            const Color(0xFFE8DBF4),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : const Color(0xFFD6C2EB),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7E57C2).withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Active Contract',
                            style: GoogleFonts.lexend(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF7E57C2),
                            ),
                          ),
                        ),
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
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Algorithms & Data Structures Squad',
                      style: GoogleFonts.lexend(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? MatchaColors.darkTextPrimary
                            : MatchaColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Target: 15 combined sprint hours this week',
                      style: GoogleFonts.lexend(
                        fontSize: 13,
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
                            ? MatchaColors.darkBorder
                            : Colors.white.withAlpha(180),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF7E57C2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '10.8 / 15.0 hrs completed',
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
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF7E57C2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Peer Activity Section Header
              Text(
                'Squad Peers & Standings',
                style: GoogleFonts.lexend(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? MatchaColors.darkTextPrimary
                      : MatchaColors.lightTextPrimary,
                ),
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

              const SizedBox(height: 24),
              // Action Buttons
              OutlinedButton.icon(
                onPressed: () => _showJoinSquadDialog(context, isDark),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Join Another Squad with Code'),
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
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: isLead
                ? (isDark
                    ? MatchaColors.darkMatchaPrimary
                    : MatchaColors.matchaPrimary)
                : (isDark
                    ? MatchaColors.cardSurfaceLight
                    : MatchaColors.lightBgSurface),
            child: Text(
              name.substring(0, 1).toUpperCase(),
              style: GoogleFonts.lexend(
                fontWeight: FontWeight.w700,
                color: isLead
                    ? (isDark ? MatchaColors.obsidian : Colors.white)
                    : (isDark
                        ? MatchaColors.darkTextPrimary
                        : MatchaColors.lightTextPrimary),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? MatchaColors.darkTextPrimary
                        : MatchaColors.lightTextPrimary,
                  ),
                ),
                Text(
                  role,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: isDark
                        ? MatchaColors.darkTextSecondary
                        : MatchaColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hours,
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? MatchaColors.darkTextPrimary
                      : MatchaColors.lightTextPrimary,
                ),
              ),
              Text(
                streak,
                style: GoogleFonts.lexend(
                  fontSize: 11,
                  color: MatchaColors.alertWarning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showJoinSquadDialog(BuildContext context, bool isDark) {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Join Study Squad',
          style: GoogleFonts.lexend(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the 6-character squad invite code from your peer.',
              style: GoogleFonts.lexend(
                fontSize: 13,
                color: isDark
                    ? MatchaColors.darkTextSecondary
                    : MatchaColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              style: GoogleFonts.lexend(
                letterSpacing: 4,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
              decoration: const InputDecoration(
                hintText: 'SYNCRA',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.lexend(
                color: isDark
                    ? MatchaColors.darkTextMuted
                    : MatchaColors.lightTextMuted,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Squad code ${codeController.text} submitted for verification.',
                    style: GoogleFonts.lexend(),
                  ),
                  backgroundColor: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.pillDark,
                ),
              );
            },
            child: const Text('Join Squad'),
          ),
        ],
      ),
    );
  }
}
