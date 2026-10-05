import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Which surface an [AppInput] is drawn for.
///
/// Figma ships the `input` component against two backgrounds: the light
/// dialog card ([light], `2174:24918`) and the dark app background
/// ([dark], `2174:24902`). Only the fill and the three text colours differ,
/// so this stays one widget with a tone rather than two classes.
enum AppInputTone {
  /// Dark text on the light `bg-input` fill — every pre-rectification caller.
  light,

  /// Light text on the translucent `bg-unactive` fill.
  dark;

  Color fillColor(AppColors colors) => switch (this) {
    AppInputTone.light => colors.input.background,
    AppInputTone.dark => colors.bg.unactive,
  };

  Color textColor(AppColors colors) => switch (this) {
    AppInputTone.light => colors.text.onPrimary,
    AppInputTone.dark => colors.text.base.white,
  };

  Color placeholderColor(AppColors colors) => switch (this) {
    AppInputTone.light => colors.text.placeholder,
    AppInputTone.dark => colors.text.base.whiteSecondary,
  };

  Color counterColor(AppColors colors) => switch (this) {
    AppInputTone.light => colors.text.muted,
    AppInputTone.dark => colors.text.base.whiteSecondary,
  };
}
