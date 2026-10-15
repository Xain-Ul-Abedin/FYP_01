import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'colors.dart';
import 'theme_provider.dart';

/// Realtime Inkdrop Theme Transition Controller
/// Accurately ported from the Artixain design engine: expands a silky, 120 FPS
/// real-time ink droplet from the tapped toggle button's screen coordinates,
/// transitioning the live theme at mid-ripple and fading cleanly across the viewport.
class InkDropThemeTransition {
  static final GlobalKey rootRepaintBoundaryKey = GlobalKey();
  static bool _isTransitioning = false;

  /// Trigger the expanding inkdrop wave originating from the tapped button's coordinates
  static Future<void> trigger(
    BuildContext context,
    WidgetRef ref, {
    Offset? origin,
  }) async {
    if (_isTransitioning) return;
    _isTransitioning = true;

    // Crisp tactile tap feedback
    HapticFeedback.lightImpact();

    // 1. Resolve Global Screen Coordinates of the Tapped Control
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

    // 2. Mount the Artixain-Style Realtime Inkdrop Wave Overlay
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _ArtixainInkDropOverlayWidget(
        center: center,
        targetIsDark: targetIsDark,
        onToggleTheme: () {
          ref.read(themeModeProvider.notifier).toggleTheme();
        },
        onCompleted: () {
          entry.remove();
          _isTransitioning = false;
          HapticFeedback.lightImpact();
        },
      ),
    );

    overlayState.insert(entry);
  }
}

class _ArtixainInkDropOverlayWidget extends StatefulWidget {
  final Offset center;
  final bool targetIsDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onCompleted;

  const _ArtixainInkDropOverlayWidget({
    required this.center,
    required this.targetIsDark,
    required this.onToggleTheme,
    required this.onCompleted,
  });

  @override
  State<_ArtixainInkDropOverlayWidget> createState() =>
      _ArtixainInkDropOverlayWidgetState();
}

class _ArtixainInkDropOverlayWidgetState
    extends State<_ArtixainInkDropOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _radiusAnimation;
  late Animation<double> _fadeAnimation;
  bool _hasToggledTheme = false;

  @override
  void initState() {
    super.initState();
    // 650ms duration exactly matching Artixain's 0.65s inkdrop-wave curve
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    // Artixain cubic-bezier(0.22, 1, 0.36, 1) expansion curve
    _radiusAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
    );

    // Fade out cleanly at the end of the expansion (75% -> 100%)
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.75, 1.0, curve: Curves.easeOut),
    );

    _controller.addListener(() {
      // Apply theme mid-ripple (~38% progress, matching Artixain's 250ms timer)
      if (!_hasToggledTheme && _controller.value >= 0.38) {
        _hasToggledTheme = true;
        widget.onToggleTheme();
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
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
    // Calculate hypotenuse to furthest screen corner exactly as in Artixain
    final maxDx = math.max(widget.center.dx, size.width - widget.center.dx);
    final maxDy = math.max(widget.center.dy, size.height - widget.center.dy);
    final maxRadius = math.sqrt(maxDx * maxDx + maxDy * maxDy) * 1.08 + 32.0;

    return PopScope(
      canPop: false,
      child: AbsorbPointer(
        absorbing: true,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final currentRadius = _radiusAnimation.value * maxRadius;
            final opacity = (0.96 * (1.0 - _fadeAnimation.value)).clamp(0.0, 0.96);

            return CustomPaint(
              size: size,
              painter: _ArtixainInkDropPainter(
                center: widget.center,
                radius: currentRadius,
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

class _ArtixainInkDropPainter extends CustomPainter {
  final Offset center;
  final double radius;
  final double opacity;
  final bool targetIsDark;

  _ArtixainInkDropPainter({
    required this.center,
    required this.radius,
    required this.opacity,
    required this.targetIsDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 0.5 || opacity <= 0.0) return;

    // 1. Target Theme Solid Inkdrop Body
    final dropletColor = targetIsDark
        ? MatchaColors.obsidian
        : MatchaColors.lightBg;

    final fillPaint = Paint()
      ..color = dropletColor.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, fillPaint);

    // 2. Botanical Meniscus Wavefront Rim (Crisp, organic surface tension edge)
    if (radius > 4.0 && opacity > 0.05) {
      final rimColor = targetIsDark
          ? MatchaColors.darkMatchaAccent
          : MatchaColors.darkMatchaPrimary;

      // Soft outer bioluminescent glow
      final glowPaint = Paint()
        ..color = rimColor.withValues(alpha: opacity * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.min(10.0, radius * 0.12 + 2.0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(center, radius, glowPaint);

      // Sharp liquid surface tension wavefront
      final meniscusPaint = Paint()
        ..color = rimColor.withValues(alpha: opacity * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(center, radius, meniscusPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArtixainInkDropPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.opacity != opacity ||
        oldDelegate.targetIsDark != targetIsDark;
  }
}
