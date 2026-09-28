import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/progress/app_segmented_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Segmented progress indicator mounted in the screening top bar.
class RectificationScreeningStepIndicator extends StatelessWidget {
  const RectificationScreeningStepIndicator({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 80.w,
            child: const AppSegmentedProgress(total: 3, current: 1),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            key: RectificationKey.screeningStepLabel,
            style: context.textTheme.normal.text4Caption.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
        ],
      ),
    );
  }
}
