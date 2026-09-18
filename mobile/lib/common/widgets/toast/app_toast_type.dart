import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Semantic style for [AppToast] — selects the accent color and glyph.
enum AppToastType { success, error, warning, info }

extension AppToastTypeX on AppToastType {
  /// The variant's accent, driving the glyph tint, border and glow.
  ///
  /// These four hues are hard-coded in the Figma component itself (no bound
  /// variable), so they live here as literals rather than in `AppColors`.
  Color get accentColor => switch (this) {
    AppToastType.success => const Color(0xFF88A48E),
    AppToastType.error => const Color(0xFFC87A80),
    AppToastType.warning => const Color(0xFFE5A95C),
    AppToastType.info => const Color(0xFF6B8EBF),
  };

  /// The 20x20 stroke glyph exported from this variant's Figma frame.
  SvgGenImage get icon => switch (this) {
    AppToastType.success => Assets.icons.iconToastCheck,
    AppToastType.error => Assets.icons.iconToastX,
    AppToastType.warning => Assets.icons.iconToastAlertTriangle,
    AppToastType.info => Assets.icons.iconToastInfo,
  };
}
