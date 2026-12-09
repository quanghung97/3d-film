import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';

class OnboardingProfileOptionChip extends StatelessWidget {
  const OnboardingProfileOptionChip({
    required this.label,
    required this.width,
    required this.selected,
    required this.onTap,
    this.wrapLabel = false,
    this.onDarkSurface = false,
    this.labelKey,
    this.optionKey,
    this.semanticsKey,
    super.key,
  });

  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;
  final bool wrapLabel;
  final bool onDarkSurface;
  final Key? labelKey;
  final Key? optionKey;
  final Key? semanticsKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderRadius = BorderRadius.circular((onDarkSurface ? 4 : 2).r);

    return Semantics(
      key: semanticsKey,
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: SizedBox(
        width: wrapLabel ? null : width.w,
        height: wrapLabel ? null : 32.h,
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            key: optionKey,
            onTap: onTap,
            borderRadius: borderRadius,
            child: Ink(
              decoration: BoxDecoration(
                color: onDarkSurface
                    ? (selected
                          ? AppColors.onboardingSelectedFill
                          : colors.bg.unactive.withValues(alpha: 0.1))
                    : (selected
                          ? colors.chip.selectedBackground.withValues(
                              alpha: 0.15,
                            )
                          : colors.chip.defaultBackground.withValues(
                              alpha: 0.1,
                            )),
                border: selected
                    ? Border.all(
                        color: onDarkSurface
                            ? AppColors.onboardingSelectedBorder
                            : colors.border.strong,
                      )
                    : null,
                borderRadius: borderRadius,
              ),
              child: Center(
                widthFactor: wrapLabel ? 1 : null,
                heightFactor: wrapLabel ? 1 : null,
                child: Padding(
                  padding: wrapLabel
                      ? EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h)
                      : EdgeInsets.zero,
                  child: Text(
                    label,
                    key: labelKey,
                    style: onDarkSurface
                        ? context.textTheme.body.text4Intrinsic.copyWith(
                            color: colors.text.onOverlay,
                          )
                        : AppTypography.of(
                            context,
                          ).body.compact.semibold.copyWith(
                            color: selected
                                ? colors.chip.selectedText
                                : colors.text.onPrimary,
                            fontSize: 14.sp,
                          ),
                    textAlign: wrapLabel ? TextAlign.center : null,
                    maxLines: wrapLabel ? null : 1,
                    overflow: wrapLabel
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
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
