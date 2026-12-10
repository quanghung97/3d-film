import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';

/// Dark-surface selectable interest for the onboarding interest grid.
class OnboardingInterestChip extends StatelessWidget {
  const OnboardingInterestChip({
    required this.label,
    required this.labelKey,
    required this.selected,
    required this.onTap,
    super.key,
  });
  final String label;
  final Key labelKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radius = BorderRadius.circular(4.r);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.onboardingSelectedFill
                  : colors.bg.unactive.withValues(alpha: .1),
              border: selected
                  ? Border.all(color: AppColors.onboardingSelectedBorder)
                  : null,
              borderRadius: radius,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
              child: Text(
                label,
                key: labelKey,
                style: context.textTheme.body.text4Intrinsic.copyWith(
                  color: colors.text.onOverlay,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
