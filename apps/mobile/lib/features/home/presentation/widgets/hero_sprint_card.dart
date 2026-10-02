import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../domain/entities/home_summary.dart';

class HeroSprintCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onStartSprint;
  final bool isDark;

  const HeroSprintCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.onStartSprint,
    this.isDark = false,
  });

  factory HeroSprintCard.fromSummary({
    Key? key,
    required HomeSummary summary,
    VoidCallback? onStartSprint,
    bool isDark = false,
  }) {
    return HeroSprintCard(
      key: key,
      title: summary.heroSprintTitle,
      subtitle: summary.heroSprintSubtitle,
      onStartSprint: onStartSprint,
      isDark: isDark,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF8EB665), const Color(0xFF5B8A3C)]
              : [const Color(0xFFD6EAA8), const Color(0xFFA8CF80)],
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? const Color(0xFF8EB665) : const Color(0xFFA8CF80)).withAlpha(40),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Concentric Curved Aesthetic Bands (matching reference image)
          Positioned(
            right: -20,
            top: -20,
            bottom: -20,
            child: CustomPaint(
              size: const Size(180, 160),
              painter: _CurvedLinesPainter(isDark: isDark),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Tag & Info Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(isDark ? 50 : 180),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 14,
                            color: isDark ? Colors.white : MatchaColors.pillDark,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'FOCUS SPRINT',
                            style: AppTypography.lexendText(
                              color: isDark ? Colors.white : MatchaColors.pillDark,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const InfoTooltipButton(
                      title: 'Focus Sprint Mode',
                      description:
                          'Focus Sprints group your active coursework tasks into uninterrupted study blocks with ambient soundscapes.',
                      bulletPoints: [
                        'Start Sprint initiates a 25-minute Pomodoro timer',
                        'Completing the sprint awards Sparks and updates your daily velocity index',
                      ],
                      size: 18,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Main Title
                Text(
                  title,
                  style: AppTypography.bubbleHeading(
                    color: isDark ? Colors.white : MatchaColors.pillDark,
                    fontSize: 21,
                  ),
                ),

                const SizedBox(height: 4),

                // Subtitle
                Text(
                  subtitle,
                  style: AppTypography.lexendText(
                    color: (isDark ? Colors.white : MatchaColors.pillDark).withAlpha(180),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 18),

                // "Start Sprint" Action Button
                GestureDetector(
                  onTap: onStartSprint,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? MatchaColors.obsidian : MatchaColors.pillDark,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(30),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Start Sprint',
                          style: AppTypography.lexendText(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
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

class _CurvedLinesPainter extends CustomPainter {
  final bool isDark;

  _CurvedLinesPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(isDark ? 30 : 60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0;

    final path1 = Path();
    path1.moveTo(size.width * 0.8, 0);
    path1.quadraticBezierTo(size.width * 0.2, size.height * 0.5, size.width, size.height);
    canvas.drawPath(path1, paint);

    final paint2 = Paint()
      ..color = Colors.white.withAlpha(isDark ? 20 : 40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22.0;

    final path2 = Path();
    path2.moveTo(size.width, 0);
    path2.quadraticBezierTo(size.width * 0.4, size.height * 0.4, size.width * 0.6, size.height);
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
