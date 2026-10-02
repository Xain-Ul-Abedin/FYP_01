import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';

class HabitVelocitySplineCard extends StatelessWidget {
  final int totalHabits;
  final int completedHabits;
  final int velocityPercentage;
  final bool isDark;

  const HabitVelocitySplineCard({
    super.key,
    required this.totalHabits,
    required this.completedHabits,
    required this.velocityPercentage,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    final upcoming = totalHabits > completedHabits ? totalHabits - completedHabits : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.surfaceCharcoal : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 40 : 10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 3 Metric Capsules (Image 1 Style)
          Row(
            children: [
              Expanded(
                child: _buildMetricCapsule(
                  count: '$totalHabits',
                  label: 'Total',
                  icon: Icons.grid_view_rounded,
                  accentColor: MatchaColors.royalIris,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricCapsule(
                  count: '$completedHabits',
                  label: 'Completed',
                  icon: Icons.check_circle_rounded,
                  accentColor: MatchaColors.appleMint,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricCapsule(
                  count: '$upcoming',
                  label: 'Upcoming',
                  icon: Icons.schedule_rounded,
                  accentColor: MatchaColors.radiantAmber,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Percentage & Headline
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$velocityPercentage%',
                    style: AppTypography.bubbleHeading(
                      fontSize: 34,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    'Average sprint velocity',
                    style: AppTypography.lexendText(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.appleMint.withAlpha(30)
                      : MatchaColors.softMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '+12% vs last week',
                  style: AppTypography.lexendText(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: MatchaColors.appleMint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Smooth Cubic Spline Chart (fl_chart)
          SizedBox(
            height: 80,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 20,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        const months = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
                        final index = value.toInt();
                        if (index >= 0 && index < months.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              months[index],
                              style: GoogleFonts.lexend(
                                fontSize: 10,
                                color: textSecondary,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 4,
                minY: 0,
                maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 45),
                      FlSpot(1, 62),
                      FlSpot(2, 50),
                      FlSpot(3, 85),
                      FlSpot(4, 78),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: MatchaColors.energeticCoral,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: index == 3 ? 5 : 3,
                          color: index == 3 ? Colors.white : MatchaColors.energeticCoral,
                          strokeWidth: index == 3 ? 3 : 0,
                          strokeColor: MatchaColors.energeticCoral,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          MatchaColors.energeticCoral.withAlpha(45),
                          MatchaColors.energeticCoral.withAlpha(0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCapsule({
    required String count,
    required String label,
    required IconData icon,
    required Color accentColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? MatchaColors.cardSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: accentColor),
          const SizedBox(height: 4),
          Text(
            count,
            style: AppTypography.bubbleHeading(
              fontSize: 17,
              color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
            ),
          ),
          Text(
            label,
            style: AppTypography.lexendText(
              fontSize: 10.5,
              color: isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
