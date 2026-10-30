import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../keys/splash_key.dart';

/// Live brand copy and ornament from Figma `2582:23367`.
class SplashBrand extends StatelessWidget {
  const SplashBrand({super.key});

  // Figma supplies an unbound resolved fill, not a variable binding.
  static const _wordmarkColor = Color(0xFFFFE7C7);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.appTitle,
          key: SplashKey.title,
          textAlign: TextAlign.center,
          style: typography.title.splashWordmark.copyWith(
            color: _wordmarkColor,
          ),
        ),
        SizedBox(height: context.h(1.8)),
        Text(
          l10n.splashTagline,
          key: SplashKey.tagline,
          textAlign: TextAlign.center,
          style: typography.body.text3Intrinsic.copyWith(
            color: AppColors.colorA39E93,
          ),
        ),
        SizedBox(height: context.h(12)),
        SvgPicture.asset(
          'assets/images/splash_ornament.svg',
          key: SplashKey.ornament,
          width: context.w(62),
          height: context.h(20),
          excludeFromSemantics: true,
        ),
      ],
    );
  }
}
