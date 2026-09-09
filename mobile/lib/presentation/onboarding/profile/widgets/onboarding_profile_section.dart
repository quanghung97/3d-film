import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class OnboardingProfileSection extends StatelessWidget {
  const OnboardingProfileSection({
    required this.label,
    required this.child,
    this.spacing = 12,
    super.key,
  });

  final String label;
  final Widget child;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppTypography.of(context).body.compact.bold.copyWith(
            color: context.appColors.text.onPrimary,
            fontSize: 12.sp,
            height: 15 / 12,
          ),
        ),
        SizedBox(height: spacing.h),
        child,
      ],
    );
  }
}
