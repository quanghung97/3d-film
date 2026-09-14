import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';

/// A selectable plan card on the Paywall screen.
class PaywallPlanCard extends StatelessWidget {
  const PaywallPlanCard({
    required this.product,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final IapProduct product;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (product.productId) {
      StoreProductId.monthly => l10n.paywallPlanMonthly,
      StoreProductId.annual => l10n.paywallPlanAnnual,
    };

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.appColors.surface.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected
                ? context.appColors.action.link
                : context.appColors.border.subtle,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected
                  ? context.appColors.action.link
                  : context.appColors.text.secondary,
              size: 22.r,
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    key: PaywallKey.planTitle(product.id),
                    style: AppTypography.of(context).body.emphasis,
                  ),
                  if (product.trialDescription != null)
                    Text(
                      product.trialDescription!,
                      key: PaywallKey.trialDescription(product.id),
                      style: AppTypography.of(context).label.small,
                    ),
                ],
              ),
            ),
            Text(
              product.priceDisplay,
              style: AppTypography.of(context).title.small,
            ),
          ],
        ),
      ),
    );
  }
}
