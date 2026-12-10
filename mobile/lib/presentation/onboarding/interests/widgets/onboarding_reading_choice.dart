import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/card_select/widgets/app_card_select_pro_badge.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';

/// Shared choice surface for onboarding reading voice and detail.
class OnboardingReadingChoice extends StatelessWidget {
  const OnboardingReadingChoice({
    required this.title,
    required this.description,
    required this.selected,
    required this.pro,
    required this.locked,
    required this.onTap,
    this.actionKey,
    this.lockKey,
    this.titleKey,
    this.descriptionKey,
    this.selectionIndicatorKey,
    super.key,
  });

  final String title;
  final String description;
  final bool selected;
  final bool pro;
  final bool locked;
  final VoidCallback onTap;
  final Key? actionKey;
  final Key? lockKey;
  final Key? titleKey;
  final Key? descriptionKey;
  final Key? selectionIndicatorKey;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final colors = context.appColors;
    final radius = BorderRadius.circular(4.r);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: title,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          key: actionKey,
          onTap: onTap,
          borderRadius: radius,
          child: Semantics(
            selected: selected,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 68.h),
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
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    key: titleKey,
                                    style: context
                                        .textTheme
                                        .body
                                        .text5Intrinsic128
                                        .semibold
                                        .copyWith(color: colors.text.onOverlay),
                                  ),
                                ),
                                if (pro) ...[
                                  SizedBox(width: 8.w),
                                  AppCardSelectProBadge(selected: selected),
                                ],
                              ],
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              description,
                              key: descriptionKey,
                              style: context.textTheme.body.text5Mono.copyWith(
                                color: colors.text.onOverlaySecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (locked) ...[
                        SizedBox(width: 8.w),
                        KeyedSubtree(
                          key: lockKey,
                          child: Assets.images.imageCardSelectLock.image(
                            width: 22.r,
                            height: 32.r,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ] else if (selected) ...[
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.check,
                          key: selectionIndicatorKey,
                          size: 12.r,
                          color: colors.text.onOverlay,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
