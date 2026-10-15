import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'colors.dart';
import 'theme_provider.dart';

/// Submerged Real-Time Ink Drop Theme Transition Controller
/// Expands an organic fluid matcha ink droplet from the tapped control's
/// coordinates across the viewport, synchronizing theme inversion as the droplet
/// blankets the screen, and smoothly dissipating with pure 120 FPS GPU rendering.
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

    if (!context.mounted) {
      _isTransitioning = false;
      return;
    }

    final overlayState = Overlay.of(context, rootOverlay: true);
    final isCurrentlyDark = ref.read(themeModeProvider.notifier).isDarkMode;
    final targetIsDark = !isCurrentlyDark;

    // 3. Mount the Submerged Liquid Aperture Overlay
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _SubmergedInkDropOverlayWidget(
        center: center,
        targetIsDark: targetIsDark,
        onToggleTheme: () {
          ref.read(themeModeProvider.notifier).toggleTheme();
        },
        onCompleted: () {
          entry.remove();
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
  final Offset center;
  final bool targetIsDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onCompleted;

  const _SubmergedInkDropOverlayWidget({
    required this.center,
    required this.targetIsDark,
    required this.onToggleTheme,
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
  bool _hasToggledTheme = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
    );

    _radiusFactor = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.80, 1.0, curve: Curves.easeIn),
    );

    _controller.addListener(() {
      // Invert the live theme right when the droplet blankets the central viewport (~52%)
      if (!_hasToggledTheme && _controller.value >= 0.52) {
        _hasToggledTheme = true;
        widget.onToggleTheme();
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Fallback toggle if not yet toggled
        if (!_hasToggledTheme) {
          widget.onToggleTheme();
        }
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

            return CustomPaint(
              size: size,
              painter: _SubmergedInkDropPainter(
                center: widget.center,
                radius: currentRadius,
                progress: _controller.value,
                opacity: opacity,
                targetIsDark: widget.targetIsDark,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SubmergedInkDropPainter extends CustomPainter {
  final Offset center;
  final double radius;
  final double progress;
  final double opacity;
  final bool targetIsDark;

  _SubmergedInkDropPainter({
    required this.center,
    required this.radius,
    required this.progress,
    required this.opacity,
    required this.targetIsDark,
  });

  Path _buildOrganicLiquidPath(Offset center, double radius, double progress) {
    if (radius <= 0) return Path();
    final path = Path();
    const int segments = 40;
    // Harmonic surface tension wave dampening as droplet sweeps outwards
    final waveAmplitude = 4.0 * (1.0 - progress.clamp(0.0, 1.0));
    final phase = progress * 3.5 * math.pi;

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
    if (radius <= 1.0 || opacity <= 0.0) return;

    final dropletPath = _buildOrganicLiquidPath(center, radius, progress);

    // 1. Organic Ink Droplet Fill with Botanical Radial Gradient
    final inkFillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = ui.Gradient.radial(
        center,
        radius.clamp(1.0, double.infinity),
        targetIsDark
            ? [
                MatchaColors.obsidian.withValues(alpha: opacity),
                MatchaColors.surfaceCharcoal.withValues(alpha: opacity * 0.98),
                MatchaColors.darkMatchaSecondary.withValues(alpha: opacity * 0.92),
              ]
            : [
                MatchaColors.lightBg.withValues(alpha: opacity),
                MatchaColors.lightBgSurface.withValues(alpha: opacity * 0.98),
                MatchaColors.lightBorder.withValues(alpha: opacity * 0.92),
              ],
        const [0.0, 0.70, 1.0],
      );

    canvas.drawPath(dropletPath, inkFillPaint);

    // 2. Viscous Meniscus Rim Wavefront (Glowing Botanical Edge)
    if (radius > 4.0) {
      final ringAlpha = (opacity * 0.95).clamp(0.0, 1.0);

      // A. Bioluminescent Botanical Glow
      final glowPaint = Paint()
        ..color = (targetIsDark
                ? MatchaColors.darkMatchaAccent
                : MatchaColors.darkMatchaPrimary)
            .withValues(alpha: 0.55 * ringAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.min(14.0, radius * 0.15 + 3.0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawPath(dropletPath, glowPaint);

      // B. Sharp Liquid Surface Tension Ring
      final meniscusPaint = Paint()
        ..color = (targetIsDark
                ? MatchaColors.darkMatchaPrimary
                : MatchaColors.matchaDeep)
            .withValues(alpha: 0.90 * ringAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4;
      canvas.drawPath(dropletPath, meniscusPaint);

      // C. Delicate Inner Refraction Meniscus
      final highlightPaint = Paint()
        ..color = (targetIsDark ? Colors.white : MatchaColors.darkMatchaAccent)
            .withValues(alpha: 0.60 * ringAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawPath(dropletPath, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SubmergedInkDropPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.progress != progress ||
        oldDelegate.opacity != opacity ||
        oldDelegate.targetIsDark != targetIsDark;
  }
}

