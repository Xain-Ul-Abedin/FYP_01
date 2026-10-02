import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/info_tooltip_button.dart';

class SubjectItem {
  final String name;
  final double percentage;
  final double hours;
  final Color color;

  const SubjectItem({
    required this.name,
    required this.percentage,
    required this.hours,
    required this.color,
  });
}

class SubjectDistributionPieChartCard extends StatefulWidget {
  final bool isDark;

  const SubjectDistributionPieChartCard({
    super.key,
    this.isDark = false,
  });

  @override
  State<SubjectDistributionPieChartCard> createState() =>
      _SubjectDistributionPieChartCardState();
}

class _SubjectDistributionPieChartCardState
    extends State<SubjectDistributionPieChartCard> {
  int _touchedIndex = -1;

  final List<SubjectItem> _subjects = const [
    SubjectItem(
      name: 'Computer Systems',
      percentage: 35,
      hours: 10.4,
      color: Color(0xFF5B8A3C),
    ),
    SubjectItem(
      name: 'Data Structures',
      percentage: 25,
      hours: 7.4,
      color: Color(0xFF6366F1),
    ),
    SubjectItem(
      name: 'Linear Algebra',
      percentage: 20,
      hours: 5.9,
      color: Color(0xFFF59E0B),
    ),
    SubjectItem(
      name: 'Mobile Engineering',
      percentage: 15,
      hours: 4.5,
      color: Color(0xFF10B981),
    ),
    SubjectItem(
      name: 'Research & Ethics',
      percentage: 5,
      hours: 1.5,
      color: Color(0xFFEC4899),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    final activeSubject = _touchedIndex >= 0 && _touchedIndex < _subjects.length
        ? _subjects[_touchedIndex]
        : null;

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
                      Icons.pie_chart_rounded,
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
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
                            'Coursework Split',
                            style: AppTypography.bubbleHeading(
                              fontSize: 16,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const InfoTooltipButton(
                            title: 'Subject Time Distribution',
                            description:
                                'Visual breakdown of study and sprint time distributed across your active university courses.',
                            bulletPoints: [
                              'Interactive donut chart: Tap any segment to isolate metrics',
                              'Helps maintain balanced syllabus velocity',
                              'Synced automatically with course task labels',
                            ],
                            size: 15,
                          ),
                        ],
                      ),
                      Text(
                        'Course Study Allocation',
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
                child: Text(
                  '${_subjects.length} Courses',
                  style: AppTypography.bubbleHeading(
                    fontSize: 12,
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Donut Pie Chart with Interactive Center Ring
          Row(
            children: [
              SizedBox(
                width: 130,
                height: 130,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                _touchedIndex = -1;
                                return;
                              }
                              _touchedIndex = pieTouchResponse
                                  .touchedSection!.touchedSectionIndex;
                              HapticFeedback.selectionClick();
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 3,
                        centerSpaceRadius: 36,
                        sections: List.generate(_subjects.length, (i) {
                          final isTouched = i == _touchedIndex;
                          final radius = isTouched ? 28.0 : 22.0;
                          final item = _subjects[i];

                          return PieChartSectionData(
                            color: item.color,
                            value: item.percentage,
                            title: '${item.percentage.toInt()}%',
                            radius: radius,
                            showTitle: false,
                          );
                        }),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          activeSubject != null
                              ? '${activeSubject.percentage.toInt()}%'
                              : '29.7h',
                          style: AppTypography.bubbleHeading(
                            fontSize: 14,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          activeSubject != null ? 'share' : 'total',
                          style: AppTypography.lexendText(
                            fontSize: 9.5,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              // Subject Legend List
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(_subjects.length, (index) {
                    final item = _subjects[index];
                    final isTouched = index == _touchedIndex;

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _touchedIndex = _touchedIndex == index ? -1 : index;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 5),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: isTouched
                              ? item.color.withAlpha(isDark ? 50 : 30)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.lexendText(
                                  fontSize: 11,
                                  fontWeight: isTouched
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isTouched ? textPrimary : textSecondary,
                                ),
                              ),
                            ),
                            Text(
                              '${item.hours}h',
                              style: AppTypography.lexendText(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isTouched
                                    ? item.color
                                    : textSecondary.withAlpha(180),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
