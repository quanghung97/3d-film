import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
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
                Assets.icons.iconNavStar.svg(
                  key: AppBottomNavKey.flourishStar,
                  width: 12.r,
                  height: 12.r,
                  colorFilter: ColorFilter.mode(
                    colors.icon.onDark,
                    BlendMode.srcIn,
                  ),
                ),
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
