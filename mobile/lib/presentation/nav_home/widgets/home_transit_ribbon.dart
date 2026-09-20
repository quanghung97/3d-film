import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/curved_ribbon_caption.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// The engraved ribbon heading above the Home transit list (Figma
/// `847:8514` → `Frame 18`).
///
/// Figma draws the caption as a `TEXT_PATH` curving along the ribbon's sag;
/// [CurvedRibbonCaption] reproduces that curve for a real localized caption.
class HomeTransitRibbon extends StatelessWidget {
  const HomeTransitRibbon({required this.title, super.key});

  /// Localized caption drawn along the ribbon's curve.
  final String title;

  /// The ribbon artwork's Figma size; the caption geometry is expressed as
  /// fractions of it so both scale together.
  static const _designSize = Size(233, 112);

  @override
  Widget build(BuildContext context) {
    return CurvedRibbonCaption(
      key: HomeKey.transitOverviewBanner,
      caption: title,
      ribbon: Assets.images.imageTransitOverviewBanner,
      width: _designSize.width.w,
      height: _designSize.height.h,
      style: context.textTheme.body.text2.medium.copyWith(
        color: context.appColors.text.onPrimary,
      ),
    );
  }
}
