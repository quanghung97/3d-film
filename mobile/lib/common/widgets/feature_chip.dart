import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class FeatureChip extends StatelessWidget {
  final String label;

  const FeatureChip({required this.label, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      alignment: Alignment.center,
      child: Text(
        label,
        style: context.textTheme.body.compact.copyWith(
          color: context.appColors.text.base.white,
        ),
      ),
    );
  }
}
