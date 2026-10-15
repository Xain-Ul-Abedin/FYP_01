import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'colors.dart';
import 'theme_provider.dart';

/// Embedded Real-Time UI Inkdrop Theme Transition Controller
/// Captures a pixel-perfect GPU snapshot of the active viewport, switches the live
/// app theme underneath, and expands an organic circular aperture in the old snapshot
/// directly from the tapped action button's origin. The user sees their actual
/// new theme UI sweeping outwards in real time with zero fake overlay colors.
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

    // 3. Immediately Invert the Live App Theme Underneath
    ref.read(themeModeProvider.notifier).toggleTheme();

    // If snapshotting failed, simply complete without showing a glitchy overlay
    if (snapshot == null) {
      _isTransitioning = false;
      HapticFeedback.lightImpact();
      return;
    }

    // 4. Mount the Embedded Real-Time Aperture Overlay
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _EmbeddedRealtimeInkDropWidget(
        snapshot: snapshot!,
        center: center,
        targetIsDark: targetIsDark,
        onCompleted: () {
          entry.remove();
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
  final ui.Image snapshot;
  final Offset center;
  final bool targetIsDark;
  final VoidCallback onCompleted;

  const _EmbeddedRealtimeInkDropWidget({
    required this.snapshot,
    required this.center,
    required this.targetIsDark,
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

  @override
  void initState() {
    super.initState();
    // 500ms duration for a silky, smooth real-time expansion
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _radiusFactor = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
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
    final maxRadius = math.sqrt(maxDx * maxDx + maxDy * maxDy) + 36.0;

    return PopScope(
      canPop: false,
      child: AbsorbPointer(
        absorbing: true,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final currentRadius = _radiusFactor.value * maxRadius;

            return CustomPaint(
              size: size,
              painter: _EmbeddedAperturePainter(
                snapshot: widget.snapshot,
                center: widget.center,
                radius: currentRadius,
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
  final ui.Image snapshot;
  final Offset center;
  final double radius;
  final bool targetIsDark;

  _EmbeddedAperturePainter({
    required this.snapshot,
    required this.center,
    required this.radius,
    required this.targetIsDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Cut out a circular hole in the old theme snapshot using GPU evenOdd winding
    // Points outside the circle = winding 1 (drawn)
    // Points inside the circle = winding 2 (clipped out, revealing the live new UI!)
    final clipPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: radius.clamp(0.0, double.infinity)));

    canvas.save();
    canvas.clipPath(clipPath);

    final imagePaint = Paint()..filterQuality = FilterQuality.medium;
    canvas.drawImageRect(
      snapshot,
      Rect.fromLTWH(0, 0, snapshot.width.toDouble(), snapshot.height.toDouble()),
      Rect.fromLTWH(0, 0, size.width, size.height),
      imagePaint,
    );

    canvas.restore();

    // 2. Botanical Liquid Surface Tension Wavefront Rim
    if (radius > 4.0) {
      final rimColor = targetIsDark
          ? MatchaColors.darkMatchaAccent
          : MatchaColors.darkMatchaPrimary;

      // Soft bioluminescent glow behind the wavefront rim
      final glowPaint = Paint()
        ..color = rimColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.min(10.0, radius * 0.12 + 2.0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(center, radius, glowPaint);

      // Crisp 1.8px liquid surface tension ring
      final meniscusPaint = Paint()
        ..color = rimColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawCircle(center, radius, meniscusPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmbeddedAperturePainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.snapshot != snapshot ||
        oldDelegate.targetIsDark != targetIsDark;
  }
}
