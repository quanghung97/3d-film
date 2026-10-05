import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Which surface an [AppTimePicker] is drawn for.
///
/// Figma ships the `Time picker` component against two backgrounds: the
/// light onboarding card ([light]) and the dark rectification screening
/// screen ([dark], `2174:24970`). Only the text and the selected-meridiem
/// fill differ, so this stays one widget with a tone rather than two.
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

  /// The selected meridiem's plate: Figma `736:9818` fills it with the
  /// `#EFE1BB -> #EDD4AE` gradient on [dark], where the light tone keeps the
  /// flat `bg-button-secondary` tint.
  Gradient? selectedPeriodGradient() => switch (this) {
    AppTimePickerTone.light => null,
    AppTimePickerTone.dark => const LinearGradient(
      // Figma's handles run bottom-to-top, so `#EFE1BB` is the lower stop.
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0xFFEFE1BB), Color(0xFFEDD4AE)],
    ),
  };

  /// The selected meridiem's label — dark ink on the cream plate for
  /// [dark] (Figma `736:9819`, `#1C1A14`).
  Color selectedPeriodLabelColor(AppColors colors) => switch (this) {
    AppTimePickerTone.light => colors.text.onPrimary,
    AppTimePickerTone.dark => const Color(0xFF1C1A14),
  };

  /// The unselected meridiem's outlined label (Figma `736:9821`,
  /// `tx-base-white` over a 10%-white stroke).
  Color unselectedPeriodLabelColor(AppColors colors) => switch (this) {
    AppTimePickerTone.light => colors.text.onPrimary,
    AppTimePickerTone.dark => colors.text.base.white,
  };
}
