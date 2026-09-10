import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_lifemap_cta_key.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_astrology_mode.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Selects the mode-specific artwork for [AppLifemapCta].
class AppLifemapCtaIllustration extends StatelessWidget {
  const AppLifemapCtaIllustration({required this.mode, super.key});

  final AppAstrologyMode mode;

  @override
  Widget build(BuildContext context) => switch (mode) {
    AppAstrologyMode.vedic => Assets.images.imageLifemapLotus.image(
      key: AppLifemapCtaKey.illustration,
      width: 48.r,
      height: 39.r,
      fit: BoxFit.contain,
    ),
    AppAstrologyMode.western => Assets.images.imageLifemapStarburst.image(
      key: AppLifemapCtaKey.illustration,
      width: 45.r,
      fit: BoxFit.contain,
    ),
  };
}
