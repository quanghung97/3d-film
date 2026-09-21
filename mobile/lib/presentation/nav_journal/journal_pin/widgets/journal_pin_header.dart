import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Header used by G-01/G-02/G-04 (book/pin illustration + title +
/// description). Relocated and parameterized from the former
/// `pin_setup/widgets/pin_setup_header.dart` so G-01/G-02/G-04 can share it
/// with per-screen copy instead of duplicating the layout.
class JournalPinHeader extends StatelessWidget {
  const JournalPinHeader({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        99.verticalSpace,
        Assets.images.bookPin.image(
          height: 120.h,
          width: 134.w,
          fit: BoxFit.cover,
        ),
        8.verticalSpace,
        Text(
          title,
          style: context.textTheme.body.text1Intrinsic.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        12.verticalSpace,
        Text(
          description,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text4Intrinsic.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
      ],
    );
  }
}
