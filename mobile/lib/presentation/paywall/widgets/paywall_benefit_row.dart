import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_text_styles.dart';

/// One benefit line on the Paywall screen: a check icon, title, and
/// short description.
class PaywallBenefitRow extends StatelessWidget {
  const PaywallBenefitRow({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.check_circle, color: AppColors.primary, size: 20.r),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.bodyLargeBold),
              Text(description, style: AppTextStyles.bodyMediumMuted),
            ],
          ),
        ),
      ],
    );
  }
}
