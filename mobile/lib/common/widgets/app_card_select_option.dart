import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_card_select_option_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// A radio-style option row (Figma `Card-select-2`).
///
/// Shares [AppChip]'s selected/unselected color formula, but is a full-width
/// row with a circular indicator rather than a pill — and unlike the chip it
/// keeps a faint border in the unselected state.
///
/// [unselectedBackground] and [labelColor] let a caller on a dark surface
/// (rectification screening, Figma `2174:24895`) override the two values that
/// assume a light dialog card underneath. Everything else is shared.
class AppCardSelectOption extends StatelessWidget {
  const AppCardSelectOption({
    required this.label,
    required this.selected,
    this.showTrailingIcon = false,
    this.unselectedBackground,
    this.labelColor,
    this.onTap,
    super.key,
  });

  final String label;
  final bool selected;

  /// Figma gates the trailing glyph behind a per-instance boolean.
  final bool showTrailingIcon;

  /// Fill while unselected. Defaults to the light-sheet tint.
  final Color? unselectedBackground;

  /// Label colour in both states. Defaults to the light-sheet dark blue.
  final Color? labelColor;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderRadius = BorderRadius.circular(AppRadius.xxs);

    return Semantics(
      selected: selected,
      button: onTap != null,
      child: GestureDetector(
        key: AppCardSelectOptionKey.option,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected
                ? colors.chip.selectedBackground.withValues(alpha: 0.15)
                : unselectedBackground ??
                      colors.chip.defaultBackground.withValues(alpha: 0.1),
            border: Border.all(
              color: selected ? colors.border.strong : colors.border.faint,
            ),
            borderRadius: borderRadius,
          ),
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                _SelectionIndicator(selected: selected),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    key: AppCardSelectOptionKey.label,
                    style: AppTypography.of(context).body.compact.medium
                        .copyWith(color: labelColor ?? colors.text.onPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showTrailingIcon) ...[
                  SizedBox(width: AppSpacing.sm),
                  Assets.icons.iconClock.svg(
                    key: AppCardSelectOptionKey.trailingIcon,
                    width: 16.r,
                    height: 16.r,
                    colorFilter: ColorFilter.mode(
                      selected ? colors.border.strong : colors.icon.secondary,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 16dp circle; selected adds an 8dp filled centre.
class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = selected ? colors.border.strong : colors.icon.secondary;
    return Container(
      key: AppCardSelectOptionKey.indicator,
      width: 16.r,
      height: 16.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: tint, width: selected ? 1.6 : 1.5),
      ),
      child: selected
          ? Container(
              width: 8.r,
              height: 8.r,
              decoration: BoxDecoration(shape: BoxShape.circle, color: tint),
            )
          : null,
    );
  }
}
