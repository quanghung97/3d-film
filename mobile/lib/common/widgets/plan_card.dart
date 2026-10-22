import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/display/plan_display.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({
    required this.onTap,
    required this.planType,
    required this.isActive,
    required this.priceDisplay,
    this.priceKey,
    this.savingsLabel,
    this.savingsKey,
    this.fullWidth = false,
    super.key,
  });

  final StoreProductId planType;
  final bool isActive;
  final String priceDisplay;
  final Key? priceKey;
  final String? savingsLabel;
  final Key? savingsKey;
  final bool fullWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: fullWidth ? double.infinity : null,
            height: fullWidth ? double.infinity : null,
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: context.appColors.bg.unactive.withValues(alpha: 0.06),
              border: Border.all(
                color: isActive
                    ? context.appColors.text.yellow.primary
                    : context.appColors.border.faint,
              ),
              borderRadius: BorderRadius.circular(context.radius.small),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.proAstrologer,
                  style: context.textTheme.body.text3.medium.copyWith(
                    color: context.appColors.text.yellow.primary,
                    fontFamily: AppTokenFontFamilies.serif,
                  ),
                  textAlign: TextAlign.center,
                ),
                8.verticalSpace,
                Text(
                  priceDisplay,
                  key: priceKey,
                  style: context.textTheme.body.text1.semibold.copyWith(
                    color: context.appColors.text.base.white.withValues(
                      alpha: 0.8,
                    ),
                    fontFamily: AppTokenFontFamilies.serif,
                  ),
                ),
                8.verticalSpace,
                Text(
                  planType.billingCycle(l10n),
                  style: context.textTheme.body.compact.copyWith(
                    color: context.appColors.text.base.white.withValues(
                      alpha: 0.8,
                    ),
                    fontFamily: AppTokenFontFamilies.serif,
                  ),
                ),
                if (savingsLabel != null) ...[
                  8.verticalSpace,
                  Text(
                    savingsLabel!,
                    key: savingsKey,
                    style: context.textTheme.body.compact.copyWith(
                      color: context.appColors.text.yellow.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isActive)
            Positioned(
              top: -8.r,
              right: -8.r,
              child: Assets.icons.activeBadge.svg(width: 22.r, height: 22.r),
            ),
        ],
      ),
    );
  }
}

class PlanCardSkeleton extends StatelessWidget {
  const PlanCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmerV2(
      hasBorder: true,
      borderColor: context.appColors.border.faint,
      borderRadius: BorderRadius.circular(context.radius.small),
      child: Container(
        height: 116.h,
        decoration: BoxDecoration(
          color: context.appColors.bg.unactive.withValues(alpha: 0.08),
          border: Border.all(color: context.appColors.border.faint),
          borderRadius: BorderRadius.circular(context.radius.small),
        ),
      ),
    );
  }
}
