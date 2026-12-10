import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/button/app_button_size.dart';
import 'package:astara/common/widgets/button/app_button_variant.dart';
import 'package:astara/common/widgets/button/widgets/app_button_gradient_border.dart';
import 'package:astara/common/widgets/keys/app_button_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';

export 'app_button_size.dart';
export 'app_button_variant.dart';

/// A reusable label button rendering one of the [AppButtonVariant] looks.
///
/// Non-text-only variants receive horizontal padding from [AppButtonSize].
///
/// The button is disabled when [enabled] is `false` or [onPressed] is `null`.
/// Disabled state preserves the active visual treatment at 50% opacity.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.onPressed,
    this.label,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.m,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.textColor,
    this.buttonKey,
    this.wrapLabel = false,
    super.key,
  });

  final String? label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;

  /// Overrides the default text color defined by [variant].
  final Color? textColor;

  /// Optional key for the inner actionable control.
  final Key? buttonKey;

  /// Allows long localized actions to wrap and grow beyond the preset height.
  final bool wrapLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEnabled = enabled && onPressed != null;

    final radius = switch (variant) {
      AppButtonVariant.glassSecondary => AppRadius.full,
      AppButtonVariant.tertiary => AppRadius.xs,
      _ => AppRadius.xxs,
    };

    final borderRadius = BorderRadius.circular(radius);

    final defaultTextColor = switch (variant) {
      AppButtonVariant.primary => colors.text.onPrimary,

      AppButtonVariant.outline ||
      AppButtonVariant.glassSecondary ||
      AppButtonVariant.secondary => colors.text.onOverlay,

      AppButtonVariant.tertiary => colors.text.muted,

      AppButtonVariant.link => colors.text.accent,
    };

    final resolvedTextColor = textColor ?? defaultTextColor;

    final fill = switch (variant) {
      AppButtonVariant.primary => colors.action.primary,

      AppButtonVariant.glassSecondary =>
        AppColors.onboardingSecondaryActionFill,

      AppButtonVariant.tertiary => colors.action.secondaryTint.withValues(
        alpha: 0.1,
      ),

      AppButtonVariant.outline ||
      AppButtonVariant.secondary ||
      AppButtonVariant.link => Colors.transparent,
    };

    final overlayColor = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.pressed)) {
        return switch (variant) {
          AppButtonVariant.primary => colors.action.pressed,

          // Outline must stay transparent. Only show the standard
          // interaction overlay rather than replacing its background.
          AppButtonVariant.outline => colors.action.secondaryTint.withValues(
            alpha: 0.08,
          ),

          AppButtonVariant.secondary || AppButtonVariant.glassSecondary =>
            Colors.white.withValues(alpha: 0.06),

          AppButtonVariant.tertiary => colors.action.secondaryTint.withValues(
            alpha: 0.08,
          ),

          AppButtonVariant.link => colors.action.secondaryTint.withValues(
            alpha: 0.05,
          ),
        };
      }

      return Colors.transparent;
    });

    final body = context.textTheme.body;
    final textStyle = (switch (variant) {
      AppButtonVariant.primary => body.compact.medium,
      AppButtonVariant.glassSecondary => body.text3Intrinsic,
      _ => body.compact.regular,
    }).copyWith(color: resolvedTextColor, fontSize: size.fontSize.sp);
    final height = variant == AppButtonVariant.glassSecondary
        ? context.h(size.height)
        : size.height.r;

    final horizontalPadding = variant == AppButtonVariant.link
        ? 0.0
        : size.horizontalPadding.r;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          leading!,
          if (label != null) SizedBox(width: AppSpacing.sm),
        ],
        if (label != null)
          Flexible(
            child: Text(
              label ?? '',
              key: AppButtonKey.label,
              style: textStyle,
              textAlign: TextAlign.center,
              maxLines: wrapLabel ? null : 1,
              overflow: wrapLabel ? TextOverflow.clip : TextOverflow.ellipsis,
            ),
          ),
        if (trailing != null) ...[
          if (label != null || leading != null) SizedBox(width: AppSpacing.sm),
          trailing!,
        ],
      ],
    );

    Widget surface = Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        key: buttonKey ?? AppButtonKey.button,
        onTap: isEnabled ? onPressed : null,
        borderRadius: borderRadius,
        overlayColor: overlayColor,
        child: Ink(
          decoration: BoxDecoration(color: fill, borderRadius: borderRadius),
          child: Padding(
            key: AppButtonKey.contentPadding,
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: wrapLabel ? AppSpacing.sm : 0,
            ),
            child: wrapLabel
                ? Center(heightFactor: 1, child: content)
                : Center(child: content),
          ),
        ),
      ),
    );

    surface = switch (variant) {
      AppButtonVariant.primary => AppButtonGradientBorder(
        borderRadius: borderRadius,
        showShadow: true,
        child: surface,
      ),

      AppButtonVariant.outline => AppButtonGradientBorder(
        borderRadius: borderRadius,
        child: surface,
      ),

      AppButtonVariant.secondary => DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          borderRadius: borderRadius,
        ),
        child: surface,
      ),

      AppButtonVariant.glassSecondary => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: const Color(0x59000000),
              blurRadius: context.r(18),
              offset: Offset(0, context.h(6)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: context.r(12),
              sigmaY: context.r(12),
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x29FFFFFF)),
                borderRadius: borderRadius,
              ),
              child: surface,
            ),
          ),
        ),
      ),

      AppButtonVariant.tertiary || AppButtonVariant.link => surface,
    };

    return Opacity(
      opacity: isEnabled ? 1 : 0.5,
      child: wrapLabel
          ? ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: surface,
            )
          : SizedBox(height: height, child: surface),
    );
  }
}
