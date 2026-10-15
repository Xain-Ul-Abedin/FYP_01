import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/info_tooltip_button.dart';

class WeeklyStudyBarChartCard extends StatefulWidget {
  final bool isDark;
  final List<double> dailyHours; // 7 days Mon..Sun

  const WeeklyStudyBarChartCard({
    super.key,
    this.isDark = false,
    this.dailyHours = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
  });

  @override
  State<WeeklyStudyBarChartCard> createState() =>
      _WeeklyStudyBarChartCardState();
}

class _WeeklyStudyBarChartCardState extends State<WeeklyStudyBarChartCard> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final primaryBarColor = isDark
        ? MatchaColors.darkMatchaPrimary
        : MatchaColors.matchaDeep;
    final highlightBarColor = isDark
        ? MatchaColors.appleMint
        : MatchaColors.matchaPrimary;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    final totalHours = widget.dailyHours.fold<double>(0.0, (sum, val) => sum + val);
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final daysMetTarget = widget.dailyHours.where((h) => h >= 4.0).length;
    final maxHour = widget.dailyHours.isEmpty
        ? 8.0
        : widget.dailyHours.reduce((a, b) => a > b ? a : b);
    final chartMaxY = maxHour > 6.0 ? (maxHour + 2.0).ceilToDouble() : 8.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 50 : 15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                          : MatchaColors.softMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.bar_chart_rounded,
                      color: primaryBarColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Focus Analytics',
                            style: AppTypography.bubbleHeading(
                              fontSize: 16,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const InfoTooltipButton(
                            title: 'Weekly Focus Hours',
                            description:
                                'Visualizes your synchronized daily focus sessions and coursework sprint durations.',
                            bulletPoints: [
                              'Target velocity line set at 4.0 hours daily',
                              'Tap any day bar to inspect exact recorded hours',
                              'Sprints automatically aggregate from Pomodoro timers',
                            ],
                            size: 15,
                          ),
                        ],
                      ),
                      Text(
                        'Weekly Study Distribution',
                        style: AppTypography.lexendText(
                          fontSize: 11,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? MatchaColors.cardSurface
                      : MatchaColors.softMint.withAlpha(120),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? MatchaColors.darkBorder
                        : MatchaColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '${totalHours.toStringAsFixed(1)}h',
                      style: AppTypography.bubbleHeading(
                        fontSize: 13,
                        color: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.matchaDeep,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'total',
                      style: AppTypography.lexendText(
                        fontSize: 10.5,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Bar Chart Canvas
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: chartMaxY,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => isDark
                        ? MatchaColors.obsidian
                        : const Color(0xFF1E293B),
                    tooltipRoundedRadius: 10,
                    tooltipPadding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${dayLabels[group.x.toInt()]}\n${rod.toY.toStringAsFixed(1)}h',
                        GoogleFonts.lexend(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      );
                    },
                  ),
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          barTouchResponse == null ||
                          barTouchResponse.spot == null) {
                        _touchedIndex = -1;
                        return;
                      }
                      _touchedIndex =
                          barTouchResponse.spot!.touchedBarGroupIndex;
                      HapticFeedback.selectionClick();
                    });
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 2,
                      getTitlesWidget: (value, meta) {
                        if (value == 0 || value > chartMaxY - 1) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          '${value.toInt()}h',
                          style: GoogleFonts.lexend(
                            color: textSecondary.withAlpha(150),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= dayLabels.length) {
                          return const SizedBox.shrink();
                        }
                        final isTouched = idx == _touchedIndex;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            dayLabels[idx],
                            style: GoogleFonts.lexend(
                              color: isTouched
                                  ? (isDark
                                      ? MatchaColors.darkMatchaPrimary
                                      : MatchaColors.matchaDeep)
                                  : textSecondary,
                              fontWeight: isTouched
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 11,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 2,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: isDark
                          ? MatchaColors.darkBorder.withAlpha(80)
                          : MatchaColors.lightBorder.withAlpha(120),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    );
                  },
                ),
                barGroups: List.generate(7, (index) {
                  final isTouched = index == _touchedIndex;
                  final val = index < widget.dailyHours.length
                      ? widget.dailyHours[index]
                      : 0.0;
                  final exceedsTarget = val >= 4.0;

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: val,
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: isTouched
                              ? [highlightBarColor, MatchaColors.radiantAmber]
                              : exceedsTarget
                                  ? [
                                      primaryBarColor,
                                      isDark
                                          ? MatchaColors.appleMint
                                          : MatchaColors.matchaPrimary
                                    ]
                                  : [
                                      primaryBarColor.withAlpha(140),
                                      primaryBarColor
                                    ],
                        ),
                        width: isTouched ? 18 : 14,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: chartMaxY,
                          color: isDark
                              ? Colors.white.withAlpha(10)
                              : const Color(0xFFF1F5F9),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Target line note
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    totalHours == 0.0
                        ? 'Daily 4h Goal (0/7 Met)'
                        : 'Daily 4h Goal Met on $daysMetTarget/7 Days',
                    style: AppTypography.lexendText(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                    ),
                  ),
                ],
              ),
              Text(
                totalHours == 0.0
                    ? 'Start sprint to log'
                    : (daysMetTarget >= 4 ? 'Consistent focus' : 'Building velocity'),
                style: AppTypography.lexendText(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: totalHours == 0.0
                      ? textSecondary
                      : MatchaColors.appleMint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
