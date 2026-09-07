import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Centralized `ThemeData` for the app — the only place a `ColorScheme` or
/// component theme is defined. Screens read `Theme.of(context)` or the
/// `AppColors`/`AppTextStyles` tokens directly; never a per-feature theme.
final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
  scaffoldBackgroundColor: AppColors.background,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.surface,
    foregroundColor: AppColors.textPrimary,
    elevation: 0,
    centerTitle: true,
  ),
);
