import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer_box.dart';

/// Opened-letter-shaped loading placeholder used only by Ask Letter List.
class AskLetterCardShimmer extends StatelessWidget {
  const AskLetterCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 358.w,
      height: 80.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg(isLighter: true)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            child: Row(
              children: [
                AppShimmerBox(
                  width: 48.w,
                  height: 40.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppShimmerBox(
                        width: 150.w,
                        height: 16.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 8.h),
                      AppShimmerBox(
                        width: 200.w,
                        height: 12.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
