import 'package:flutter/widgets.dart';

/// Centralized color palette for the app.
///
/// A soft, friendly seed palette — muted saturation instead of neon
/// primaries, so long viewing sessions don't feel harsh. Reference these
/// constants instead of hardcoding `Color(0xFF...)` at call sites. New
/// shades are added here, never inlined.
abstract final class AppColors {
  /// Primary brand color used for CTAs, links, and selection states.
  static const Color primary = Color(0xFF5C7CFA);

  /// Darker primary shade for pressed/hover states.
  static const Color primaryDark = Color(0xFF4263EB);

  /// Light primary tint used for subtle highlight surfaces.
  static const Color primaryLight = Color(0xFFEDF2FF);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  /// Soft near-black used for primary text.
  static const Color textPrimary = Color(0xFF1F2230);

  /// Secondary gray for de-emphasized copy.
  static const Color textSecondary = Color(0xFF6B7280);

  /// Muted gray for placeholder/hint text.
  static const Color textMuted = Color(0xFF9CA3AF);

  /// App background (light surface).
  static const Color background = Color(0xFFF9FAFC);

  /// Card/sheet surface fill.
  static const Color surface = Color(0xFFFFFFFF);

  /// Light gray used for borders and dividers.
  static const Color border = Color(0xFFE8EAF0);

  static const Color error = Color(0xFFF2545B);
  static const Color success = Color(0xFF51CF66);
  static const Color warning = Color(0xFFF7A440);
  static const Color info = Color(0xFF4DABF7);

  /// Dark surface used for toasts and overlays.
  static const Color overlayDark = Color(0xFF23262F);
  static const Color glowColor = Color(0xFF4876B7);

  /// Vertical page background gradient (light top → slightly darker bottom).
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFF1F3FA)],
  );

  /// Loading-spinner sweep gradient. Darker than the old near-white palette
  /// so the ring reads clearly against the app's white/light backgrounds.
  static const progressGradientColors = <Color>[
    Color(0xFFB6C2E8), // 0.00
    Color(0xFFA2B2ED), // 0.25
    Color(0xFF8CA0F2), // 0.50
    Color(0xFF758FF6), // 0.70
    Color(0xFF5C7CFA), // 0.84 - primary
    Color(0xFF4E6EF3), // 0.93
    Color(0xFF4263EB), // 1.00 - primaryDark
  ];
}
