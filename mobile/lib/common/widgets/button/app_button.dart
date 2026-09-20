import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button_size.dart';
import 'package:lifelight/common/widgets/button/app_button_variant.dart';
import 'package:lifelight/common/widgets/button/widgets/app_button_gradient_border.dart';
import 'package:lifelight/common/widgets/keys/app_button_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

export 'app_button_size.dart';
export 'app_button_variant.dart';

/// A reusable label button rendering one of the [AppButtonVariant] looks.
/// Non-text-only variants receive horizontal padding from [AppButtonSize].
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
    this.buttonKey,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;

  /// Optional key for the inner actionable control when a feature needs to
  /// target the rendered button rather than the reusable widget shell.
  final Key? buttonKey;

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
    final horizontalPadding = widget.variant == AppButtonVariant.link
        ? 0.0
        : widget.size.horizontalPadding.r;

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
        key: widget.buttonKey ?? AppButtonKey.button,
        onTap: isEnabled ? widget.onPressed : null,
        onHighlightChanged: (value) => setState(() => _pressed = value),
        borderRadius: borderRadius,
        child: Ink(
          decoration: BoxDecoration(color: fill, borderRadius: borderRadius),
          child: Padding(
            key: AppButtonKey.contentPadding,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Center(child: content),
          ),
        ),
      ),
    );

    surface = switch (widget.variant) {
      AppButtonVariant.primary => AppButtonGradientBorder(
        borderRadius: borderRadius,
        child: surface,
      ),
      AppButtonVariant.outline => AppButtonGradientBorder(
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
