import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Shared label-and-control layout for the profile sheet's form sections.
class SynastryProfileSheetField extends StatelessWidget {
  const SynastryProfileSheetField({
    required this.label,
    required this.child,
    super.key,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: typography.body.text4.bold.copyWith(
            color: colors.text.onPrimary,
          ),
        ),
        SizedBox(height: 6.h),
        child,
      ],
    );
  }
}
