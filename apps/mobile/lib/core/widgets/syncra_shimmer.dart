import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Reusable Matcha-Themed Shimmering Container
/// Provides smooth 120 FPS gradient sweep across placeholders
class SyncraShimmer extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const SyncraShimmer({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  State<SyncraShimmer> createState() => _SyncraShimmerState();
}

class _SyncraShimmerState extends State<SyncraShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark
        ? const Color(0xFF1B221D)
        : const Color(0xFFE7ECE4);

    final highlightColor = isDark
        ? const Color(0xFF28342B)
        : const Color(0xFFF6FAF3);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: const [0.1, 0.5, 0.9],
              transform: _SlidingGradientTransform(slidePercent: _controller.value),
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;
  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (slidePercent * 2 - 1), 0.0, 0.0);
  }
}

/// Generic Rounded Shimmer Skeleton Box
class SyncraSkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const SyncraSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF232D25) : const Color(0xFFE2E7DE),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Circular Shimmer Skeleton Orb
class SyncraSkeletonCircle extends StatelessWidget {
  final double size;
  final EdgeInsetsGeometry? margin;

  const SyncraSkeletonCircle({
    super.key,
    required this.size,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF232D25) : const Color(0xFFE2E7DE),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Complete Shimmer Skeleton for Syncra Home Dashboard
class SyncraHomeSkeleton extends StatelessWidget {
  const SyncraHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderColor = isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;

    return SyncraShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Bar Skeleton
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: const Row(
                children: [
                  SyncraSkeletonCircle(size: 32),
                  SizedBox(width: 8),
                  SyncraSkeletonCircle(size: 36),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SyncraSkeletonBox(width: 110, height: 14, borderRadius: 6),
                        SizedBox(height: 6),
                        SyncraSkeletonBox(width: 80, height: 10, borderRadius: 4),
                      ],
                    ),
                  ),
                  SyncraSkeletonBox(width: 44, height: 24, borderRadius: 12),
                  SizedBox(width: 6),
                  SyncraSkeletonBox(width: 44, height: 24, borderRadius: 12),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Hero Sprint Card Skeleton
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SyncraSkeletonBox(width: 120, height: 22, borderRadius: 12),
                      SyncraSkeletonBox(width: 60, height: 22, borderRadius: 12),
                    ],
                  ),
                  SizedBox(height: 14),
                  SyncraSkeletonBox(width: 220, height: 18, borderRadius: 6),
                  SizedBox(height: 8),
                  SyncraSkeletonBox(width: 160, height: 12, borderRadius: 4),
                  SizedBox(height: 18),
                  SyncraSkeletonBox(height: 8, borderRadius: 4),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Tools Row Skeleton
            Row(
              children: List.generate(
                3,
                (index) => const Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: SyncraSkeletonBox(height: 42, borderRadius: 24),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Habits Sprint List Skeleton
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SyncraSkeletonBox(width: 130, height: 16, borderRadius: 6),
                      SyncraSkeletonBox(width: 50, height: 20, borderRadius: 10),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(
                    3,
                    (i) => const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SyncraSkeletonCircle(size: 26),
                          SizedBox(width: 12),
                          Expanded(
                            child: SyncraSkeletonBox(height: 14, borderRadius: 6),
                          ),
                          SizedBox(width: 12),
                          SyncraSkeletonBox(width: 48, height: 18, borderRadius: 9),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Weekly Study Bar Chart Skeleton
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SyncraSkeletonBox(width: 140, height: 16, borderRadius: 6),
                      SyncraSkeletonBox(width: 50, height: 22, borderRadius: 10),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 120,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(
                        7,
                        (i) => SyncraSkeletonBox(
                          width: 16,
                          height: (40 + (i * 12)).toDouble().clamp(30.0, 110.0),
                          borderRadius: 8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
