import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer_box.dart';
import 'package:lifelight/core/theme/app_spacing.dart';

/// One transit row standing in for a reading that has not arrived yet.
///
/// Built on the same parchment frame and padding as [HomeTransitCard], so
/// the section keeps its height and the rows do not jump when the feed
/// lands — only the copy inside them resolves.
class HomeTransitCardPlaceholder extends StatelessWidget {
  const HomeTransitCardPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: AppCardBg(isActive: true)),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 20.h,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppShimmerBox(
                      width: 140.w,
                      height: 16.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    SizedBox(height: 6.h),
                    AppShimmerBox(
                      width: 110.w,
                      height: 12.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.md),
              AppShimmerBox(
                width: 54.w,
                height: 12.h,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
