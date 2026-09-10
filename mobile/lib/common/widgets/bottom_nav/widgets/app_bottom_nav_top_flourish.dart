import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// The star-and-rules ornament straddling the bar's top edge.
class AppBottomNavTopFlourish extends StatelessWidget {
  const AppBottomNavTopFlourish({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: 12.h,
      child: Center(
        child: Icon(Icons.star, size: 12.r, color: colors.icon.onDark),
      ),
    );
  }
}
