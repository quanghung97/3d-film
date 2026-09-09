import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_input_key.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The field shapes in Figma's `input` component set.
enum AppInputType {
  /// Single-line free text.
  text,

  /// Date entry, with a trailing calendar affordance.
  calendar,

  /// Time entry, with a trailing clock affordance.
  time,

  /// Multi-line entry with a character counter underneath.
  textarea,
}

extension on AppInputType {
  bool get isMultiline => this == AppInputType.textarea;

  /// The trailing glyph, or null for types that have none.
  SvgGenImage? get trailingAsset => switch (this) {
    AppInputType.calendar => Assets.icons.iconCalendar,
    AppInputType.time => Assets.icons.iconClock,
    AppInputType.text || AppInputType.textarea => null,
  };
}

/// A form field matching Figma's `input` component set.
///
/// Figma renders **no border in any state** — default and focused share one
/// fill and differ only in text color, and disabled swaps the fill. The state
/// is therefore derived from [enabled] and focus rather than passed in.
class AppInput extends StatefulWidget {
  const AppInput({
    this.type = AppInputType.text,
    this.controller,
    this.placeholder,
    this.onChanged,
    this.enabled = true,
    this.maxLength,
    super.key,
  });

  final AppInputType type;
  final TextEditingController? controller;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  /// Character budget shown by the counter. Only rendered for
  /// [AppInputType.textarea], matching Figma.
  final int? maxLength;

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  TextEditingController? _ownedController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    // The multi-line field sets its own smaller type scale in Figma.
    final textStyle =
        (widget.type.isMultiline
                ? typography.label.small
                : typography.body.compact)
            .copyWith(
              color: widget.enabled
                  ? colors.text.onPrimary
                  : colors.text.placeholder,
            );
    final trailing = widget.type.trailingAsset;

    final field = TextField(
      key: AppInputKey.field,
      controller: _controller,
      enabled: widget.enabled,
      onChanged: widget.onChanged,
      maxLines: widget.type.isMultiline ? 5 : 1,
      minLines: widget.type.isMultiline ? 5 : 1,
      style: textStyle,
      decoration: InputDecoration(
        hintText: widget.placeholder,
        hintStyle: textStyle.copyWith(color: colors.text.placeholder),
        filled: true,
        fillColor: widget.enabled
            ? colors.input.background
            : colors.input.disabledBackground,
        contentPadding: EdgeInsets.all(
          widget.type.isMultiline ? AppSpacing.md : 14.r,
        ),
        // Figma draws no stroke in any state; a zero-width side keeps the
        // shape and radius without painting an outline.
        enabledBorder: _border,
        focusedBorder: _border,
        disabledBorder: _border,
        border: _border,
        suffixIcon: trailing == null
            ? null
            : Padding(
                padding: EdgeInsets.only(right: 14.r),
                child: trailing.svg(
                  key: AppInputKey.trailingIcon,
                  width: 16.r,
                  height: 16.r,
                  colorFilter: ColorFilter.mode(
                    colors.icon.secondary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
        suffixIconConstraints: BoxConstraints(minWidth: 16.r, minHeight: 16.r),
      ),
    );

    if (!widget.type.isMultiline || widget.maxLength == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        SizedBox(height: AppSpacing.xs),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => Text(
            '${value.text.characters.length}/${widget.maxLength} characters',
            key: AppInputKey.counter,
            textAlign: TextAlign.right,
            style: typography.label.small.copyWith(
              fontFamily: AppTokenFontFamilies.normal,
              color: colors.text.muted,
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder get _border => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.xs),
    borderSide: BorderSide.none,
  );
}
