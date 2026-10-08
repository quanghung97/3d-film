import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Which surface an [AppTimePicker] is drawn for.
///
/// Figma ships the `Time picker` component against two backgrounds: the
/// light onboarding card ([light]) and the dark rectification screening
/// screen ([dark], `2174:24970`). Only the text differs, so this stays
/// one widget with a tone rather than two.
enum AppTimePickerTone {
  /// Dark text on a light card — every pre-rectification caller.
  light,

  /// Light text on the dark app background.
  dark;

  /// The centered wheel value and the `:` separator (Figma
  /// `736:9799`/`736:9823`, both `tx-base-white` on [dark]).
  Color selectedValueColor(AppColors colors) => switch (this) {
    AppTimePickerTone.light => colors.text.onPrimary,
    AppTimePickerTone.dark => colors.text.base.white,
  };

  /// The dimmed neighbours above and below the centered value (Figma
  /// `736:9797`/`736:9800`, `tx-secondary`). Both tones already resolve to
  /// that token; it is named here so the pair reads as one mapping.
  Color unselectedValueColor(AppColors colors) => colors.text.muted;
}
