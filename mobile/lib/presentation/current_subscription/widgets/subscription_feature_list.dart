import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/current_subscription/keys/current_subscription_key.dart';

/// The `INCLUDED PRO FEATURES` block (Figma `601:10143`): a gold heading over
/// key-bulleted benefit lines.
class SubscriptionFeatureList extends StatelessWidget {
  const SubscriptionFeatureList({
    required this.heading,
    required this.features,
    super.key,
  });

  final String heading;
  final List<String> features;

  @override
  Widget build(BuildContext context) {
    final textColors = context.appColors.text;

    return Column(
      key: CurrentSubscriptionKey.featureList,
      children: [
        Text(
          heading,
          key: CurrentSubscriptionKey.featuresHeading,
          style: context.textTheme.body.text5Intrinsic.semibold.copyWith(
            color: textColors.yellow.primary,
            fontFamily: AppTokenFontFamilies.serif,
          ),
        ),
        16.verticalSpace,
        for (final (index, feature) in features.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: index == features.length - 1 ? 0 : 8.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Assets.icons.iconSubscriptionKey.image(
                  width: 15.w,
                  height: 22.h,
                  fit: BoxFit.contain,
                ),
                12.horizontalSpace,
                Expanded(
                  child: Text(
                    feature,
                    key: CurrentSubscriptionKey.featureItem(index),
                    style: context.textTheme.body.text4Intrinsic.copyWith(
                      color: textColors.base.whiteSecondary,
                      fontFamily: AppTokenFontFamilies.serif,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
