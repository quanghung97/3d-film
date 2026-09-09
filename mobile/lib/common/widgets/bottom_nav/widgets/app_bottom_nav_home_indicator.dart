import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// The iOS-style home indicator strip drawn at the bar's foot.
class AppBottomNavHomeIndicator extends StatelessWidget {
  const AppBottomNavHomeIndicator({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 8.h),
    child: Center(
      child: Opacity(
        opacity: 0.3,
        child: Container(
          width: 134.r,
          height: 5.h,
          decoration: BoxDecoration(
            color: context.appColors.surface.frame,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    ),
  );
}
