import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/gen/assets.gen.dart';

class HomeLifeMapDomainContent extends StatelessWidget {
  const HomeLifeMapDomainContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: AppCardBg(isActive: true)),
          Positioned(
            left: 0,
            bottom: 2.h,
            right: 0,
            child: Assets.images.lifemap.lifemapCarpetDecoration.image(),
          ),
          Positioned(
            left: 0,
            bottom: 24.h,
            child: Assets.images.lifemap.lifemapSun.image(height: 71.h),
          ),
          Positioned(
            right: 0,
            bottom: 32.h,
            child: Assets.images.imageLifemapStarburst.image(height: 104.h),
          ),
          Container(padding: EdgeInsets.only(bottom: 104.h)),
        ],
      ),
    );
  }
}
