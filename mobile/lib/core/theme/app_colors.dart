import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/generated/app_colors.g.dart' as generated;

/// Application semantics. Only this layer knows the exported Figma names.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.text,
    required this.surface,
    required this.border,
    required this.action,
    required this.status,
  });

  factory AppColors.fromTokens(
    generated.AppColors tokens,
    ColorScheme scheme,
  ) => AppColors(
    text: AppTextColors(
      primary: scheme.onSurface,
      secondary: scheme.onSurfaceVariant,
      onPrimary: tokens.text.txDarkbluePrimary,
      onOverlay: tokens.text.txBaseWhite,
    ),
    surface: AppSurfaceColors(
      background: scheme.surface,
      card: scheme.surfaceContainerLow,
      overlay: tokens.card.cardDarkblue,
    ),
    border: AppBorderColors(
      subtle: scheme.outlineVariant,
      strong: tokens.stroke.strokeColor,
    ),
    action: AppActionColors(
      primary: tokens.button.btPrimary,
      link: scheme.primary,
    ),
    status: AppStatusColors(
      error: tokens.semanticColor.semanticRed,
      success: const Color(0xFF51CF66),
      warning: const Color(0xFFF7A440),
      info: const Color(0xFF4DABF7),
    ),
  );

  final AppTextColors text;
  final AppSurfaceColors surface;
  final AppBorderColors border;
  final AppActionColors action;
  final AppStatusColors status;

  @override
  AppColors copyWith({
    AppTextColors? text,
    AppSurfaceColors? surface,
    AppBorderColors? border,
    AppActionColors? action,
    AppStatusColors? status,
  }) => AppColors(
    text: text ?? this.text,
    surface: surface ?? this.surface,
    border: border ?? this.border,
    action: action ?? this.action,
    status: status ?? this.status,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      text: text.lerp(other.text, t),
      surface: surface.lerp(other.surface, t),
      border: border.lerp(other.border, t),
      action: action.lerp(other.action, t),
      status: status.lerp(other.status, t),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

@immutable
final class AppTextColors {
  const AppTextColors({
    required this.primary,
    required this.secondary,
    required this.onPrimary,
    required this.onOverlay,
  });

  final Color primary;
  final Color secondary;
  final Color onPrimary;
  final Color onOverlay;

  AppTextColors copyWith({
    Color? primary,
    Color? secondary,
    Color? onPrimary,
    Color? onOverlay,
  }) => AppTextColors(
    primary: primary ?? this.primary,
    secondary: secondary ?? this.secondary,
    onPrimary: onPrimary ?? this.onPrimary,
    onOverlay: onOverlay ?? this.onOverlay,
  );

  AppTextColors lerp(AppTextColors other, double t) => AppTextColors(
    primary: Color.lerp(primary, other.primary, t)!,
    secondary: Color.lerp(secondary, other.secondary, t)!,
    onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
    onOverlay: Color.lerp(onOverlay, other.onOverlay, t)!,
  );
}

@immutable
final class AppSurfaceColors {
  const AppSurfaceColors({
    required this.background,
    required this.card,
    required this.overlay,
  });

  final Color background;
  final Color card;
  final Color overlay;

  AppSurfaceColors copyWith({Color? background, Color? card, Color? overlay}) =>
      AppSurfaceColors(
        background: background ?? this.background,
        card: card ?? this.card,
        overlay: overlay ?? this.overlay,
      );

  AppSurfaceColors lerp(AppSurfaceColors other, double t) => AppSurfaceColors(
    background: Color.lerp(background, other.background, t)!,
    card: Color.lerp(card, other.card, t)!,
    overlay: Color.lerp(overlay, other.overlay, t)!,
  );
}

@immutable
final class AppBorderColors {
  const AppBorderColors({required this.subtle, required this.strong});

  final Color subtle;
  final Color strong;

  AppBorderColors copyWith({Color? subtle, Color? strong}) => AppBorderColors(
    subtle: subtle ?? this.subtle,
    strong: strong ?? this.strong,
  );

  AppBorderColors lerp(AppBorderColors other, double t) => AppBorderColors(
    subtle: Color.lerp(subtle, other.subtle, t)!,
    strong: Color.lerp(strong, other.strong, t)!,
  );
}

@immutable
final class AppActionColors {
  const AppActionColors({required this.primary, required this.link});

  final Color primary;
  final Color link;

  AppActionColors copyWith({Color? primary, Color? link}) => AppActionColors(
    primary: primary ?? this.primary,
    link: link ?? this.link,
  );

  AppActionColors lerp(AppActionColors other, double t) => AppActionColors(
    primary: Color.lerp(primary, other.primary, t)!,
    link: Color.lerp(link, other.link, t)!,
  );
}

/// Success, warning and info keep the app's existing values until exported tokens exist.
@immutable
final class AppStatusColors {
  const AppStatusColors({
    required this.error,
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color error;
  final Color success;
  final Color warning;
  final Color info;

  AppStatusColors copyWith({
    Color? error,
    Color? success,
    Color? warning,
    Color? info,
  }) => AppStatusColors(
    error: error ?? this.error,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    info: info ?? this.info,
  );

  AppStatusColors lerp(AppStatusColors other, double t) => AppStatusColors(
    error: Color.lerp(error, other.error, t)!,
    success: Color.lerp(success, other.success, t)!,
    warning: Color.lerp(warning, other.warning, t)!,
    info: Color.lerp(info, other.info, t)!,
  );
}
