import 'package:flutter/material.dart';

/// Brand gradients with no exported Figma variable binding (hard-coded in the
/// design file itself), so they live here as literals rather than in
/// [AppColors]'s token-backed categories.
abstract final class AppGradients {
  /// Artwork's bottom fade, Figma `2740:26026` (145px on a 504px image).
  static const onboardingArtworkFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x000A0A0A), Color(0xFF0A0A0A)],
  );

  /// Button/checkbox border (and checkbox "on" fill) gradient. #A5734A #E0B177
  static const primaryBorder = LinearGradient(
    colors: [Color(0xFFA5734A), Color(0xFFE0B177)],
  );

  static const cardBackground = LinearGradient(
    begin: .topCenter,
    end: .bottomCenter,
    colors: [Color(0xFFF5E9D6), Color(0xFFF7DEB6)],
  );

  /// Selected card-select background.
  static const warmCardBackground = LinearGradient(
    colors: [Color(0xFFFFF7E0), Color(0xFFF5E9D6)],
  );

  /// Unselected card-select border, and the life-map CTA card border.
  static const subtleCardBorder = LinearGradient(
    colors: [Color(0xFFEFE1BB), Color(0xFFEDD4AE)],
  );

  /// Ask composer send surface, Figma fill style 105:3585.
  static const conversationGuideSend = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xFFEFE1BB), Color(0xFFEDD4AE)],
  );

  /// Gold-to-white accent for life-cycle borders and progress.
  static const lifeCycleGoldWhite = LinearGradient(
    colors: [Color(0xFFE0B177), Color(0xFFFFF7E0)],
  );

  /// Life-cycle card fill: CSS 0deg, #363636 at 7.49% to #161616.
  static const lifeCycleBackground = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xFF363636), Color(0xFF161616)],
    stops: [0.0749, 1.0],
  );

  /// Figma Gradient 4, the metallic text of the life-cycle action (2449:18391).
  static const lifeCycleActionText = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      Color(0xFFAC8746),
      Color(0xFFCCAB5D),
      Color(0xFFFFFCC6),
      Color(0xFFF7DE92),
      Color(0xFFCCAB5D),
      Color(0xFFA37E40),
      Color(0xFF704D23),
    ],
    stops: [0, .15, .32, .51, .64, .85, 1],
  );

  /// Life-map / rectification CTA card fill.
  static const ctaCardBackground = LinearGradient(
    colors: [Color(0xFF101524), Color(0xFF1A2540)],
  );

  /// Rectification swap-deck row fill, running top to bottom (Figma
  /// `2174:24839` `selectable-time`). Shared by both the selected and
  /// unselected states, which differ only in stroke and text colour.
  static const selectableRowBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF363636), Color(0xFF161616)],
  );

  /// Calendar frame's unbound sky fill, Figma `2174:26629`.
  static const calendarSky = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0F0B30), Color(0xFF5585CA)],
  );

  /// Bottom navigation bar backdrop, running bottom (black) to top.
  static const navBackground = LinearGradient(
    colors: [Color(0xFF323232), Color(0xFF000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
