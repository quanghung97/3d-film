import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Visual variants for [AppButton].
enum AppButtonVariant {
  /// Primary action: solid fill.
  primary,

  /// Secondary action: transparent fill with a border.
  outline,

  /// Low-emphasis action: borderless, text-only (ghost).
  tertiary,
}

/// Size presets for [AppButton], scaling height and label size.
enum AppButtonSize {
  /// Small: 40dp tall.
  s,

  /// Medium (default): 48dp tall.
  m,

  /// Large: 56dp tall.
  l,
}

extension on AppButtonSize {
  double get height => switch (this) {
    AppButtonSize.s => 40,
    AppButtonSize.m => 48,
    AppButtonSize.l => 56,
  };

  double get fontSize => switch (this) {
    AppButtonSize.s => 14,
    AppButtonSize.m => 16,
    AppButtonSize.l => 18,
  };
}

/// A reusable label button rendering one of the [AppButtonVariant] looks.
///
/// The button is disabled when [enabled] is `false` or [onPressed] is `null`;
/// a disabled button is dimmed and ignores taps.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.m,
    this.leading,
    this.trailing,
    this.enabled = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && onPressed != null;
    final colors = context.appColors;
    final labelColor = !isEnabled
        ? colors.text.primary.withValues(alpha: 0.38)
        : switch (variant) {
            AppButtonVariant.primary => context.appColors.text.onPrimary,
            AppButtonVariant.outline ||
            AppButtonVariant.tertiary => colors.action.link,
          };
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, SizedBox(width: AppSpacing.sm)],
        Flexible(
          child: Text(
            label,
            style: AppTypography.of(context).body.emphasis.copyWith(
              color: labelColor,
              fontSize: size.fontSize.sp,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) ...[SizedBox(width: AppSpacing.sm), trailing!],
      ],
    );

    return SizedBox(
      height: size.height.r,
      child: switch (variant) {
        AppButtonVariant.primary => FilledButton(
          onPressed: isEnabled ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: context.appColors.action.primary,
            foregroundColor: labelColor,
            disabledBackgroundColor: colors.text.primary.withValues(
              alpha: 0.12,
            ),
            disabledForegroundColor: labelColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          child: content,
        ),
        AppButtonVariant.outline => OutlinedButton(
          onPressed: isEnabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: labelColor,
            disabledForegroundColor: labelColor,
            side: BorderSide(
              color: isEnabled ? colors.action.link : colors.border.subtle,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          child: content,
        ),
        AppButtonVariant.tertiary => TextButton(
          onPressed: isEnabled ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: labelColor,
            disabledForegroundColor: labelColor,
          ),
          child: content,
        ),
      },
    );
  }
}
