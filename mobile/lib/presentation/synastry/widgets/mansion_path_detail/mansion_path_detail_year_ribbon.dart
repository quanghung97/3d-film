import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/curved_ribbon_caption.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';

/// Reuses the notification detail's ribbon geometry and artwork for the
/// selected year. Only the caption changes; the header stays visually aligned
/// with the app's existing parchment detail sheets.
class MansionPathDetailYearRibbon extends StatelessWidget {
  const MansionPathDetailYearRibbon({required this.year, super.key});

  final int year;

  @override
  Widget build(BuildContext context) => Center(
    child: CurvedRibbonCaption(
      key: SynastryKey.readingDashaSheetYearRibbon,
      caption: '$year',
      ribbon: Assets.images.notificationDetailRibbonBanner,
      width: 233.w,
      height: 112.h,
      style: context.textTheme.body.text2Intrinsic.medium.copyWith(
        color: context.appColors.text.darkBlue.primary,
      ),
    ),
  );
}
