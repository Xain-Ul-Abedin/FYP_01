import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/student_avatar_config.dart';

/// Modular Canvas-Based Vector Avatar Widget
class StudentAvatarWidget extends StatelessWidget {
  final StudentAvatarConfig config;
  final double size;
  final bool showAura;
  final bool isInteractive;
  final VoidCallback? onTap;

  const StudentAvatarWidget({
    super.key,
    required this.config,
    this.size = 80,
    this.showAura = true,
    this.isInteractive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatarContent = CustomPaint(
      size: Size(size, size),
      painter: _AvatarCustomPainter(config: config, showAura: showAura),
    );

    if (onTap != null || isInteractive) {
      return GestureDetector(
        onTap: onTap,
        child: avatarContent,
      );
    }

    return avatarContent;
  }
}

class _AvatarCustomPainter extends CustomPainter {
  final StudentAvatarConfig config;
  final bool showAura;

  _AvatarCustomPainter({
    required this.config,
    required this.showAura,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Layer 1: Aura / Background Ring
    _drawAura(canvas, center, radius);

    // Clip to circular avatar canvas
    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius - 2));
    canvas.save();
    canvas.clipPath(clipPath);

    // Background Canvas Fill
    final bgPaint = Paint()..color = _getAuraBgColor();
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Layer 2: Torso & Outfit Base
    _drawOutfit(canvas, center, size);

    // 3. Layer 3: Neck & Face Skin Tone
    _drawHeadAndNeck(canvas, center, size);

    // 4. Layer 4: Facial Features (Eyes, Smile, Expression)
    _drawFaceDetails(canvas, center, size);

    // 5. Layer 5: Hair Style & Dye Tint
    _drawHair(canvas, center, size);

    // 6. Layer 6: Headwear (Crown, Beanie, Graduation Cap)
    _drawHeadwear(canvas, center, size);

    // 7. Layer 7: Eyewear (Glasses, Visor)
    _drawEyewear(canvas, center, size);

    canvas.restore();

    // Outermost Border Ring
    final borderPaint = Paint()
      ..color = _getAuraAccentColor()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width > 60 ? 2.5 : 1.5;
    canvas.drawCircle(center, radius - (size.width > 60 ? 1.5 : 1.0), borderPaint);
  }

  void _drawAura(Canvas canvas, Offset center, double radius) {
    if (!showAura || config.auraId == null || config.auraId == 'none') return;

    final auraPaint = Paint()
      ..color = _getAuraAccentColor().withAlpha(40)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius, auraPaint);
  }

  void _drawOutfit(Canvas canvas, Offset center, Size size) {
    final outfitPaint = Paint()..color = _getOutfitPrimaryColor();
    final accentPaint = Paint()..color = _getOutfitSecondaryColor();

    final width = size.width;
    final height = size.height;

    // Shoulders path
    final shoulderPath = Path()
      ..moveTo(width * 0.12, height * 1.0)
      ..quadraticBezierTo(width * 0.20, height * 0.72, width * 0.35, height * 0.70)
      ..lineTo(width * 0.65, height * 0.70)
      ..quadraticBezierTo(width * 0.80, height * 0.72, width * 0.88, height * 1.0)
      ..close();
    canvas.drawPath(shoulderPath, outfitPaint);

    // Collar / Zipper detail
    final collarPath = Path()
      ..moveTo(width * 0.38, height * 0.70)
      ..lineTo(width * 0.50, height * 0.82)
      ..lineTo(width * 0.62, height * 0.70)
      ..close();
    canvas.drawPath(collarPath, accentPaint);
  }

  void _drawHeadAndNeck(Canvas canvas, Offset center, Size size) {
    final skinColor = _getSkinToneColor();
    final skinPaint = Paint()..color = skinColor;
    final shadowPaint = Paint()..color = skinColor.withAlpha(200);

    final width = size.width;
    final height = size.height;

    // Neck
    final neckRect = Rect.fromLTWH(width * 0.43, height * 0.58, width * 0.14, height * 0.16);
    canvas.drawRRect(RRect.fromRectAndRadius(neckRect, const Radius.circular(4)), shadowPaint);

    // Head Base (Oval)
    final headRect = Rect.fromCenter(
      center: Offset(width * 0.50, height * 0.44),
      width: width * 0.46,
      height: height * 0.50,
    );
    canvas.drawOval(headRect, skinPaint);

    // Ears
    canvas.drawCircle(Offset(width * 0.26, height * 0.45), width * 0.06, skinPaint);
    canvas.drawCircle(Offset(width * 0.74, height * 0.45), width * 0.06, skinPaint);
  }

  void _drawFaceDetails(Canvas canvas, Offset center, Size size) {
    final width = size.width;
    final height = size.height;
    final eyePaint = Paint()..color = const Color(0xFF1B1D24);
    final smilePaint = Paint()
      ..color = const Color(0xFF1B1D24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 0.025
      ..strokeCap = StrokeCap.round;

    final blushPaint = Paint()..color = const Color(0xFFFF85A1).withAlpha(80);

    // Eyes
    if (config.eyesId == 'eyes_focus') {
      // Focused slit eyes
      canvas.drawLine(Offset(width * 0.39, height * 0.42), Offset(width * 0.45, height * 0.42), eyePaint..strokeWidth = width * 0.03..strokeCap = StrokeCap.round);
      canvas.drawLine(Offset(width * 0.55, height * 0.42), Offset(width * 0.61, height * 0.42), eyePaint);
    } else if (config.eyesId == 'eyes_smart') {
      // Smart oval pupils
      canvas.drawOval(Rect.fromLTWH(width * 0.39, height * 0.39, width * 0.06, width * 0.08), eyePaint);
      canvas.drawOval(Rect.fromLTWH(width * 0.55, height * 0.39, width * 0.06, width * 0.08), eyePaint);
    } else {
      // Cheerful dot eyes + sparkles
      canvas.drawCircle(Offset(width * 0.41, height * 0.42), width * 0.035, eyePaint);
      canvas.drawCircle(Offset(width * 0.59, height * 0.42), width * 0.035, eyePaint);
    }

    // Blush cheeks
    canvas.drawCircle(Offset(width * 0.36, height * 0.47), width * 0.045, blushPaint);
    canvas.drawCircle(Offset(width * 0.64, height * 0.47), width * 0.045, blushPaint);

    // Smile
    final smilePath = Path()
      ..moveTo(width * 0.44, height * 0.50)
      ..quadraticBezierTo(width * 0.50, height * 0.56, width * 0.56, height * 0.50);
    canvas.drawPath(smilePath, smilePaint);
  }

  void _drawHair(Canvas canvas, Offset center, Size size) {
    final hairColor = _getHairColor();
    final hairPaint = Paint()..color = hairColor;
    final width = size.width;
    final height = size.height;

    switch (config.hairStyleId) {
      case 'hair_taper':
        final path = Path()
          ..moveTo(width * 0.25, height * 0.38)
          ..quadraticBezierTo(width * 0.28, height * 0.18, width * 0.50, height * 0.16)
          ..quadraticBezierTo(width * 0.72, height * 0.18, width * 0.75, height * 0.38)
          ..quadraticBezierTo(width * 0.65, height * 0.28, width * 0.50, height * 0.29)
          ..quadraticBezierTo(width * 0.35, height * 0.28, width * 0.25, height * 0.38)
          ..close();
        canvas.drawPath(path, hairPaint);
        break;

      case 'hair_topknot':
        final path = Path()
          ..moveTo(width * 0.25, height * 0.36)
          ..quadraticBezierTo(width * 0.30, height * 0.18, width * 0.50, height * 0.18)
          ..quadraticBezierTo(width * 0.70, height * 0.18, width * 0.75, height * 0.36)
          ..close();
        canvas.drawPath(path, hairPaint);
        // Bun
        canvas.drawCircle(Offset(width * 0.50, height * 0.12), width * 0.11, hairPaint);
        break;

      case 'hair_afro':
        canvas.drawCircle(Offset(width * 0.50, height * 0.30), width * 0.28, hairPaint);
        break;

      case 'hair_curly':
      default:
        // Playful curly clusters
        canvas.drawCircle(Offset(width * 0.34, height * 0.23), width * 0.14, hairPaint);
        canvas.drawCircle(Offset(width * 0.50, height * 0.18), width * 0.15, hairPaint);
        canvas.drawCircle(Offset(width * 0.66, height * 0.23), width * 0.14, hairPaint);
        canvas.drawCircle(Offset(width * 0.26, height * 0.32), width * 0.10, hairPaint);
        canvas.drawCircle(Offset(width * 0.74, height * 0.32), width * 0.10, hairPaint);
        break;
    }
  }

  void _drawHeadwear(Canvas canvas, Offset center, Size size) {
    if (config.headwearId == null || config.headwearId == 'none') return;
    final width = size.width;
    final height = size.height;

    if (config.headwearId == 'headwear_crown_gold') {
      final crownPaint = Paint()..color = const Color(0xFFFFB800);
      final jewelPaint = Paint()..color = const Color(0xFF5856D6);

      final crownPath = Path()
        ..moveTo(width * 0.30, height * 0.24)
        ..lineTo(width * 0.30, height * 0.12)
        ..lineTo(width * 0.40, height * 0.18)
        ..lineTo(width * 0.50, height * 0.08)
        ..lineTo(width * 0.60, height * 0.18)
        ..lineTo(width * 0.70, height * 0.12)
        ..lineTo(width * 0.70, height * 0.24)
        ..close();
      canvas.drawPath(crownPath, crownPaint);
      canvas.drawCircle(Offset(width * 0.50, height * 0.14), width * 0.025, jewelPaint);
    } else if (config.headwearId == 'headwear_beanie') {
      final beaniePaint = Paint()..color = MatchaColors.energeticCoral;
      final beaniePath = Path()
        ..moveTo(width * 0.23, height * 0.30)
        ..quadraticBezierTo(width * 0.26, height * 0.10, width * 0.50, height * 0.08)
        ..quadraticBezierTo(width * 0.74, height * 0.10, width * 0.77, height * 0.30)
        ..close();
      canvas.drawPath(beaniePath, beaniePaint);
      canvas.drawCircle(Offset(width * 0.50, height * 0.07), width * 0.05, Paint()..color = Colors.white);
    }
  }

  void _drawEyewear(Canvas canvas, Offset center, Size size) {
    if (config.eyewearId == null || config.eyewearId == 'none') return;
    final width = size.width;
    final height = size.height;

    if (config.eyewearId == 'eyewear_retro_glasses') {
      final glassesPaint = Paint()
        ..color = const Color(0xFF1B1D24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.025;

      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(width * 0.33, height * 0.36, width * 0.14, height * 0.12), const Radius.circular(6)),
        glassesPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(width * 0.53, height * 0.36, width * 0.14, height * 0.12), const Radius.circular(6)),
        glassesPaint,
      );
      canvas.drawLine(Offset(width * 0.47, height * 0.42), Offset(width * 0.53, height * 0.42), glassesPaint);
    }
  }

  Color _getSkinToneColor() {
    switch (config.skinToneId) {
      case 'skin_fair':
        return const Color(0xFFFFDFC4);
      case 'skin_tan':
        return const Color(0xFFE0B088);
      case 'skin_espresso':
        return const Color(0xFF6B4423);
      case 'skin_warm':
      default:
        return const Color(0xFFF0C5A0);
    }
  }

  Color _getHairColor() {
    try {
      final hex = config.hairColorHex.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF2B231D);
    }
  }

  Color _getOutfitPrimaryColor() {
    switch (config.outfitId) {
      case 'outfit_hoodie_slate':
        return const Color(0xFF334155);
      case 'outfit_lab_coat':
        return const Color(0xFFE2E8F0);
      case 'outfit_varsity_emerald':
      default:
        return const Color(0xFF1B4332);
    }
  }

  Color _getOutfitSecondaryColor() {
    switch (config.outfitId) {
      case 'outfit_hoodie_slate':
        return const Color(0xFFFF9500);
      case 'outfit_lab_coat':
        return const Color(0xFF38BDF8);
      case 'outfit_varsity_emerald':
      default:
        return const Color(0xFF52B788);
    }
  }

  Color _getAuraAccentColor() {
    switch (config.auraId) {
      case 'aura_celestial':
        return const Color(0xFF5856D6);
      case 'aura_neon':
        return const Color(0xFF32ADE6);
      case 'aura_botanical':
      default:
        return const Color(0xFF34C759);
    }
  }

  Color _getAuraBgColor() {
    switch (config.auraId) {
      case 'aura_celestial':
        return const Color(0xFFEEF2FF);
      case 'aura_neon':
        return const Color(0xFFF0F9FF);
      case 'aura_botanical':
      default:
        return const Color(0xFFF2FBF4);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarCustomPainter oldDelegate) {
    return oldDelegate.config != config || oldDelegate.showAura != showAura;
  }
}
