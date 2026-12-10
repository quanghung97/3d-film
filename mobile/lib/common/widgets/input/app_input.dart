import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/input/app_input_tone.dart';
import 'package:astara/common/widgets/input/app_input_type.dart';
import 'package:astara/common/widgets/input/widgets/app_input_counter.dart';
import 'package:astara/common/widgets/keys/app_input_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';

export 'app_input_tone.dart';
export 'app_input_type.dart';

/// A form field matching Figma's `input` component set.
///
/// Figma renders **no border in any state** — default and focused share one
/// fill and differ only in text color, and disabled swaps the fill. The state
/// is therefore derived from [enabled] and focus rather than passed in.
///
/// [tone] selects the surface the field is drawn for. The default
/// [AppInputTone.light] keeps the dark-on-light treatment every existing
/// caller was built against; [AppInputTone.dark] is the rectification
/// screening note's variant (Figma `2174:24902`), which sits directly on the
/// app background.
class AppInput extends StatefulWidget {
  const AppInput({
    this.type = AppInputType.text,
    this.tone = AppInputTone.light,
    this.controller,
    this.initialValue,
    this.placeholder,
    this.onChanged,
    this.onDarkSurface = false,
    this.enabled = true,
    this.maxLength,
    this.fieldKey,
    this.counterKey,
    this.readOnly = false,
    this.onTap,
    super.key,
  });

  final AppInputType type;

  /// The surface this field is drawn for. See the class doc.
  final AppInputTone tone;

  final TextEditingController? controller;
  final String? initialValue;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool onDarkSurface;

  /// Optional key for the inner text field when a feature needs to target it.
  final Key? fieldKey;

  /// Character budget shown by the counter. Only rendered for
  /// [AppInputType.textarea], matching Figma.
  final int? maxLength;

  /// Optional key for the rendered counter text when a feature mounts more
  /// than one textarea at once (each [AppInputCounter] otherwise shares one
  /// static key).
  final Key? counterKey;

  /// Whether the field refuses text entry while still looking and behaving
  /// like one. Pair it with [onTap] for a field whose value comes from a
  /// picker instead of the keyboard.
  final bool readOnly;

  /// Called when the field is tapped.
  final VoidCallback? onTap;

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  TextEditingController? _ownedController;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  @override
  void didUpdateWidget(covariant AppInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null &&
        widget.initialValue != oldWidget.initialValue &&
        _ownedController != null) {
      _ownedController!.value = TextEditingValue(
        text: widget.initialValue ?? '',
        selection: TextSelection.collapsed(
          offset: (widget.initialValue ?? '').length,
        ),
      );
    }
  }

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
    final tone = widget.onDarkSurface ? AppInputTone.dark : widget.tone;
    final textStyle =
        (widget.type.isMultiline
                ? typography.label.small
                : widget.onDarkSurface
                ? typography.body.text4Intrinsic
                : typography.body.compact)
            .copyWith(
              color: widget.enabled
                  ? tone.textColor(colors)
                  : colors.text.placeholder,
            );
    final trailing = widget.type.trailingAsset;

    final field = TextField(
      key: widget.fieldKey ?? AppInputKey.field,
      controller: _controller,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      onChanged: widget.onChanged,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      maxLines: widget.type.isMultiline ? 5 : 1,
      minLines: widget.type.isMultiline ? 5 : 1,
      inputFormatters: widget.maxLength == null
          ? null
          : [LengthLimitingTextInputFormatter(widget.maxLength)],
      style: textStyle,
      decoration: InputDecoration(
        isDense: widget.onDarkSurface,
        hintText: widget.placeholder,
        hintStyle: textStyle.copyWith(color: tone.placeholderColor(colors)),
        filled: true,
        fillColor: widget.enabled
            ? (widget.onDarkSurface
                  ? Colors.transparent
                  : tone.fillColor(colors))
            : colors.input.disabledBackground,
        contentPadding: EdgeInsets.all(
          widget.type.isMultiline
              ? AppSpacing.md
              : widget.onDarkSurface
              ? context.h(14)
              : 14.r,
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
        AppInputCounter(
          controller: _controller,
          maxLength: widget.maxLength!,
          textKey: widget.counterKey,
          color: tone.counterColor(colors),
        ),
      ],
    );
  }

  InputBorder get _border => widget.onDarkSurface
      ? UnderlineInputBorder(
          borderSide: BorderSide(color: context.appColors.border.onOverlay),
        )
      : OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          borderSide: BorderSide.none,
        );
}
