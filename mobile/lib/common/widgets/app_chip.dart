import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_chip_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// A pill-shaped filter chip matching Figma's `Chip` (default/select) component.
///
/// The three `unselected*`/`selected*` overrides exist because Figma ships
/// this chip against two surfaces: the light dialog card (the defaults) and
/// the dark app background used by rectification screening (Figma
/// `2174:24906` selected / `2174:24907` unselected).
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.selected,
    this.onTap,
    this.unselectedLabelColor,
    this.unselectedBackground,
    this.selectedLabelColor,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  /// Label colour while unselected. Defaults to the dark-blue this chip uses
  /// on light sheets; a caller placing chips on a dark surface passes the
  /// colour that reads there.
  final Color? unselectedLabelColor;

  /// Fill while unselected. Defaults to the light-sheet tint.
  final Color? unselectedBackground;

  /// Label colour while selected. Defaults to the light-sheet brown.
  final Color? selectedLabelColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderRadius = BorderRadius.circular(AppRadius.xxs);
    final background = selected
        ? colors.chip.selectedBackground.withValues(alpha: 0.15)
        : unselectedBackground ??
              colors.chip.defaultBackground.withValues(alpha: 0.1);
    final textColor = selected
        ? selectedLabelColor ?? colors.chip.selectedText
        : unselectedLabelColor ?? colors.text.onPrimary;

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        key: AppChipKey.chip,
        onTap: onTap,
        borderRadius: borderRadius,
        child: Ink(
          height: 32.r,
          padding: EdgeInsets.symmetric(horizontal: 16.r),
          decoration: BoxDecoration(
            color: background,
            borderRadius: borderRadius,
            border: selected ? Border.all(color: colors.border.strong) : null,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              key: AppChipKey.label,
              style: AppTypography.of(context).body.compact.semibold.copyWith(
                color: textColor,
                fontSize: 14.sp,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
