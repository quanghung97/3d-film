import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/keys/app_segmented_progress_key.dart';
import 'package:astara/core/theme/app_colors.dart';

/// A row of segment bars marking step progress.
class AppSegmentedProgress extends StatelessWidget {
  const AppSegmentedProgress({
    required this.total,
    required this.current,
    this.completedSegments,
    this.onSegmentTap,
    this.monochrome = false,
    super.key,
  });

  /// How many segments to render.
  final int total;

  /// 1-based index of the current step. Segments before it are active
  /// (opacity 1); the rest are inactive (opacity 0.4). Clamped to
  /// `0..total`, so an out-of-range value never crashes: below 1 activates
  /// nothing, above [total] activates every segment.
  final int current;

  /// Saved 0-based segment indexes. When omitted, the component retains its
  /// standard cumulative-progress appearance.
  final Set<int>? completedSegments;

  /// Called for a reachable segment's 0-based index.
  final ValueChanged<int>? onSegmentTap;
  final bool monochrome;

  @override
  Widget build(BuildContext context) {
    final activeCount = current.clamp(0, total);
    final currentIndex = activeCount - 1;
    final savedSegments = completedSegments;
    final hasTapTarget = onSegmentTap != null;

    return SizedBox(
      key: AppSegmentedProgressKey.progress,
      width: double.infinity,
      height: monochrome
          ? context.h(12)
          : hasTapTarget
          ? 24.h
          : 4.h,
      child: Row(
        children: [
          for (var index = 0; index < total; index++) ...[
            if (index > 0) SizedBox(width: context.w(monochrome ? 2 : 4)),
            Expanded(
              child: GestureDetector(
                key: AppSegmentedProgressKey.segment(index),
                behavior: HitTestBehavior.opaque,
                onTap:
                    onSegmentTap != null &&
                        (savedSegments == null
                            ? index < activeCount
                            : index == currentIndex ||
                                  savedSegments.contains(index))
                    ? () => onSegmentTap?.call(index)
                    : null,
                child: Align(
                  alignment: monochrome
                      ? Alignment.bottomCenter
                      : Alignment.center,
                  child: SizedBox(
                    height: 4.h,
                    width: double.infinity,
                    child: Opacity(
                      key: AppSegmentedProgressKey.segmentVisual(index),
                      opacity: monochrome
                          ? (index == currentIndex ? 1 : 0.4)
                          : savedSegments == null
                          ? index < activeCount
                                ? 1
                                : 0.28
                          : index == currentIndex
                          ? 1
                          : savedSegments.contains(index)
                          ? 0.55
                          : 0.18,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: monochrome
                              ? context.appColors.text.onOverlaySecondary
                              : index == currentIndex ||
                                    savedSegments?.contains(index) == true
                              ? context.appColors.text.accent
                              : Colors.white,
                          borderRadius: monochrome
                              ? null
                              : BorderRadius.circular(2.r),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
