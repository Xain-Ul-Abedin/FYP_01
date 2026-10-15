import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/student_avatar_config.dart';

/// Renders a thick-outlined, friendly vector character avatar matching
/// the Duolingo / Snapchat / flat-bold illustration reference style.
class StudentAvatarWidget extends StatelessWidget {
  final StudentAvatarConfig config;
  final double size;
  final bool showBorder;
  final bool showBackground;
  final bool showAura;
  final VoidCallback? onTap;

  const StudentAvatarWidget({
    super.key,
    required this.config,
    this.size = 80,
    this.showBorder = true,
    this.showBackground = true,
    this.showAura = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (config.isPfpMode) {
      content = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: showBorder
              ? Border.all(
                  color: const Color(0xFF1B1D1E),
                  width: size > 60 ? 2.5 : 1.5,
                )
              : null,
        ),
        child: ClipOval(
          child: Image.asset(
            config.pfpAssetPath,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildVectorCanvas(),
          ),
        ),
      );
    } else if (config.isCustomPhoto) {
      final file = File(config.customPhotoPath!);
      content = ClipOval(
        child: Container(
          width: size,
          height: size,
          color: const Color(0xFFE8F2D8),
          child: file.existsSync()
              ? Image.file(
                  file,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildVectorCanvas(),
                )
              : Image.asset(
                  config.customPhotoPath!,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildVectorCanvas(),
                ),
        ),
      );
    } else {
      content = _buildVectorCanvas();
    }

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }

  Widget _buildVectorCanvas() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(
                color: const Color(0xFF1B1D1E),
                width: size > 60 ? 3.0 : 2.0,
              )
            : null,
      ),
      child: ClipOval(
        child: CustomPaint(
          size: Size(size, size),
          painter: _VectorCharacterPainter(
            config: config,
            showBackground: showBackground,
          ),
        ),
      ),
    );
  }
}

class _VectorCharacterPainter extends CustomPainter {
  final StudentAvatarConfig config;
  final bool showBackground;

  _VectorCharacterPainter({
    required this.config,
    required this.showBackground,
  });

  Color _hexToColor(String hex, [Color fallback = const Color(0xFF22262E)]) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      } else if (clean.length == 8) {
        return Color(int.parse(clean, radix: 16));
      }
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  Color _getSkinColor(String id) {
    switch (id) {
      case 'skin_fair':
        return const Color(0xFFFFD5B2);
      case 'skin_warm':
        return const Color(0xFFF9B886);
      case 'skin_tan':
        return const Color(0xFFE59E6D);
      case 'skin_espresso':
        return const Color(0xFFA86438);
      case 'skin_dark':
        return const Color(0xFF7A4222);
      default:
        return const Color(0xFFF9B886);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100.0;
    final strokeW = 3.2 * s;
    final strokePaint = Paint()
      ..color = const Color(0xFF1B1D1E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final skinColor = _getSkinColor(config.skinToneId);
    final hairColor = _hexToColor(config.hairColorHex);
    final bgColor = _hexToColor(config.bgCanvasColorHex, const Color(0xFFA7E26B));

    // 1. Background
    if (showBackground) {
      final bgPaint = Paint()..color = bgColor;
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);
    }

    // 2. Back Hair (For long female hairstyles that drape behind shoulders)
    _drawBackHair(canvas, s, hairColor, strokePaint);

    // 3. Torso & Outfits
    _drawOutfit(canvas, s, strokePaint);

    // 4. Neck
    _drawNeck(canvas, s, skinColor, strokePaint);

    // 5. Ears
    _drawEars(canvas, s, skinColor, strokePaint);

    // 6. Face Head Base
    _drawHead(canvas, s, skinColor, strokePaint);

    // 7. Cheeks (Signature Rosy Coral Blushes)
    _drawCheeks(canvas, s);

    // 8. Eyes & Eyebrows
    _drawEyesAndBrows(canvas, s, strokePaint);

    // 9. Nose & Mouth
    _drawMouth(canvas, s, strokePaint);

    // 10. Facial Hair (Male Only)
    if (config.gender == 'male' && config.facialHairId != 'none') {
      _drawFacialHair(canvas, s, hairColor, strokePaint);
    }

    // 11. Front Hair & Shine Highlight
    _drawFrontHair(canvas, s, hairColor, strokePaint);

    // 12. Eyewear / Glasses
    if (config.glassesId != 'none') {
      _drawGlasses(canvas, s, strokePaint);
    }
  }

  void _drawBackHair(Canvas canvas, double s, Color hairColor, Paint strokePaint) {
    final hairFill = Paint()..color = hairColor;

    if (config.hairStyleId == 'female_long_wave' ||
        config.hairStyleId == 'female_long_locks') {
      final path = Path();
      // Left cascading wave
      path.moveTo(30 * s, 35 * s);
      path.cubicTo(10 * s, 45 * s, 8 * s, 75 * s, 12 * s, 88 * s);
      path.cubicTo(20 * s, 88 * s, 26 * s, 75 * s, 32 * s, 68 * s);

      // Right cascading wave
      path.moveTo(70 * s, 35 * s);
      path.cubicTo(90 * s, 45 * s, 92 * s, 75 * s, 88 * s, 88 * s);
      path.cubicTo(80 * s, 88 * s, 74 * s, 75 * s, 68 * s, 68 * s);

      canvas.drawPath(path, hairFill);
      canvas.drawPath(path, strokePaint);
    } else if (config.hairStyleId == 'female_shoulder_flip') {
      final path = Path();
      path.moveTo(25 * s, 40 * s);
      path.cubicTo(10 * s, 60 * s, 10 * s, 80 * s, 18 * s, 84 * s);
      path.cubicTo(25 * s, 78 * s, 28 * s, 65 * s, 32 * s, 60 * s);

      path.moveTo(75 * s, 40 * s);
      path.cubicTo(90 * s, 60 * s, 90 * s, 80 * s, 82 * s, 84 * s);
      path.cubicTo(75 * s, 78 * s, 72 * s, 65 * s, 68 * s, 60 * s);

      canvas.drawPath(path, hairFill);
      canvas.drawPath(path, strokePaint);
    }
  }

  void _drawNeck(Canvas canvas, double s, Color skinColor, Paint strokePaint) {
    final neckFill = Paint()..color = skinColor;
    final neckRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(42 * s, 56 * s, 16 * s, 22 * s),
      Radius.circular(4 * s),
    );
    canvas.drawRRect(neckRect, neckFill);

    // Left and Right neck outline
    canvas.drawLine(Offset(42 * s, 58 * s), Offset(42 * s, 76 * s), strokePaint);
    canvas.drawLine(Offset(58 * s, 58 * s), Offset(58 * s, 76 * s), strokePaint);
  }

  void _drawOutfit(Canvas canvas, double s, Paint strokePaint) {
    final bodyPath = Path();
    bodyPath.moveTo(10 * s, 100 * s);
    bodyPath.lineTo(24 * s, 74 * s);
    bodyPath.quadraticBezierTo(50 * s, 72 * s, 76 * s, 74 * s);
    bodyPath.lineTo(90 * s, 100 * s);
    bodyPath.close();

    Color outfitColor;
    switch (config.outfitId) {
      case 'outfit_crew_orange':
        outfitColor = const Color(0xFFFF5722);
        break;
      case 'outfit_polo_cyan':
        outfitColor = const Color(0xFF29B6F6);
        break;
      case 'outfit_scoop_yellow':
        outfitColor = const Color(0xFFFFB300);
        break;
      case 'outfit_hoodie_purple':
        outfitColor = const Color(0xFF8E24AA);
        break;
      case 'outfit_graphic_white':
        outfitColor = Colors.white;
        break;
      case 'outfit_crew_lime':
        outfitColor = const Color(0xFF9CCC65);
        break;
      case 'outfit_striped_green':
        outfitColor = const Color(0xFF2E7D32);
        break;
      case 'outfit_striped_jersey':
        outfitColor = const Color(0xFFE91E63);
        break;
      case 'outfit_polka_turquoise':
        outfitColor = const Color(0xFF26A69A);
        break;
      case 'outfit_varsity_matcha':
      default:
        outfitColor = const Color(0xFF8EB665);
        break;
    }

    final outfitFill = Paint()..color = outfitColor;
    canvas.drawPath(bodyPath, outfitFill);

    // Patterns / Details
    if (config.outfitId == 'outfit_striped_jersey') {
      final whiteStripe = Paint()..color = Colors.white;
      canvas.drawRect(Rect.fromLTWH(34 * s, 74 * s, 8 * s, 26 * s), whiteStripe);
      canvas.drawRect(Rect.fromLTWH(58 * s, 74 * s, 8 * s, 26 * s), whiteStripe);
    } else if (config.outfitId == 'outfit_graphic_white') {
      final emblem = Paint()..color = const Color(0xFFE53935);
      canvas.drawCircle(Offset(50 * s, 88 * s), 6 * s, emblem);
    } else if (config.outfitId == 'outfit_polka_turquoise') {
      final dot = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(32 * s, 82 * s), 2.5 * s, dot);
      canvas.drawCircle(Offset(48 * s, 86 * s), 2.5 * s, dot);
      canvas.drawCircle(Offset(68 * s, 82 * s), 2.5 * s, dot);
      canvas.drawCircle(Offset(40 * s, 95 * s), 2.5 * s, dot);
      canvas.drawCircle(Offset(60 * s, 95 * s), 2.5 * s, dot);
    } else if (config.outfitId == 'outfit_hoodie_purple') {
      canvas.drawLine(Offset(50 * s, 74 * s), Offset(50 * s, 100 * s), strokePaint);
    }

    // Collar / Neckline
    if (config.outfitId == 'outfit_polo_cyan' || config.outfitId == 'outfit_striped_green') {
      final collarPath = Path();
      collarPath.moveTo(42 * s, 74 * s);
      collarPath.lineTo(48 * s, 83 * s);
      collarPath.lineTo(50 * s, 78 * s);
      collarPath.lineTo(52 * s, 83 * s);
      collarPath.lineTo(58 * s, 74 * s);
      canvas.drawPath(collarPath, strokePaint);
    } else {
      final rimPath = Path();
      rimPath.moveTo(40 * s, 74 * s);
      rimPath.quadraticBezierTo(50 * s, 84 * s, 60 * s, 74 * s);
      canvas.drawPath(rimPath, strokePaint);
    }

    // Outer Body Stroke
    canvas.drawPath(bodyPath, strokePaint);
  }

  void _drawEars(Canvas canvas, double s, Color skinColor, Paint strokePaint) {
    final earFill = Paint()..color = skinColor;
    // Left ear
    canvas.drawCircle(Offset(25 * s, 46 * s), 6.5 * s, earFill);
    canvas.drawCircle(Offset(25 * s, 46 * s), 6.5 * s, strokePaint);
    // Right ear
    canvas.drawCircle(Offset(75 * s, 46 * s), 6.5 * s, earFill);
    canvas.drawCircle(Offset(75 * s, 46 * s), 6.5 * s, strokePaint);
  }

  void _drawHead(Canvas canvas, double s, Color skinColor, Paint strokePaint) {
    final headFill = Paint()..color = skinColor;
    final headRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(26 * s, 22 * s, 48 * s, 46 * s),
      Radius.circular(24 * s),
    );
    canvas.drawRRect(headRect, headFill);
    canvas.drawRRect(headRect, strokePaint);
  }

  void _drawCheeks(Canvas canvas, double s) {
    final cheekPaint = Paint()..color = const Color(0xFFFF5B37);
    // Left rosy blush
    canvas.drawOval(
      Rect.fromCenter(center: Offset(35 * s, 50 * s), width: 8.5 * s, height: 7.0 * s),
      cheekPaint,
    );
    // Right rosy blush
    canvas.drawOval(
      Rect.fromCenter(center: Offset(65 * s, 50 * s), width: 8.5 * s, height: 7.0 * s),
      cheekPaint,
    );
  }

  void _drawEyesAndBrows(Canvas canvas, double s, Paint strokePaint) {
    final eyePaint = Paint()..color = const Color(0xFF1B1D1E);

    if (config.eyesId == 'eyes_happy_curves') {
      final p1 = Path()
        ..moveTo(40 * s, 45 * s)
        ..quadraticBezierTo(43 * s, 40 * s, 46 * s, 45 * s);
      final p2 = Path()
        ..moveTo(54 * s, 45 * s)
        ..quadraticBezierTo(57 * s, 40 * s, 60 * s, 45 * s);
      canvas.drawPath(p1, strokePaint);
      canvas.drawPath(p2, strokePaint);
    } else if (config.eyesId == 'eyes_wink') {
      // Left eye normal capsule
      final leftEye = RRect.fromRectAndRadius(
        Rect.fromLTWH(41 * s, 40 * s, 4.2 * s, 9.0 * s),
        Radius.circular(3 * s),
      );
      canvas.drawRRect(leftEye, eyePaint);
      // Right eye wink
      final wink = Path()
        ..moveTo(54 * s, 45 * s)
        ..quadraticBezierTo(57 * s, 40 * s, 60 * s, 45 * s);
      canvas.drawPath(wink, strokePaint);
    } else {
      // Signature vertical capsule pill eyes
      final leftEye = RRect.fromRectAndRadius(
        Rect.fromLTWH(41 * s, 40 * s, 4.2 * s, 9.2 * s),
        Radius.circular(3 * s),
      );
      final rightEye = RRect.fromRectAndRadius(
        Rect.fromLTWH(55 * s, 40 * s, 4.2 * s, 9.2 * s),
        Radius.circular(3 * s),
      );
      canvas.drawRRect(leftEye, eyePaint);
      canvas.drawRRect(rightEye, eyePaint);
    }

    // Eyebrows
    final browPaint = Paint()
      ..color = const Color(0xFF1B1D1E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = config.eyebrowsId == 'brows_thick_bold' ? 3.6 * s : 2.2 * s
      ..strokeCap = StrokeCap.round;

    if (config.eyebrowsId == 'brows_arched') {
      canvas.drawLine(Offset(39 * s, 36 * s), Offset(46 * s, 34 * s), browPaint);
      canvas.drawLine(Offset(54 * s, 34 * s), Offset(61 * s, 36 * s), browPaint);
    } else {
      canvas.drawLine(Offset(39 * s, 36 * s), Offset(46 * s, 36 * s), browPaint);
      canvas.drawLine(Offset(54 * s, 36 * s), Offset(61 * s, 36 * s), browPaint);
    }
  }

  void _drawMouth(Canvas canvas, double s, Paint strokePaint) {
    if (config.mouthId == 'mouth_open_grin') {
      final mouthPath = Path();
      mouthPath.moveTo(45 * s, 54 * s);
      mouthPath.quadraticBezierTo(50 * s, 60 * s, 55 * s, 54 * s);
      mouthPath.close();
      canvas.drawPath(mouthPath, Paint()..color = const Color(0xFF1B1D1E));
    } else if (config.mouthId == 'mouth_neutral_line') {
      canvas.drawLine(Offset(46 * s, 56 * s), Offset(54 * s, 56 * s), strokePaint);
    } else {
      // Friendly small smile
      final mouthPath = Path();
      mouthPath.moveTo(46 * s, 54 * s);
      mouthPath.quadraticBezierTo(50 * s, 58 * s, 54 * s, 54 * s);
      canvas.drawPath(mouthPath, strokePaint);
    }
  }

  void _drawFacialHair(Canvas canvas, double s, Color hairColor, Paint strokePaint) {
    final hairFill = Paint()..color = hairColor;

    if (config.facialHairId == 'classic_mustache') {
      final mustache = Path();
      mustache.moveTo(42 * s, 52 * s);
      mustache.quadraticBezierTo(50 * s, 50 * s, 58 * s, 52 * s);
      mustache.quadraticBezierTo(50 * s, 55 * s, 42 * s, 52 * s);
      canvas.drawPath(mustache, hairFill);
      canvas.drawPath(mustache, strokePaint);
    } else if (config.facialHairId == 'goatee') {
      final goatee = Path();
      goatee.moveTo(47 * s, 60 * s);
      goatee.quadraticBezierTo(50 * s, 64 * s, 53 * s, 60 * s);
      canvas.drawPath(goatee, hairFill);
      canvas.drawPath(goatee, strokePaint);
    } else if (config.facialHairId == 'short_beard') {
      final beard = Path();
      beard.moveTo(32 * s, 54 * s);
      beard.quadraticBezierTo(50 * s, 69 * s, 68 * s, 54 * s);
      beard.quadraticBezierTo(50 * s, 63 * s, 32 * s, 54 * s);
      canvas.drawPath(beard, hairFill);
      canvas.drawPath(beard, strokePaint);
    }
  }

  void _drawFrontHair(Canvas canvas, double s, Color hairColor, Paint strokePaint) {
    final hairFill = Paint()..color = hairColor;
    final shinePaint = Paint()..color = Colors.white;

    if (config.hairStyleId == 'male_bald') {
      // Glossy shine reflection on bald scalp
      final shine = Path();
      shine.moveTo(34 * s, 26 * s);
      shine.quadraticBezierTo(42 * s, 23 * s, 50 * s, 26 * s);
      shine.quadraticBezierTo(42 * s, 28 * s, 34 * s, 26 * s);
      canvas.drawPath(shine, shinePaint);
      return;
    }

    final hairPath = Path();

    if (config.hairStyleId == 'male_slick_flick') {
      hairPath.moveTo(25 * s, 36 * s);
      hairPath.cubicTo(20 * s, 15 * s, 48 * s, 10 * s, 68 * s, 15 * s);
      hairPath.lineTo(76 * s, 18 * s); // Flick
      hairPath.quadraticBezierTo(70 * s, 26 * s, 75 * s, 36 * s);
      hairPath.quadraticBezierTo(60 * s, 30 * s, 50 * s, 32 * s);
      hairPath.quadraticBezierTo(38 * s, 30 * s, 25 * s, 36 * s);
    } else if (config.hairStyleId == 'male_side_part') {
      hairPath.moveTo(24 * s, 38 * s);
      hairPath.cubicTo(22 * s, 16 * s, 55 * s, 14 * s, 76 * s, 26 * s);
      hairPath.lineTo(76 * s, 38 * s);
      hairPath.quadraticBezierTo(62 * s, 30 * s, 48 * s, 32 * s);
      hairPath.quadraticBezierTo(34 * s, 32 * s, 24 * s, 38 * s);
    } else if (config.hairStyleId == 'male_afro_curly' || config.hairStyleId == 'female_curly_afro') {
      // Bubbly broccoli/afro clusters
      hairPath.moveTo(22 * s, 40 * s);
      hairPath.cubicTo(16 * s, 24 * s, 30 * s, 12 * s, 44 * s, 14 * s);
      hairPath.cubicTo(52 * s, 8 * s, 68 * s, 10 * s, 76 * s, 22 * s);
      hairPath.cubicTo(84 * s, 28 * s, 82 * s, 42 * s, 76 * s, 42 * s);
      hairPath.quadraticBezierTo(62 * s, 30 * s, 50 * s, 32 * s);
      hairPath.quadraticBezierTo(36 * s, 30 * s, 22 * s, 40 * s);
    } else if (config.hairStyleId == 'female_long_wave' || config.hairStyleId == 'female_long_locks') {
      hairPath.moveTo(25 * s, 36 * s);
      hairPath.cubicTo(20 * s, 14 * s, 80 * s, 14 * s, 75 * s, 36 * s);
      hairPath.quadraticBezierTo(62 * s, 28 * s, 50 * s, 34 * s);
      hairPath.quadraticBezierTo(38 * s, 28 * s, 25 * s, 36 * s);
    } else if (config.hairStyleId == 'female_shoulder_flip' || config.hairStyleId == 'female_bob_bangs') {
      hairPath.moveTo(25 * s, 38 * s);
      hairPath.cubicTo(22 * s, 15 * s, 78 * s, 15 * s, 75 * s, 38 * s);
      hairPath.quadraticBezierTo(60 * s, 28 * s, 50 * s, 30 * s);
      hairPath.quadraticBezierTo(40 * s, 28 * s, 25 * s, 38 * s);
    } else {
      // Default buzz / crop
      hairPath.moveTo(25 * s, 36 * s);
      hairPath.cubicTo(24 * s, 18 * s, 76 * s, 18 * s, 75 * s, 36 * s);
      hairPath.quadraticBezierTo(50 * s, 28 * s, 25 * s, 36 * s);
    }

    canvas.drawPath(hairPath, hairFill);
    canvas.drawPath(hairPath, strokePaint);

    // Signature Glossy White Shine Capsule Highlight (top right/left of hair)
    final shinePath = Path();
    shinePath.moveTo(52 * s, 17 * s);
    shinePath.quadraticBezierTo(62 * s, 19 * s, 68 * s, 24 * s);
    shinePath.quadraticBezierTo(60 * s, 26 * s, 52 * s, 20 * s);
    shinePath.close();
    canvas.drawPath(shinePath, shinePaint);
  }

  void _drawGlasses(Canvas canvas, double s, Paint strokePaint) {
    final glassesStroke = Paint()
      ..color = const Color(0xFF1B1D1E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2 * s;

    if (config.glassesId == 'glasses_thick_square') {
      final leftRRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(42 * s, 44 * s), width: 14 * s, height: 12 * s),
        Radius.circular(3 * s),
      );
      final rightRRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(58 * s, 44 * s), width: 14 * s, height: 12 * s),
        Radius.circular(3 * s),
      );
      canvas.drawRRect(leftRRect, glassesStroke);
      canvas.drawRRect(rightRRect, glassesStroke);
      canvas.drawLine(Offset(49 * s, 44 * s), Offset(51 * s, 44 * s), glassesStroke);
      // Arms to ears
      canvas.drawLine(Offset(35 * s, 44 * s), Offset(25 * s, 46 * s), glassesStroke);
      canvas.drawLine(Offset(65 * s, 44 * s), Offset(75 * s, 46 * s), glassesStroke);
    } else {
      // Retro round glasses (matching reference image center-left & bottom-middle)
      canvas.drawCircle(Offset(42 * s, 44 * s), 7.2 * s, glassesStroke);
      canvas.drawCircle(Offset(58 * s, 44 * s), 7.2 * s, glassesStroke);
      canvas.drawLine(Offset(49 * s, 44 * s), Offset(51 * s, 44 * s), glassesStroke);
      // Arms to ears
      canvas.drawLine(Offset(35 * s, 44 * s), Offset(25 * s, 46 * s), glassesStroke);
      canvas.drawLine(Offset(65 * s, 44 * s), Offset(75 * s, 46 * s), glassesStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _VectorCharacterPainter oldDelegate) {
    return oldDelegate.config != config || oldDelegate.showBackground != showBackground;
  }
}
