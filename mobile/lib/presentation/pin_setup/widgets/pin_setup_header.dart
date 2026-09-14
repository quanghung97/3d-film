import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class PinSetupHeader extends StatelessWidget {
  const PinSetupHeader({super.key});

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
          l10n.journalPinSetupTitle,
          style: context.textTheme.body.text1.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        12.verticalSpace,
        Text(
          l10n.journalPinSetupDescription,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text4.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
      ],
    );
  }
}
