import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_chip_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// A pill-shaped filter chip matching Figma's `Chip` (default/select) component.
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.selected,
    this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderRadius = BorderRadius.circular(AppRadius.xxs);
    final background = selected
        ? colors.chip.selectedBackground.withValues(alpha: 0.15)
        : colors.chip.defaultBackground.withValues(alpha: 0.1);
    final textColor = selected
        ? colors.chip.selectedText
        : colors.text.onPrimary;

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
