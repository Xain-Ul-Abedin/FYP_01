import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../domain/entities/home_summary.dart';

class DailyGoalCard extends StatelessWidget {
  final int progressPercentage;
  final List<bool> weekDayStatuses; // 7 days Mon..Sun
  final bool isDark;

  const DailyGoalCard({
    super.key,
    required this.progressPercentage,
    required this.weekDayStatuses,
    this.isDark = false,
  });

  factory DailyGoalCard.fromSummary({
    Key? key,
    required HomeSummary summary,
    bool isDark = false,
  }) {
    return DailyGoalCard(
      key: key,
      progressPercentage: summary.dailyGoalPercentage,
      weekDayStatuses: summary.weekDayStatuses,
      isDark: isDark,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : MatchaColors.pillDark;
    final limeColor = isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaLime;

    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.track_changes_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Daily Goal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(width: 4),
                  InfoTooltipButton(
                    title: 'Daily Goal & Streak Strip',
                    description:
                        'The 7-day capsule strip tracks your daily habit and focus completion across the week.',
                    bulletPoints: [
                      'Each capsule highlights when your daily minimum goals are met',
                      'Consecutive completed days build your active momentum streak',
                      'Streak shields auto-activate if a day is missed',
                    ],
                    color: Colors.white70,
                    size: 16,
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: limeColor.withAlpha(50),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$progressPercentage%',
                  style: TextStyle(
                    color: limeColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 7-Day Capsule Strip (matching user screenshot)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final isDone = index < weekDayStatuses.length ? weekDayStatuses[index] : false;
              final isToday = index == 4; // Example Friday focus

              return Column(
                children: [
                  Container(
                    width: 38,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isDone
                          ? limeColor
                          : (isToday
                              ? Colors.white.withAlpha(30)
                              : Colors.white.withAlpha(10)),
                      borderRadius: BorderRadius.circular(20),
                      border: isToday
                          ? Border.all(color: limeColor, width: 1.5)
                          : null,
                    ),
                    child: Center(
                      child: isDone
                          ? Icon(
                              Icons.check_rounded,
                              color: isDark ? MatchaColors.obsidian : MatchaColors.pillDark,
                              size: 18,
                            )
                          : Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(60),
                                shape: BoxShape.circle,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dayLabels[index],
                    style: TextStyle(
                      color: isToday
                          ? limeColor
                          : Colors.white.withAlpha(140),
                      fontSize: 10,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
