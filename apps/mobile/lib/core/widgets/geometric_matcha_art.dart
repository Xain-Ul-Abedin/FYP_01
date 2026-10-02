import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Custom-painted abstract geometric semicircle & quadrant composition
/// Inspired by modern Japanese minimalist Matcha design
class GeometricMatchaArt extends StatelessWidget {
  final double size;
  final int variant;

  const GeometricMatchaArt({
    super.key,
    this.size = 220,
    this.variant = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MatchaArtPainter(variant: variant),
      ),
    );
  }
}

class _MatchaArtPainter extends CustomPainter {
  final int variant;

  _MatchaArtPainter({required this.variant});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    if (variant == 0) {
      // Welcome Screen Hero Art: Stack of semicircles & wedges

      // 1. Top dark semicircle with chevron
      final topPaint = Paint()..color = MatchaColors.pillDark;
      final topRect = Rect.fromCircle(center: Offset(center.dx + 10, center.dy - 35), radius: radius * 0.65);
      canvas.drawArc(topRect, math.pi, math.pi, true, topPaint);

      // White chevron inside top semicircle
      final chevronPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      final p1 = Offset(center.dx + 10 - 12, center.dy - 55);
      final p2 = Offset(center.dx + 10, center.dy - 45);
      final p3 = Offset(center.dx + 10 + 12, center.dy - 55);
      canvas.drawLine(p1, p2, chevronPaint);
      canvas.drawLine(p2, p3, chevronPaint);

      // 2. Middle Sage / Lime wedge
      final midPaint = Paint()..color = const Color(0xFF90C25A);
      final midRect = Rect.fromCircle(center: Offset(center.dx - 20, center.dy - 5), radius: radius * 0.7);
      canvas.drawArc(midRect, 0, math.pi * 0.7, true, midPaint);

      // 3. Middle right dark wedge
      final rightDarkPaint = Paint()..color = const Color(0xFF222628);
      final rightRect = Rect.fromCircle(center: Offset(center.dx + 25, center.dy + 15), radius: radius * 0.55);
      canvas.drawArc(rightRect, -math.pi * 0.2, math.pi * 0.6, true, rightDarkPaint);

      // 4. Bottom leaf quadrant with flag/play icon
      final botPaint = Paint()..color = const Color(0xFFB0D868);
      final botRect = Rect.fromCircle(center: Offset(center.dx - 15, center.dy + 35), radius: radius * 0.65);
      canvas.drawArc(botRect, math.pi * 0.6, math.pi * 0.75, true, botPaint);

      // White flag triangle inside bottom leaf
      final flagPaint = Paint()..color = Colors.white;
      final flagPath = Path()
        ..moveTo(center.dx - 18, center.dy + 25)
        ..lineTo(center.dx + 5, center.dy + 35)
        ..lineTo(center.dx - 18, center.dy + 45)
        ..close();
      canvas.drawPath(flagPath, flagPaint);

      // Small floating blue/soft dot
      final dotPaint = Paint()..color = const Color(0xFFBFE0F7);
      canvas.drawCircle(Offset(center.dx - radius * 0.7, center.dy - radius * 0.6), 8, dotPaint);

    } else if (variant == 1) {
      // Slide 1 Art: Daily Habits & Flame Rhythm
      final bgPaint = Paint()..color = MatchaColors.lightCardAccent;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(20, 20, size.width - 40, size.height - 40), const Radius.circular(30)),
        bgPaint,
      );

      final darkCircle = Paint()..color = MatchaColors.pillDark;
      canvas.drawCircle(Offset(center.dx - 25, center.dy - 10), 45, darkCircle);

      final limeCircle = Paint()..color = MatchaColors.matchaLime;
      canvas.drawCircle(Offset(center.dx + 30, center.dy + 20), 35, limeCircle);

      final tickPaint = Paint()
        ..color = MatchaColors.matchaLime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(center.dx - 35, center.dy - 10), Offset(center.dx - 25, center.dy), tickPaint);
      canvas.drawLine(Offset(center.dx - 25, center.dy), Offset(center.dx - 10, center.dy - 20), tickPaint);

    } else if (variant == 2) {
      // Slide 2 Art: Academic Coursework Gantt & Radar
      final bgPaint = Paint()..color = const Color(0xFFD2DEC0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(15, 30, size.width - 30, size.height - 60), const Radius.circular(24)),
        bgPaint,
      );

      final barDark = Paint()..color = MatchaColors.pillDark;
      final barLime = Paint()..color = const Color(0xFF88BD4F);

      // Horizontal Gantt style bars
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(35, 60, 90, 16), const Radius.circular(8)), barLime);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(135, 60, 40, 16), const Radius.circular(8)), barDark);

      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(35, 90, 50, 16), const Radius.circular(8)), barDark);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(95, 90, 80, 16), const Radius.circular(8)), barLime);

      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(35, 120, 110, 16), const Radius.circular(8)), barLime);

    } else {
      // Slide 3 Art: Team Quorum & Sparks Trophy
      final circlePaint = Paint()..color = MatchaColors.pillDark;
      canvas.drawCircle(center, radius * 0.7, circlePaint);

      final starPaint = Paint()..color = MatchaColors.matchaLime;
      final starPath = Path();
      const numPoints = 6;
      for (int i = 0; i < numPoints * 2; i++) {
        final r = i.isEven ? 36.0 : 18.0;
        final angle = i * math.pi / numPoints - math.pi / 2;
        final x = center.dx + r * math.cos(angle);
        final y = center.dy + r * math.sin(angle);
        if (i == 0) {
          starPath.moveTo(x, y);
        } else {
          starPath.lineTo(x, y);
        }
      }
      starPath.close();
      canvas.drawPath(starPath, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
