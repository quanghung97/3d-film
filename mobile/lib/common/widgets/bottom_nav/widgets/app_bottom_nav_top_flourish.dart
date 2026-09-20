import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The star-and-rules ornament straddling the bar's top edge.
class AppBottomNavTopFlourish extends StatelessWidget {
  const AppBottomNavTopFlourish({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: 12.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final lineWidth = math.min(
            184.0,
            math.max(0.0, constraints.maxWidth - 12.r) / 2,
          );

          return Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: lineWidth,
                  height: 2.h,
                  child: Assets.icons.iconLineLeft.svg(fit: BoxFit.fill),
                ),
                Icon(Icons.star, size: 12.r, color: colors.icon.onDark),
                SizedBox(
                  width: lineWidth,
                  height: 2.h,
                  child: Assets.icons.iconLineRight.svg(fit: BoxFit.fill),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
