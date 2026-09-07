import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/generated/app_theme.g.dart' as generated;
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/generated/app_colors.g.dart' as tokens;
import 'package:lifelight/core/theme/app_typography.dart';

/// Compose Material defaults and typography on top of the generated themes.
/// Getters are evaluated inside ScreenUtilPlusInit at the app root.
abstract final class AppTheme {
  static ThemeData get light => _compose(generated.AppTheme.light);
  static ThemeData get dark => _compose(generated.AppTheme.dark);

  static ThemeData _compose(ThemeData base) {
    final colors = base.extension<tokens.AppColors>()!;
    // The export has no page-surface or general content-text roles. Material
    // supplies brightness-aware defaults; explicit component tokens stay exact.
    final scheme = ColorScheme.fromSeed(
      seedColor: colors.button.btPrimary,
      brightness: base.brightness,
    ).copyWith(error: colors.semanticColor.semanticRed);
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.textTheme
          .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface)
          .merge(AppTypography.textTheme(scheme)),
      extensions: [
        ...base.extensions.values,
        AppColors.fromTokens(colors, scheme),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.button.btPrimary,
          foregroundColor: colors.text.txDarkbluePrimary,
        ),
      ),
    );
  }
}
