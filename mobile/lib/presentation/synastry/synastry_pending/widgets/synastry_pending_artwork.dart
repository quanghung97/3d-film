import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/gen/assets.gen.dart';

/// Reaching hands from Figma 2753:6855, preserving the original cropped assets.
class SynastryPendingArtwork extends StatelessWidget {
  const SynastryPendingArtwork({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    return SizedBox(
      height: 166.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -23.w,
            top: 0,
            child: Assets.images.synastry.imageSynastryHandsReaching1.image(
              width: 201.w,
              height: 110.h,
            ),
          ),
          Positioned(
            left: 189.w,
            top: 11.h,
            child: Assets.images.synastry.imageSynastryHandsReaching2.image(
              width: 192.w,
              height: 155.h,
            ),
          ),
        ],
      ),
    );
  }
}
