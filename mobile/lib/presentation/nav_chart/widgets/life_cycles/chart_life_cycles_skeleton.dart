import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// Placeholder geometry follows the planet carousel and compact period details.
class ChartLifeCyclesSkeleton extends StatelessWidget {
  const ChartLifeCyclesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;
    return ExcludeSemantics(
      child: AppShimmerV2(
        baseColor: white.withValues(alpha: .08),
        highlightColor: white.withValues(alpha: .24),
        child: const Column(
          children: [
            SizedBox(
              key: ChartKey.cycleSkeletonTimeline,
              height: 162,
              child: Align(
                alignment: Alignment.topCenter,
                child: _Shape(
                  key: ChartKey.cycleSkeletonArt,
                  width: 150,
                  height: 150,
                  circle: true,
                ),
              ),
            ),
            SizedBox(height: 18),
            Column(
              key: ChartKey.cycleSkeletonSummary,
              children: [
                _Shape(width: 64, height: 18),
                SizedBox(height: 4),
                _Shape(width: 110, height: 26),
                SizedBox(height: 18),
                _Shape(width: 230, height: 24),
                SizedBox(height: 4),
                _Shape(width: 260, height: 20),
                SizedBox(height: 18),
                _Shape(width: 202, height: 46),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Shape extends StatelessWidget {
  const _Shape({
    required this.width,
    required this.height,
    this.circle = false,
    super.key,
  });

  final double width;
  final double height;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(4),
    ),
  );
}
