import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/common/widgets/shimmer/app_shimmer_box.dart';
import 'package:astara/core/theme/app_spacing.dart';

/// A saved-partner reading row while Synastry loads.
class SynastryCardPlaceholder extends StatelessWidget {
  const SynastryCardPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: AppCardBg()),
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
