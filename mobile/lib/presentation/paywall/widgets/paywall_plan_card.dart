import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_text_styles.dart';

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
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primary : AppColors.textMuted,
              size: 22.r,
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title, style: AppTextStyles.bodyLargeBold),
                  if (product.trialDescription != null)
                    Text(
                      product.trialDescription!,
                      style: AppTextStyles.bodySmall,
                    ),
                ],
              ),
            ),
            Text(product.priceDisplay, style: AppTextStyles.titleMedium),
          ],
        ),
      ),
    );
  }
}
