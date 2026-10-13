import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// One shimmer animation shared by the timeline and selected-period card.
class ChartLifeCyclesSkeleton extends StatelessWidget {
  const ChartLifeCyclesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;
    return ExcludeSemantics(
      child: AppShimmerV2(
        baseColor: white.withValues(alpha: 0.08),
        highlightColor: white.withValues(alpha: 0.24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              key: ChartKey.cycleSkeletonTimeline,
              children: [
                for (var i = 0; i < 6; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      child: Column(
                        children: [
                          const _Shape(width: 30, height: 30, circle: true),
                          SizedBox(height: AppSpacing.md),
                          const _Shape(width: 38, height: 8),
                          SizedBox(height: AppSpacing.xs),
                          const _Shape(width: 44, height: 6),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 20.h),
            Container(
              key: ChartKey.cycleSkeletonSummary,
              padding: EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const _Shape(
                        key: ChartKey.cycleSkeletonArt,
                        width: 68,
                        height: 68,
                        circle: true,
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _Shape(height: 16),
                            SizedBox(height: AppSpacing.sm),
                            const _Shape(height: 10),
                            SizedBox(height: AppSpacing.sm),
                            const _Shape(width: 90, height: 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  const _Shape(height: 90),
                  SizedBox(height: AppSpacing.lg),
                  const _Shape(height: 6),
                  SizedBox(height: 10.h),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Shape(width: 72, height: 8),
                      _Shape(width: 72, height: 8),
                    ],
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

class _Shape extends StatelessWidget {
  const _Shape({
    required this.height,
    this.width,
    this.circle = false,
    super.key,
  });

  final double height;
  final double? width;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
    height: circle ? height.r : height.h,
    width: circle ? width?.r : width?.w,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(AppRadius.xs),
    ),
  );
}
