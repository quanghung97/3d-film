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
    required this.chip,
    required this.icon,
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
      muted: tokens.text.txSecondary,
      accent: tokens.text.txYellowPrimary,
    ),
    surface: AppSurfaceColors(
      background: scheme.surface,
      card: scheme.surfaceContainerLow,
      overlay: tokens.card.cardDarkblue,
      frame: tokens.background.bgCard2,
      muted: tokens.background.bgUnactive,
    ),
    border: AppBorderColors(
      subtle: scheme.outlineVariant,
      strong: tokens.stroke.strokeColor,
      secondary: tokens.stroke.strokeColor2,
    ),
    action: AppActionColors(
      primary: tokens.button.btPrimary,
      link: scheme.primary,
      pressed: tokens.background.bgButtonPressed,
      secondaryTint: tokens.background.bgButtonSecondary,
    ),
    status: AppStatusColors(
      error: tokens.semanticColor.semanticRed,
      success: const Color(0xFF51CF66),
      warning: const Color(0xFFF7A440),
      info: const Color(0xFF4DABF7),
    ),
    chip: AppChipColors(
      defaultBackground: tokens.background.bgChipDefault,
      selectedBackground: tokens.background.bgChipSelect,
      selectedText: tokens.text.txChipSelect,
    ),
    icon: AppIconColors(secondary: tokens.icon.iconBlue),
  );

  final AppTextColors text;
  final AppSurfaceColors surface;
  final AppBorderColors border;
  final AppActionColors action;
  final AppStatusColors status;
  final AppChipColors chip;
  final AppIconColors icon;

  @override
  AppColors copyWith({
    AppTextColors? text,
    AppSurfaceColors? surface,
    AppBorderColors? border,
    AppActionColors? action,
    AppStatusColors? status,
    AppChipColors? chip,
    AppIconColors? icon,
  }) => AppColors(
    text: text ?? this.text,
    surface: surface ?? this.surface,
    border: border ?? this.border,
    action: action ?? this.action,
    status: status ?? this.status,
    chip: chip ?? this.chip,
    icon: icon ?? this.icon,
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
      chip: chip.lerp(other.chip, t),
      icon: icon.lerp(other.icon, t),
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
    required this.muted,
    required this.accent,
  });

  final Color primary;
  final Color secondary;
  final Color onPrimary;
  final Color onOverlay;
  final Color muted;
  final Color accent;

  AppTextColors copyWith({
    Color? primary,
    Color? secondary,
    Color? onPrimary,
    Color? onOverlay,
    Color? muted,
    Color? accent,
  }) => AppTextColors(
    primary: primary ?? this.primary,
    secondary: secondary ?? this.secondary,
    onPrimary: onPrimary ?? this.onPrimary,
    onOverlay: onOverlay ?? this.onOverlay,
    muted: muted ?? this.muted,
    accent: accent ?? this.accent,
  );

  AppTextColors lerp(AppTextColors other, double t) => AppTextColors(
    primary: Color.lerp(primary, other.primary, t)!,
    secondary: Color.lerp(secondary, other.secondary, t)!,
    onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
    onOverlay: Color.lerp(onOverlay, other.onOverlay, t)!,
    muted: Color.lerp(muted, other.muted, t)!,
    accent: Color.lerp(accent, other.accent, t)!,
  );
}

@immutable
final class AppSurfaceColors {
  const AppSurfaceColors({
    required this.background,
    required this.card,
    required this.overlay,
    required this.frame,
    required this.muted,
  });

  final Color background;
  final Color card;
  final Color overlay;
  final Color frame;
  final Color muted;

  AppSurfaceColors copyWith({
    Color? background,
    Color? card,
    Color? overlay,
    Color? frame,
    Color? muted,
  }) => AppSurfaceColors(
    background: background ?? this.background,
    card: card ?? this.card,
    overlay: overlay ?? this.overlay,
    frame: frame ?? this.frame,
    muted: muted ?? this.muted,
  );

  AppSurfaceColors lerp(AppSurfaceColors other, double t) => AppSurfaceColors(
    background: Color.lerp(background, other.background, t)!,
    card: Color.lerp(card, other.card, t)!,
    overlay: Color.lerp(overlay, other.overlay, t)!,
    frame: Color.lerp(frame, other.frame, t)!,
    muted: Color.lerp(muted, other.muted, t)!,
  );
}

@immutable
final class AppBorderColors {
  const AppBorderColors({
    required this.subtle,
    required this.strong,
    required this.secondary,
  });

  final Color subtle;
  final Color strong;
  final Color secondary;

  AppBorderColors copyWith({Color? subtle, Color? strong, Color? secondary}) =>
      AppBorderColors(
        subtle: subtle ?? this.subtle,
        strong: strong ?? this.strong,
        secondary: secondary ?? this.secondary,
      );

  AppBorderColors lerp(AppBorderColors other, double t) => AppBorderColors(
    subtle: Color.lerp(subtle, other.subtle, t)!,
    strong: Color.lerp(strong, other.strong, t)!,
    secondary: Color.lerp(secondary, other.secondary, t)!,
  );
}

@immutable
final class AppActionColors {
  const AppActionColors({
    required this.primary,
    required this.link,
    required this.pressed,
    required this.secondaryTint,
  });

  final Color primary;
  final Color link;
  final Color pressed;
  final Color secondaryTint;

  AppActionColors copyWith({
    Color? primary,
    Color? link,
    Color? pressed,
    Color? secondaryTint,
  }) => AppActionColors(
    primary: primary ?? this.primary,
    link: link ?? this.link,
    pressed: pressed ?? this.pressed,
    secondaryTint: secondaryTint ?? this.secondaryTint,
  );

  AppActionColors lerp(AppActionColors other, double t) => AppActionColors(
    primary: Color.lerp(primary, other.primary, t)!,
    link: Color.lerp(link, other.link, t)!,
    pressed: Color.lerp(pressed, other.pressed, t)!,
    secondaryTint: Color.lerp(secondaryTint, other.secondaryTint, t)!,
  );
}

@immutable
final class AppChipColors {
  const AppChipColors({
    required this.defaultBackground,
    required this.selectedBackground,
    required this.selectedText,
  });

  final Color defaultBackground;
  final Color selectedBackground;
  final Color selectedText;

  AppChipColors copyWith({
    Color? defaultBackground,
    Color? selectedBackground,
    Color? selectedText,
  }) => AppChipColors(
    defaultBackground: defaultBackground ?? this.defaultBackground,
    selectedBackground: selectedBackground ?? this.selectedBackground,
    selectedText: selectedText ?? this.selectedText,
  );

  AppChipColors lerp(AppChipColors other, double t) => AppChipColors(
    defaultBackground: Color.lerp(
      defaultBackground,
      other.defaultBackground,
      t,
    )!,
    selectedBackground: Color.lerp(
      selectedBackground,
      other.selectedBackground,
      t,
    )!,
    selectedText: Color.lerp(selectedText, other.selectedText, t)!,
  );
}

@immutable
final class AppIconColors {
  const AppIconColors({required this.secondary});

  final Color secondary;

  AppIconColors copyWith({Color? secondary}) =>
      AppIconColors(secondary: secondary ?? this.secondary);

  AppIconColors lerp(AppIconColors other, double t) =>
      AppIconColors(secondary: Color.lerp(secondary, other.secondary, t)!);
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
