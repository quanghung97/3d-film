import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class OnboardingProfileOptionChip extends StatelessWidget {
  const OnboardingProfileOptionChip({
    required this.label,
    required this.width,
    required this.selected,
    required this.onTap,
    this.optionKey,
    this.semanticsKey,
    super.key,
  });

  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;
  final Key? optionKey;
  final Key? semanticsKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderRadius = BorderRadius.circular(2.r);

    return Semantics(
      key: semanticsKey,
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: SizedBox(
        width: width.w,
        height: 32.h,
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            key: optionKey,
            onTap: onTap,
            borderRadius: borderRadius,
            child: Ink(
              decoration: BoxDecoration(
                color: selected
                    ? colors.chip.selectedBackground.withValues(alpha: 0.15)
                    : colors.chip.defaultBackground.withValues(alpha: 0.1),
                border: selected
                    ? Border.all(color: colors.border.strong)
                    : null,
                borderRadius: borderRadius,
              ),
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.of(context).body.compact.semibold
                      .copyWith(
                        color: selected
                            ? colors.chip.selectedText
                            : colors.text.onPrimary,
                        fontSize: 14.sp,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
