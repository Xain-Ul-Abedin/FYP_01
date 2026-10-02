import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';

class StreakShieldBanner extends StatelessWidget {
  final int streakShields;
  final int sparksBalance;
  final VoidCallback? onRepairStreak;

  const StreakShieldBanner({
    super.key,
    required this.streakShields,
    required this.sparksBalance,
    this.onRepairStreak,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF9A825).withAlpha(isDark ? 40 : 25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.shield_rounded,
              size: 24,
              color: Color(0xFFF9A825),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$streakShields Active Shields',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? MatchaColors.darkTextPrimary
                            : MatchaColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? MatchaColors.cardSurfaceLight : MatchaColors.lightBgSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '48H GRACE',
                        style: GoogleFonts.lexend(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFF9A825),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Guards your daily momentum from unforeseen missed sprints.',
                  style: GoogleFonts.lexend(
                    fontSize: 11,
                    color: isDark
                        ? MatchaColors.darkTextSecondary
                        : MatchaColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onRepairStreak != null)
            TextButton(
              onPressed: onRepairStreak,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Repair',
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? MatchaColors.darkMatchaAccent
                      : MatchaColors.matchaDeep,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
