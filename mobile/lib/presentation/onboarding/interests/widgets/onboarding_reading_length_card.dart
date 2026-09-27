import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/card_select/widgets/app_card_select_pro_badge.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Feature-local reading-length card matching the active/deactive Figma frame.
class OnboardingReadingDepthCard extends StatelessWidget {
  const OnboardingReadingDepthCard({
    required this.cardKey,
    required this.lockKey,
    required this.title,
    required this.description,
    required this.selected,
    required this.pro,
    required this.locked,
    required this.onTap,
    this.titleKey,
    this.descriptionKey,
    this.selectionIndicatorKey,
    super.key,
  });

  final Key cardKey;
  final Key lockKey;
  final Key? titleKey;
  final Key? descriptionKey;
  final Key? selectionIndicatorKey;
  final String title;
  final String description;
  final bool selected;
  final bool pro;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final borderRadius = BorderRadius.circular(2.r);
    final titleColor = selected
        ? colors.text.onPrimary
        : colors.text.onOverlaySecondary;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: title,
      onTap: onTap,
      child: SizedBox(
        height: 80.h,
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            key: cardKey,
            onTap: onTap,
            borderRadius: borderRadius,
            child: Semantics(
              selected: selected,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 3.h),
                      child: AppCardBg(isActive: selected),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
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
                                          .copyWith(color: titleColor),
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
      ),
    );
  }
}
