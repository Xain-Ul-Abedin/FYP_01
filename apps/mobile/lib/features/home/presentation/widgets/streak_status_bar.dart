import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/home_summary.dart';

class StreakStatusBar extends StatelessWidget {
  final String studentName;
  final String university;
  final int sparksBalance;
  final int streakDays;
  final int streakShields;
  final bool isDark;
  final VoidCallback? onProfileTap;

  const StreakStatusBar({
    super.key,
    required this.studentName,
    required this.university,
    required this.sparksBalance,
    required this.streakDays,
    required this.streakShields,
    this.isDark = false,
    this.onProfileTap,
  });

  factory StreakStatusBar.fromSummary({
    Key? key,
    required HomeSummary summary,
    bool isDark = false,
    VoidCallback? onProfileTap,
  }) {
    return StreakStatusBar(
      key: key,
      studentName: summary.studentName,
      university: summary.university,
      sparksBalance: summary.sparksBalance,
      streakDays: summary.currentStreak,
      streakShields: summary.streakShields,
      isDark: isDark,
      onProfileTap: onProfileTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final badgeBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final brandGreen = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaDeep;

    return Row(
      children: [
        // Avatar + Student Name
        GestureDetector(
          onTap: onProfileTap,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: brandGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: brandGreen.withAlpha(50),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.person_rounded, color: Colors.white, size: 24),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    studentName,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    university.contains('PTUT') ? 'PTUT Scholar' : university,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const Spacer(),

        // Streak Days Pill
        Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderCol),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFF7A00),
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                '$streakDays',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),

        // Sparks Balance Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderCol),
          ),
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, color: brandGreen, size: 18),
              const SizedBox(width: 3),
              Text(
                '$sparksBalance',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
