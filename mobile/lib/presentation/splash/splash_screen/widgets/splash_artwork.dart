import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../keys/splash_key.dart';

/// Celestial artwork from Figma `2582:23350`; excludes live brand text.
class SplashArtwork extends StatelessWidget {
  const SplashArtwork({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    key: SplashKey.artwork,
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/images/splash_background.webp',
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
      Positioned(
        top: context.h(2.475),
        left: context.w(154.15),
        width: context.w(101.652),
        height: context.h(98.837),
        child: SvgPicture.asset(
          'assets/images/splash_upper_shard.svg',
          excludeFromSemantics: true,
        ),
      ),
      Positioned(
        bottom: context.h(52.044),
        left: context.w(237.426),
        width: context.w(100.383),
        height: context.h(100.382),
        child: SvgPicture.asset(
          'assets/images/splash_lower_shard.svg',
          excludeFromSemantics: true,
        ),
      ),
    ],
  );
}
