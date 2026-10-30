import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/common/widgets/card_select/widgets/app_card_select_pro_badge.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_gradients.dart';
import 'package:astara/core/theme/app_typography.dart';

/// A single selectable interpretation voice styled by the Figma card variants.
class OnboardingReadingVoiceCard extends StatelessWidget {
  const OnboardingReadingVoiceCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    this.pro = false,
    this.locked = false,
    this.lockKey,
    this.titleKey,
    this.descriptionKey,
    this.selectionIndicatorKey,
    super.key,
  });

  final bool pro;
  final bool locked;
  final Key? lockKey;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  final Key? titleKey;
  final Key? descriptionKey;
  final Key? selectionIndicatorKey;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final borderRadius = BorderRadius.circular(2.r);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: title,
      onTap: onTap,
      child: SizedBox(
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: GestureDetector(
            onTap: onTap,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 3.h),
                    child: AppCardBg(isActive: selected),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 20.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    key: titleKey,
                                    style: typography
                                        .body
                                        .text3Intrinsic
                                        .semibold
                                        .copyWith(
                                          color: selected
                                              ? colors.text.onPrimary
                                              : colors.text.onOverlaySecondary,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (pro) ...[
                                  SizedBox(width: AppSpacing.sm),
                                  AppCardSelectProBadge(selected: selected),
                                ],
                              ],
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              description,
                              key: descriptionKey,
                              style: typography.body.text4Intrinsic.copyWith(
                                color: selected
                                    ? colors.text.muted
                                    : colors.text.onOverlaySecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (locked) ...[
                        SizedBox(width: AppSpacing.sm),
                        KeyedSubtree(
                          key: lockKey,
                          child: Assets.images.imageCardSelectLock.image(
                            width: 22.r,
                            height: 32.r,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ] else if (selected)
                        Container(
                          key: selectionIndicatorKey,
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppGradients.primaryBorder,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
