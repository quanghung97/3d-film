import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/display/plan_display.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';

class OnboardingPaywallPlanCard extends StatelessWidget {
  const OnboardingPaywallPlanCard({
    required this.product,
    required this.selected,
    required this.onTap,
    this.savings,
    super.key,
  });

  final IapProduct product;
  final bool selected;
  final VoidCallback onTap;
  final String? savings;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.textTheme;
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: 143.h),
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: colors.bg.unactive.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(
                color: selected
                    ? colors.text.yellow.primary
                    : colors.border.faint,
                width: selected ? 1.5.r : 1.r,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.proAstrologer,
                  style: text.body.text3Intrinsic.medium.copyWith(
                    color: selected
                        ? colors.text.yellow.primary
                        : colors.text.base.white,
                  ),
                ),
                2.verticalSpace,
                Text(
                  product.priceDisplay,
                  key: PaywallKey.planPrice(product.productId.wireValue),
                  style: text.body.text1Intrinsic.semibold.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                8.verticalSpace,
                Text(
                  product.productId.billingCycle(l10n),
                  key: PaywallKey.billingCycle(product.productId.wireValue),
                  style: text.body.text5Mono.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                ),
                if (savings != null) ...[
                  8.verticalSpace,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: colors.bg.chipSelected,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      savings!,
                      key: PaywallKey.annualSavings,
                      style: text.body.text5.copyWith(
                        color: colors.text.yellow.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (selected)
            Positioned(
              top: -6.r,
              right: -6.r,
              child: Assets.icons.activeBadge.svg(width: 22.r, height: 22.r),
            ),
        ],
      ),
    );
  }
}
