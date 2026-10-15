import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'colors.dart';
import 'theme_provider.dart';

/// Submerged Real-Time Ink Drop Aperture Theme Transition Controller
/// Captures a GPU texture snapshot of the current viewport, toggles the live theme
/// underneath, and expands an organic fluid botanical sage aperture from the tap
/// origin, revealing the new theme with zero neon glare and 120 FPS performance.
class InkDropThemeTransition {
  static final GlobalKey rootRepaintBoundaryKey = GlobalKey();
  static bool _isTransitioning = false;

  /// Trigger the submerged theme reveal transition from the tapped control's context
  static Future<void> trigger(
    BuildContext context,
    WidgetRef ref, {
    Offset? origin,
  }) async {
    if (_isTransitioning) return; // Debounce while running
    _isTransitioning = true;

    // 1. Water Plunge Haptic Impact on Touch
    HapticFeedback.mediumImpact();

    // 2. Resolve Global Screen Coordinates of the Tapped Origin
    Offset center = origin ?? Offset.zero;
    if (origin == null) {
      try {
        final renderBox = context.findRenderObject() as RenderBox?;
        if (renderBox != null && renderBox.hasSize) {
          center = renderBox.localToGlobal(renderBox.size.center(Offset.zero));
        } else {
          final size = MediaQuery.of(context).size;
          center = Offset(size.width - 48, 48); // Fallback to top-right
        }
      } catch (_) {
        final size = MediaQuery.of(context).size;
        center = Offset(size.width - 48, 48);
      }
    }

    // 3. Capture GPU Texture Snapshot of the Current Viewport
    ui.Image? snapshot;
    try {
      final boundary = rootRepaintBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null && boundary.hasSize && !boundary.debugNeedsPaint) {
        final pixelRatio = View.of(context).devicePixelRatio.clamp(1.0, 2.0);
        snapshot = await boundary.toImage(pixelRatio: pixelRatio);
      }
    } catch (_) {
      snapshot = null;
    }

    if (!context.mounted) {
      snapshot?.dispose();
      _isTransitioning = false;
      return;
    }

    final overlayState = Overlay.of(context, rootOverlay: true);
    final isCurrentlyDark = ref.read(themeModeProvider.notifier).isDarkMode;
    final targetIsDark = !isCurrentlyDark;

    // 4. Immediately Invert the Live App Theme Underneath
    ref.read(themeModeProvider.notifier).toggleTheme();

    // 5. Mount the Submerged Liquid Aperture Overlay
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _SubmergedInkDropOverlayWidget(
        snapshot: snapshot,
        center: center,
        targetIsDark: targetIsDark,
        onCompleted: () {
          entry.remove();
          snapshot?.dispose();
          _isTransitioning = false;
          // Settling Haptic Pulse as the Droplet Clears the Viewport
          HapticFeedback.lightImpact();
        },
      ),
    );

    overlayState.insert(entry);
  }
}

class _SubmergedInkDropOverlayWidget extends StatefulWidget {
  final ui.Image? snapshot;
  final Offset center;
  final bool targetIsDark;
  final VoidCallback onCompleted;

  const _SubmergedInkDropOverlayWidget({
    required this.snapshot,
    required this.center,
    required this.targetIsDark,
    required this.onCompleted,
  });

  @override
  State<_SubmergedInkDropOverlayWidget> createState() =>
      _SubmergedInkDropOverlayWidgetState();
}

class _SubmergedInkDropOverlayWidgetState
    extends State<_SubmergedInkDropOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _radiusFactor;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _radiusFactor = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.92, curve: Curves.easeInOutCubic),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.88, 1.0, curve: Curves.easeOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onCompleted();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxDx = math.max(widget.center.dx, size.width - widget.center.dx);
    final maxDy = math.max(widget.center.dy, size.height - widget.center.dy);
    final maxRadius = math.sqrt(maxDx * maxDx + maxDy * maxDy) + 48.0;

    return PopScope(
      canPop: false,
      child: AbsorbPointer(
        absorbing: true,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final currentRadius = _radiusFactor.value * maxRadius;
            final opacity = (1.0 - _fadeAnimation.value).clamp(0.0, 1.0);

            return Opacity(
              opacity: opacity,
              child: CustomPaint(
                size: size,
                painter: _SubmergedAperturePainter(
                  snapshot: widget.snapshot,
                  center: widget.center,
                  radius: currentRadius,
                  progress: _controller.value,
                  targetIsDark: widget.targetIsDark,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SubmergedAperturePainter extends CustomPainter {
  final ui.Image? snapshot;
  final Offset center;
  final double radius;
  final double progress;
  final bool targetIsDark;

  _SubmergedAperturePainter({
    required this.snapshot,
    required this.center,
    required this.radius,
    required this.progress,
    required this.targetIsDark,
  });

  Path _buildOrganicLiquidPath(Offset center, double radius, double progress) {
    if (radius <= 0) return Path();
    final path = Path();
    const int segments = 48;
    // Harmonic surface tension dampening as aperture sweeps outwards
    final waveAmplitude = 3.5 * (1.0 - progress.clamp(0.0, 1.0));
    final phase = progress * 4.0 * math.pi;

    for (int i = 0; i < segments; i++) {
      final theta = (i * 2.0 * math.pi) / segments;
      final r = radius + waveAmplitude * math.sin(5.0 * theta + phase);
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fullScreenPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final holePath = _buildOrganicLiquidPath(center, radius, progress);
    final clipPath = Path.combine(PathOperation.difference, fullScreenPath, holePath);

    // 1. Render Old Snapshot Outside the Expanding Aperture Hole
    canvas.save();
    canvas.clipPath(clipPath);

    if (snapshot != null) {
      final imagePaint = Paint()..filterQuality = FilterQuality.medium;
      canvas.drawImageRect(
        snapshot!,
        Rect.fromLTWH(0, 0, snapshot!.width.toDouble(), snapshot!.height.toDouble()),
        Rect.fromLTWH(0, 0, size.width, size.height),
        imagePaint,
      );
    } else {
      // Fallback: solid shade if snapshotting was unavailable
      final fallbackPaint = Paint()
        ..color = targetIsDark ? MatchaColors.lightBg : MatchaColors.obsidian
        ..style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), fallbackPaint);
    }
    canvas.restore();

    // 2. Viscous Botanical Sage Ink Wavefront Meniscus (Around the Aperture Rim)
    if (radius > 4.0) {
      final alpha = (1.0 - (progress - 0.88).clamp(0.0, 0.12) / 0.12).clamp(0.0, 1.0);

      // A. Soft Bioluminescent Botanical Sage Glow (Zero Neon Glare)
      final glowPaint = Paint()
        ..color = (targetIsDark
                ? MatchaColors.darkMatchaAccent
                : MatchaColors.darkMatchaPrimary)
            .withValues(alpha: 0.50 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.min(16.0, radius * 0.18 + 4.0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawPath(holePath, glowPaint);

      // B. Matte Liquid Surface Tension Ring
      final meniscusPaint = Paint()
        ..color = (targetIsDark
                ? MatchaColors.darkMatchaPrimary
                : MatchaColors.matchaDeep)
            .withValues(alpha: 0.90 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6;
      canvas.drawPath(holePath, meniscusPaint);

      // C. Delicate Inner Sage White Highlight
      final highlightPaint = Paint()
        ..color = (targetIsDark ? Colors.white : MatchaColors.darkMatchaAccent)
            .withValues(alpha: 0.55 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawPath(holePath, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SubmergedAperturePainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.progress != progress ||
        oldDelegate.snapshot != snapshot ||
        oldDelegate.targetIsDark != targetIsDark;
  }
}
