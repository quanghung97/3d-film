import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_astrology_mode.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Per-[AppAstrologyMode] asset selection (background art, full-bleed
/// artwork). Registered as a [ThemeExtension] alongside `AppColors` so
/// screens resolve mode-specific assets via [AppThemeAssetsContext] instead
/// of threading [AppAstrologyMode] through every widget.
@immutable
final class AppThemeAssets extends ThemeExtension<AppThemeAssets> {
  const AppThemeAssets({
    required this.mode,
    required this.backgroundImage,
    required this.rectificationIntroIllustration,
  });

  /// Selects the assets for [mode].
  ///
  /// Both modes share every colour and typography token — the Figma columns
  /// bind an identical variable set and differ only in this full-bleed
  /// artwork — so the mode switch resolves assets and, where the two columns
  /// genuinely name different things, [mode] itself.
  factory AppThemeAssets.forMode(AppAstrologyMode mode) => switch (mode) {
    AppAstrologyMode.western => AppThemeAssets(
      mode: mode,
      backgroundImage: Assets.images.imageOnboardingBackground,
      rectificationIntroIllustration:
          Assets.images.imageRectificationIntroWestern,
    ),
    AppAstrologyMode.vedic => AppThemeAssets(
      mode: mode,
      backgroundImage: Assets.images.imageOnboardingBackground,
      rectificationIntroIllustration:
          Assets.images.imageRectificationIntroVedic,
    ),
  };

  /// The active mode, for the rare screen whose *copy* (not just artwork)
  /// differs between the two Figma columns.
  final AppAstrologyMode mode;

  /// Full-bleed background used by `AppScaffold` and `HomeScaffold`.
  final AssetGenImage backgroundImage;

  /// Rectification intro screen (E1) illustration (Figma `297:1289` western,
  /// `676:10062` vedic).
  final AssetGenImage rectificationIntroIllustration;

  @override
  AppThemeAssets copyWith({
    AppAstrologyMode? mode,
    AssetGenImage? backgroundImage,
    AssetGenImage? rectificationIntroIllustration,
  }) => AppThemeAssets(
    mode: mode ?? this.mode,
    backgroundImage: backgroundImage ?? this.backgroundImage,
    rectificationIntroIllustration:
        rectificationIntroIllustration ?? this.rectificationIntroIllustration,
  );

  @override
  AppThemeAssets lerp(AppThemeAssets? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppThemeAssetsContext on BuildContext {
  AppThemeAssets get appThemeAssets =>
      Theme.of(this).extension<AppThemeAssets>()!;
}
