import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_button_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Visual variants for [AppButton], matching Figma's `Property 1` values.
enum AppButtonVariant {
  /// Primary action: solid fill, brand gradient border.
  primary,

  /// Secondary action: transparent fill, brand gradient border.
  outline,

  /// Alternative low-contrast action: transparent fill, subtle border.
  secondary,

  /// Low-emphasis action: tinted fill, no border.
  tertiary,

  /// Text-only accent action, no fill or border.
  link,
}

/// Size presets for [AppButton], scaling height and label size.
enum AppButtonSize {
  /// Small: 36dp tall.
  s,

  /// Medium (default): 48dp tall.
  m,

  /// Large: 52dp tall.
  l,
}

extension on AppButtonSize {
  double get height => switch (this) {
    AppButtonSize.s => 36,
    AppButtonSize.m => 48,
    AppButtonSize.l => 52,
  };

  double get fontSize => switch (this) {
    AppButtonSize.s => 14,
    AppButtonSize.m => 16,
    AppButtonSize.l => 16,
  };
}

/// A reusable label button rendering one of the [AppButtonVariant] looks.
///
/// The button is disabled when [enabled] is `false` or [onPressed] is `null`;
/// a disabled button keeps its normal colors but is wrapped at half opacity
/// and ignores taps (matches Figma's `State=Disable` nodes, which reuse the
/// `Active` fills/text with a node-level `opacity: 0.5`).
class AppButton extends StatefulWidget {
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
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.enabled && widget.onPressed != null;
    final colors = context.appColors;
    final radius = widget.variant == AppButtonVariant.tertiary
        ? AppRadius.xs
        : AppRadius.xxs;
    final borderRadius = BorderRadius.circular(radius);

    final textColor = switch (widget.variant) {
      AppButtonVariant.primary => colors.text.onPrimary,
      AppButtonVariant.outline ||
      AppButtonVariant.secondary => colors.text.onOverlay,
      AppButtonVariant.tertiary => colors.text.muted,
      AppButtonVariant.link => colors.text.accent,
    };

    final fill = switch (widget.variant) {
      AppButtonVariant.primary =>
        _pressed ? colors.action.pressed : colors.action.primary,
      AppButtonVariant.tertiary => colors.action.secondaryTint.withValues(
        alpha: 0.1,
      ),
      AppButtonVariant.outline ||
      AppButtonVariant.secondary ||
      AppButtonVariant.link => Colors.transparent,
    };

    final textStyle =
        (widget.variant == AppButtonVariant.primary
                ? AppTypography.of(context).body.compact.medium
                : AppTypography.of(context).body.compact.regular)
            .copyWith(color: textColor, fontSize: widget.size.fontSize.sp);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leading != null) ...[
          widget.leading!,
          SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            key: AppButtonKey.label,
            style: textStyle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (widget.trailing != null) ...[
          SizedBox(width: AppSpacing.sm),
          widget.trailing!,
        ],
      ],
    );

    Widget surface = Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        key: AppButtonKey.button,
        onTap: isEnabled ? widget.onPressed : null,
        onHighlightChanged: (value) => setState(() => _pressed = value),
        borderRadius: borderRadius,
        child: Ink(
          decoration: BoxDecoration(color: fill, borderRadius: borderRadius),
          child: Center(child: content),
        ),
      ),
    );

    surface = switch (widget.variant) {
      AppButtonVariant.primary => _GradientBorder(
        borderRadius: borderRadius,
        child: surface,
      ),
      AppButtonVariant.outline => _GradientBorder(
        borderRadius: borderRadius,
        solidColor: _pressed ? colors.border.secondary : null,
        child: surface,
      ),
      AppButtonVariant.secondary => DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          borderRadius: borderRadius,
        ),
        child: surface,
      ),
      AppButtonVariant.tertiary || AppButtonVariant.link => surface,
    };

    return Opacity(
      opacity: isEnabled ? 1 : 0.5,
      child: SizedBox(height: widget.size.height.r, child: surface),
    );
  }
}

/// Draws [AppGradients.primaryBorder] (or a resolved [solidColor] override,
/// e.g. a pressed-state border) around [child] via an inset-padding trick,
/// since [BorderSide] does not support gradients.
class _GradientBorder extends StatelessWidget {
  const _GradientBorder({
    required this.borderRadius,
    required this.child,
    this.solidColor,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final Color? solidColor;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: solidColor == null ? AppGradients.primaryBorder : null,
      color: solidColor,
      borderRadius: borderRadius,
    ),
    padding: EdgeInsets.all(1.5.r),
    child: child,
  );
}
