import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Book/pin illustration + title + description, shared by every PIN screen:
/// the journal gate (G-01/G-02/G-04) and the change-PIN flow
/// (UC-JOUR-W-03). Lives in `common/` because two features consume it.
class AppPinHeader extends StatelessWidget {
  const AppPinHeader({
    required this.title,
    required this.description,
    super.key,
    this.titleKey,
    this.descriptionKey,
  });

  final String title;
  final String description;

  /// Supplied by the owning feature so its tests can select the copy that
  /// changes per step (testing.md — shared widgets do not import feature
  /// keys, and a key on this widget would not identify its children).
  final Key? titleKey;
  final Key? descriptionKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Figma `860:9050`: the top-bar occupies the first 64dp inside the
        // safe area and `image 81` starts at y=161 absolute, i.e. 117 below
        // the safe-area top once the 44dp status bar is excluded. The
        // artwork is 134x119, not 134x120.
        117.verticalSpace,
        Assets.images.bookPin.image(
          height: 119.h,
          width: 134.w,
          fit: BoxFit.cover,
        ),
        8.verticalSpace,
        Text(
          title,
          key: titleKey,
          style: context.textTheme.body.text1Intrinsic.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        12.verticalSpace,
        SizedBox(
          height: 40.h,
          child: Text(
            description,
            key: descriptionKey,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text4Intrinsic.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
        ),
      ],
    );
  }
}
