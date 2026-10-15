import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'colors.dart';
import 'theme_provider.dart';

/// Embedded Real-Time UI Inkdrop Theme Transition Controller
/// Captures a GPU snapshot of the active viewport, switches the live app theme
/// underneath, and expands an organic circular aperture in the old snapshot
/// directly from the tapped action button's origin. The user sees their actual
/// new theme UI sweeping outwards in real time with an organic botanical wavefront rim.
class InkDropThemeTransition {
  static final GlobalKey rootRepaintBoundaryKey = GlobalKey();
  static bool _isTransitioning = false;

  /// Trigger the real-time UI reveal originating from the tapped button's coordinates
  static Future<void> trigger(
    BuildContext context,
    WidgetRef ref, {
    Offset? origin,
  }) async {
    if (_isTransitioning) return;
    _isTransitioning = true;

    // Crisp tactile haptic impact on tap
    HapticFeedback.lightImpact();

    // 1. Resolve Global Coordinates of the Tapped Button
    Offset center = origin ?? Offset.zero;
    if (origin == null) {
      try {
        final renderBox = context.findRenderObject() as RenderBox?;
        if (renderBox != null && renderBox.hasSize) {
          center = renderBox.localToGlobal(renderBox.size.center(Offset.zero));
        } else {
          final size = MediaQuery.of(context).size;
          center = Offset(size.width - 48, 48);
        }
      } catch (_) {
        final size = MediaQuery.of(context).size;
        center = Offset(size.width - 48, 48);
      }
    }

    // 2. Capture GPU Texture Snapshot of the Active Viewport
    ui.Image? snapshot;
    try {
      final boundary = rootRepaintBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null && boundary.hasSize) {
        snapshot = await boundary.toImage(pixelRatio: 1.0);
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

    // 3. Mount the Embedded Real-Time Aperture Overlay
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _EmbeddedRealtimeInkDropWidget(
        snapshot: snapshot,
        center: center,
        targetIsDark: targetIsDark,
        onToggleTheme: () {
          ref.read(themeModeProvider.notifier).toggleTheme();
        },
        onCompleted: () {
          if (entry.mounted) {
            entry.remove();
          }
          snapshot?.dispose();
          _isTransitioning = false;
          HapticFeedback.lightImpact();
        },
      ),
    );

    overlayState.insert(entry);
  }
}

class _EmbeddedRealtimeInkDropWidget extends StatefulWidget {
  final ui.Image? snapshot;
  final Offset center;
  final bool targetIsDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onCompleted;

  const _EmbeddedRealtimeInkDropWidget({
    required this.snapshot,
    required this.center,
    required this.targetIsDark,
    required this.onToggleTheme,
    required this.onCompleted,
  });

  @override
  State<_EmbeddedRealtimeInkDropWidget> createState() =>
      _EmbeddedRealtimeInkDropWidgetState();
}

class _EmbeddedRealtimeInkDropWidgetState
    extends State<_EmbeddedRealtimeInkDropWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _radiusFactor;
  late Animation<double> _fadeAnimation;
  bool _hasToggledTheme = false;

  @override
  void initState() {
    super.initState();
    // 550ms duration matching Artixain's liquid wave curve
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    // Artixain cubic-bezier(0.22, 1, 0.36, 1) expansion curve
    _radiusFactor = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
    );

    // Fade out at end if running fallback mode (75% -> 100%)
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.75, 1.0, curve: Curves.easeOut),
    );

    if (widget.snapshot != null) {
      // With snapshot: toggle theme on next frame so overlay is already mounted at r=0
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_hasToggledTheme && mounted) {
          _hasToggledTheme = true;
          widget.onToggleTheme();
        }
      });
    } else {
      // Without snapshot: toggle theme mid-ripple at ~38% (matching Artixain 250ms)
      _controller.addListener(() {
        if (!_hasToggledTheme && _controller.value >= 0.38) {
          _hasToggledTheme = true;
          widget.onToggleTheme();
        }
      });
    }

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
              painter: _EmbeddedAperturePainter(
                snapshot: widget.snapshot,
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

class _EmbeddedAperturePainter extends CustomPainter {
  final ui.Image? snapshot;
  final Offset center;
  final double radius;
  final double opacity;
  final bool targetIsDark;

  _EmbeddedAperturePainter({
    required this.snapshot,
    required this.center,
    required this.radius,
    required this.opacity,
    required this.targetIsDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 0.0) return;

    if (snapshot != null) {
      // 1. Cut out a circular aperture hole in the old theme snapshot using GPU evenOdd winding
      // Points outside the circle = winding 1 (drawn)
      // Points inside the circle = winding 2 (clipped out, revealing the live new UI in real time!)
      final clipPath = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addOval(Rect.fromCircle(
          center: center,
          radius: radius.clamp(0.0, double.infinity),
        ));

      canvas.save();
      canvas.clipPath(clipPath);

      final imagePaint = Paint()..filterQuality = FilterQuality.low;
      canvas.drawImageRect(
        snapshot!,
        Rect.fromLTWH(
          0,
          0,
          snapshot!.width.toDouble(),
          snapshot!.height.toDouble(),
        ),
        Rect.fromLTWH(0, 0, size.width, size.height),
        imagePaint,
      );

      canvas.restore();
    } else {
      // 2. Fallback: Organic botanical liquid droplet
      final dropletColor = targetIsDark
          ? MatchaColors.obsidian
          : MatchaColors.lightBg;

      final fillPaint = Paint()
        ..color = dropletColor.withValues(alpha: 0.94 * opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, radius, fillPaint);
    }

    // 3. Botanical Liquid Surface Tension Wavefront Rim
    if (radius > 4.0 && opacity > 0.05) {
      final rimColor = targetIsDark
          ? MatchaColors.darkMatchaAccent
          : MatchaColors.darkMatchaPrimary;

      // Soft bioluminescent glow behind the wavefront rim
      final glowPaint = Paint()
        ..color = rimColor.withValues(alpha: 0.35 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.min(10.0, radius * 0.12 + 2.0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(center, radius, glowPaint);

      // Crisp 1.8px liquid surface tension ring
      final meniscusPaint = Paint()
        ..color = rimColor.withValues(alpha: 0.85 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawCircle(center, radius, meniscusPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmbeddedAperturePainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.opacity != opacity ||
        oldDelegate.snapshot != snapshot ||
        oldDelegate.targetIsDark != targetIsDark;
  }
}
