import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_segmented_progress_key.dart';
import 'package:lifelight/core/theme/app_gradients.dart';

/// A row of gradient-filled segment bars marking step progress (Figma
/// `Frame 26` / `297:1269`), e.g. rectification's screening step indicator.
class AppSegmentedProgress extends StatelessWidget {
  const AppSegmentedProgress({
    required this.total,
    required this.current,
    super.key,
  });

  /// How many segments to render.
  final int total;

  /// 1-based index of the current step. Segments before it are active
  /// (opacity 1); the rest are inactive (opacity 0.4). Clamped to
  /// `0..total`, so an out-of-range value never crashes: below 1 activates
  /// nothing, above [total] activates every segment.
  final int current;

  @override
  Widget build(BuildContext context) {
    final activeCount = current.clamp(0, total);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < total; index++) ...[
          if (index > 0) SizedBox(width: 2.w),
          Opacity(
            key: AppSegmentedProgressKey.segment(index),
            opacity: index < activeCount ? 1 : 0.4,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppGradients.subtleCardBorder,
              ),
              child: SizedBox(width: 30.w, height: 4.h),
            ),
          ),
        ],
      ],
    );
  }
}
