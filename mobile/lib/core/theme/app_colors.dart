import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_gradients.dart';
import 'package:astara/core/theme/generated/app_colors.g.dart' as generated;

/// Application semantics. Only this layer knows the exported Figma names.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  /// Gradient used by the Terms of Service and Privacy Policy links.
  static const termsPrivacyGradient = AppGradients.primaryBorder;

  ///* #A39E93 color
  static const colorA39E93 = Color(0xFFA39E93);

  //* #F9F1DE color
  static const cardBgColor = Color(0xFFF9F1DE);

  //* #C4C4C4 color
  static const colorC4C4C4 = Color(0xFFC4C4C4);

  /// Unbound title fill in First Glimpse (Figma `2452:18100`).
  static const firstGlimpseTitle = Color(0xFFE8E3D9);

  /// Resolved Figma paints for onboarding selections. The file-local
  /// variables 3218:25175 and 3218:26507 are absent from the token export.
  static const onboardingSelectedFill = Color(0x26FFFFFF);
  static const onboardingSelectedBorder = Color(0xB3FFFFFF);

  /// Unbound check stroke from reading depth (Figma 3218:26549).
  static const onboardingSelectionCheck = Color(0xFFDDDDDD);

  /// Resolved Figma variable 3282:24277, absent from the token export.
  static const onboardingSecondaryActionFill = Color(0x73101622);

  /// Unbound canvas fill of the onboarding carousel (Figma `2740:25801`).
  static const onboardingCarouselBackground = Color(0xFF0A0A0A);

  /// First Glimpse question, resolved from Figma variable `273:1097`.
  /// The cached chip-select export is stale for this card's binding.
  static const firstGlimpseQuestion = Color(0xFF704D23);

  /// Life-cycle status label, Figma variable `2296:18731`, absent from the
  /// generated manifest. Distinct from `text.yellow.primary` (`195:2184`).
  static const lifeCycleStatusText = Color(0xFFF7DE92);

  /// Rectification assistant bubble fill (Figma `2174:25039`, variable
  /// `1402:12205`). The variable is absent from the generated token manifest
  /// and `/variables/local` is outside this token's scopes, so it stays a
  /// documented literal here rather than an invented accessor. Distinct from
  /// `surface.assistantBubble` (`bg-chat-bubble`, `#27272B`), which the
  /// conversation feature uses.
  static const rectificationBubbleFill = Color(0xFF242428);

  /// Rectification screening unselected option fill (Figma `2174:24895`,
  /// variable `1926:19149`): `#393939` at 20%. Same manifest gap as
  /// [rectificationBubbleFill].
  static const rectificationOptionFill = Color(0x33393939);

  /// Rectification Q&A composer field fill (Figma `2174:25044`
  /// `text-field`). Carries no Figma variable binding at all.
  static const rectificationComposerFieldFill = Color(0xFF1D1F20);

  /// Rectification Q&A composer bar fill (Figma `2174:25044`). Unbound in
  /// the design file, like [rectificationComposerFieldFill].
  static const rectificationComposerBarFill = Color(0xFF131312);

  /// Rectification Q&A composer placeholder (Figma `2174:25044`
  /// `placeholder`). Unbound; `text.placeholder` resolves to a much darker
  /// `#464A58@50%` that is unreadable on the dark composer.
  static const rectificationComposerPlaceholder = Color(0xFF8E8E93);

  /// Ask landing field fill, unbound in Figma `2830:7113`.
  static const conversationComposerFieldFill = Color(0xFF1D1F20);

  /// Ask landing placeholder, unbound in Figma `2830:7115`.
  static const conversationComposerPlaceholder = Color(0xFF8E8E93);

  /// Calendar day status "Supportive" dot (Figma `2548:26768`, component set
  /// `363:12256`). Raw unbound fill RGB(0, 0.7953288555, 0.4273408949); no
  /// bound variable or generated token exists, so it stays a documented literal.
  static const calendarSupportive = Color(0xFF00CB6D);

  /// Calendar day status "Neutral" dot (Figma `2548:27154`). Raw unbound fill
  /// RGB(0.6248719096, ...) gray; same manifest gap as [calendarSupportive].
  static const calendarNeutral = Color(0xFF9F9F9F);

  /// Calendar day status "Caution" dot (Figma `2548:27162`). Raw unbound fill
  /// RGB(0.9215686321, 0.5607843399, 0.0745098069); same manifest gap as
  /// [calendarSupportive].
  static const calendarCaution = Color(0xFFC23526);

  /// Resolved active narration color, Figma 3225:15316 (`1383:11127`).
  static const filmReadingHighlight = Color(0xFFF4DFBA);

  const AppColors({
    required this.bg,
    required this.text,
    required this.surface,
    required this.border,
    required this.action,
    required this.status,
    required this.chip,
    required this.icon,
    required this.input,
    required this.stroke,
  });

  factory AppColors.fromTokens(
    generated.AppColors tokens,
    ColorScheme scheme,
  ) => AppColors(
    bg: AppBgColors(
      scaffold: const Color(0xFF0B0B0E),
      unactive: tokens.background.bgUnactive,
      chipSelected: tokens.background.bgChipSelect,
      gradient: tokens.background.gradient,
    ),
    text: AppTextColors(
      base: AppTextBaseColors(
        white: tokens.text.txBaseWhite,
        whiteSecondary: tokens.text.txBaseWhiteSecondary,
        whiteFaint: tokens.text.txBaseWhite.withValues(alpha: 0.3),
      ),
      darkBlue: AppTextDarkBlueColors(primary: tokens.text.txDarkbluePrimary),
      yellow: AppTextYellowColors(primary: tokens.text.txYellowPrimary),
      primary: scheme.onSurface,
      secondary: scheme.onSurfaceVariant,
      onPrimary: tokens.text.txDarkbluePrimary,
      onOverlay: tokens.text.txBaseWhite,
      onOverlaySecondary: tokens.text.txBaseWhiteSecondary,
      muted: tokens.text.txSecondary,
      accent: tokens.text.txYellowPrimary,
      placeholder: tokens.text.txPlaceholder,
      chipSelected: tokens.text.txChipSelect,
    ),
    surface: AppSurfaceColors(
      background: scheme.surface,
      card: scheme.surfaceContainerLow,
      overlay: tokens.card.cardDarkblue,
      frame: tokens.background.bgCard2,
      muted: tokens.background.bgUnactive,
      assistantBubble: tokens.background.bgchatBubble,
    ),
    border: AppBorderColors(
      subtle: scheme.outlineVariant,
      strong: tokens.stroke.strokeColor,
      secondary: tokens.stroke.strokeColor2,
      faint: tokens.stroke.strokeColor4,
      onOverlay: tokens.stroke.strokeColor3,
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
    icon: AppIconColors(
      secondary: tokens.icon.iconBlue,
      onDark: tokens.button.btPrimary,
      white: tokens.icon.iconWhite,
    ),
    input: AppInputColors(
      background: tokens.background.bgInput,
      disabledBackground: tokens.background.bgInputDisable,
      border: const Color(0x33FFFFFF).withValues(alpha: 0.3),
      wrapBackground: const Color(0xFF131312),
    ),
    stroke: tokens.stroke,
  );

  final AppTextColors text;
  final AppBgColors bg;
  final AppSurfaceColors surface;
  final AppBorderColors border;
  final AppActionColors action;
  final AppStatusColors status;
  final AppChipColors chip;
  final AppIconColors icon;
  final AppInputColors input;
  final generated.AppStrokeColors stroke;

  @override
  AppColors copyWith({
    AppBgColors? bg,
    AppTextColors? text,
    AppSurfaceColors? surface,
    AppBorderColors? border,
    AppActionColors? action,
    AppStatusColors? status,
    AppChipColors? chip,
    AppIconColors? icon,
    AppInputColors? input,
    generated.AppStrokeColors? stroke,
  }) => AppColors(
    bg: bg ?? this.bg,
    text: text ?? this.text,
    surface: surface ?? this.surface,
    border: border ?? this.border,
    action: action ?? this.action,
    status: status ?? this.status,
    chip: chip ?? this.chip,
    icon: icon ?? this.icon,
    input: input ?? this.input,
    stroke: stroke ?? this.stroke,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      bg: bg.lerp(other.bg, t),
      text: text.lerp(other.text, t),
      surface: surface.lerp(other.surface, t),
      border: border.lerp(other.border, t),
      action: action.lerp(other.action, t),
      status: status.lerp(other.status, t),
      chip: chip.lerp(other.chip, t),
      icon: icon.lerp(other.icon, t),
      input: input.lerp(other.input, t),
      stroke: generated.AppStrokeColors.lerp(stroke, other.stroke, t),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

@immutable
final class AppBgColors {
  const AppBgColors({
    required this.scaffold,
    required this.unactive,
    required this.chipSelected,
    required this.gradient,
  });

  final Color scaffold;
  final Color unactive;
  final Color chipSelected;
  final LinearGradient gradient;

  AppBgColors copyWith({
    Color? scaffold,
    Color? unactive,
    Color? chipSelected,
    LinearGradient? gradient,
  }) => AppBgColors(
    scaffold: scaffold ?? this.scaffold,
    unactive: unactive ?? this.unactive,
    chipSelected: chipSelected ?? this.chipSelected,
    gradient: gradient ?? this.gradient,
  );

  AppBgColors lerp(AppBgColors other, double t) => AppBgColors(
    scaffold: Color.lerp(scaffold, other.scaffold, t)!,
    unactive: Color.lerp(unactive, other.unactive, t)!,
    chipSelected: Color.lerp(chipSelected, other.chipSelected, t)!,
    gradient: LinearGradient.lerp(gradient, other.gradient, t)!,
  );
}

@immutable
final class AppTextBaseColors {
  const AppTextBaseColors({
    required this.white,
    required this.whiteSecondary,
    required this.whiteFaint,
  });

  final Color white;
  final Color whiteSecondary;

  /// `tx-base-white` at 30% — the de-emphasised white Figma applies directly
  /// to a node rather than through its own variable (e.g. the dasha
  /// timeline's unselected year labels, `2174:29945`). Distinct from
  /// [whiteSecondary] (80%), which is a bound token.
  final Color whiteFaint;

  AppTextBaseColors copyWith({
    Color? white,
    Color? whiteSecondary,
    Color? whiteFaint,
  }) => AppTextBaseColors(
    white: white ?? this.white,
    whiteSecondary: whiteSecondary ?? this.whiteSecondary,
    whiteFaint: whiteFaint ?? this.whiteFaint,
  );

  AppTextBaseColors lerp(AppTextBaseColors other, double t) =>
      AppTextBaseColors(
        white: Color.lerp(white, other.white, t)!,
        whiteSecondary: Color.lerp(whiteSecondary, other.whiteSecondary, t)!,
        whiteFaint: Color.lerp(whiteFaint, other.whiteFaint, t)!,
      );
}

@immutable
final class AppTextYellowColors {
  const AppTextYellowColors({required this.primary});

  final Color primary;

  AppTextYellowColors copyWith({Color? primary}) =>
      AppTextYellowColors(primary: primary ?? this.primary);

  AppTextYellowColors lerp(AppTextYellowColors other, double t) =>
      AppTextYellowColors(primary: Color.lerp(primary, other.primary, t)!);
}

@immutable
final class AppTextDarkBlueColors {
  const AppTextDarkBlueColors({required this.primary});

  final Color primary;

  AppTextDarkBlueColors copyWith({Color? primary}) =>
      AppTextDarkBlueColors(primary: primary ?? this.primary);

  AppTextDarkBlueColors lerp(AppTextDarkBlueColors other, double t) =>
      AppTextDarkBlueColors(primary: Color.lerp(primary, other.primary, t)!);
}

@immutable
final class AppTextColors {
  const AppTextColors({
    required this.darkBlue,
    required this.base,
    required this.yellow,
    required this.primary,
    required this.secondary,
    required this.onPrimary,
    required this.onOverlay,
    required this.onOverlaySecondary,
    required this.muted,
    required this.accent,
    required this.placeholder,
    required this.chipSelected,
  });

  final AppTextBaseColors base;
  final AppTextYellowColors yellow;
  final AppTextDarkBlueColors darkBlue;
  final Color primary;
  final Color secondary;
  final Color onPrimary;
  final Color onOverlay;
  final Color onOverlaySecondary;
  final Color muted;
  final Color accent;
  final Color placeholder;
  final Color chipSelected;

  AppTextColors copyWith({
    AppTextBaseColors? base,
    AppTextYellowColors? yellow,
    AppTextDarkBlueColors? darkBlue,
    Color? primary,
    Color? secondary,
    Color? onPrimary,
    Color? onOverlay,
    Color? onOverlaySecondary,
    Color? muted,
    Color? accent,
    Color? placeholder,
    Color? chipSelected,
  }) => AppTextColors(
    base: base ?? this.base,
    yellow: yellow ?? this.yellow,
    darkBlue: darkBlue ?? this.darkBlue,
    primary: primary ?? this.primary,
    secondary: secondary ?? this.secondary,
    onPrimary: onPrimary ?? this.onPrimary,
    onOverlay: onOverlay ?? this.onOverlay,
    onOverlaySecondary: onOverlaySecondary ?? this.onOverlaySecondary,
    muted: muted ?? this.muted,
    accent: accent ?? this.accent,
    placeholder: placeholder ?? this.placeholder,
    chipSelected: chipSelected ?? this.chipSelected,
  );

  AppTextColors lerp(AppTextColors other, double t) => AppTextColors(
    base: base.lerp(other.base, t),
    yellow: yellow.lerp(other.yellow, t),
    darkBlue: darkBlue.lerp(other.darkBlue, t),
    primary: Color.lerp(primary, other.primary, t)!,
    secondary: Color.lerp(secondary, other.secondary, t)!,
    onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
    onOverlay: Color.lerp(onOverlay, other.onOverlay, t)!,
    onOverlaySecondary: Color.lerp(
      onOverlaySecondary,
      other.onOverlaySecondary,
      t,
    )!,
    muted: Color.lerp(muted, other.muted, t)!,
    accent: Color.lerp(accent, other.accent, t)!,
    placeholder: Color.lerp(placeholder, other.placeholder, t)!,
    chipSelected: Color.lerp(chipSelected, other.chipSelected, t)!,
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
    required this.assistantBubble,
  });

  final Color background;
  final Color card;
  final Color overlay;
  final Color frame;
  final Color muted;
  final Color assistantBubble;

  AppSurfaceColors copyWith({
    Color? background,
    Color? card,
    Color? overlay,
    Color? frame,
    Color? muted,
    Color? assistantBubble,
  }) => AppSurfaceColors(
    background: background ?? this.background,
    card: card ?? this.card,
    overlay: overlay ?? this.overlay,
    frame: frame ?? this.frame,
    muted: muted ?? this.muted,
    assistantBubble: assistantBubble ?? this.assistantBubble,
  );

  AppSurfaceColors lerp(AppSurfaceColors other, double t) => AppSurfaceColors(
    background: Color.lerp(background, other.background, t)!,
    card: Color.lerp(card, other.card, t)!,
    overlay: Color.lerp(overlay, other.overlay, t)!,
    frame: Color.lerp(frame, other.frame, t)!,
    muted: Color.lerp(muted, other.muted, t)!,
    assistantBubble: Color.lerp(assistantBubble, other.assistantBubble, t)!,
  );
}

@immutable
final class AppBorderColors {
  const AppBorderColors({
    required this.subtle,
    required this.strong,
    required this.secondary,
    required this.faint,
    required this.onOverlay,
  });

  final Color subtle;
  final Color strong;
  final Color secondary;
  final Color faint;
  final Color onOverlay;

  AppBorderColors copyWith({
    Color? subtle,
    Color? strong,
    Color? secondary,
    Color? faint,
    Color? onOverlay,
  }) => AppBorderColors(
    subtle: subtle ?? this.subtle,
    strong: strong ?? this.strong,
    secondary: secondary ?? this.secondary,
    faint: faint ?? this.faint,
    onOverlay: onOverlay ?? this.onOverlay,
  );

  AppBorderColors lerp(AppBorderColors other, double t) => AppBorderColors(
    subtle: Color.lerp(subtle, other.subtle, t)!,
    strong: Color.lerp(strong, other.strong, t)!,
    secondary: Color.lerp(secondary, other.secondary, t)!,
    faint: Color.lerp(faint, other.faint, t)!,
    onOverlay: Color.lerp(onOverlay, other.onOverlay, t)!,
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
  const AppIconColors({
    required this.secondary,
    required this.onDark,
    required this.white,
  });

  final Color secondary;

  /// Icon/label tint on dark chrome (bottom navigation). Shares the raw token
  /// with [AppActionColors.primary] but is a distinct role: that one paints a
  /// button surface, this one paints content on top of a dark surface.
  final Color onDark;

  /// `#E8E3D9` — warm off-white icon/glyph tint (e.g. `AppPinKeyboard` digits
  /// and delete glyph), bound to the generated `icon.iconWhite` token.
  final Color white;

  AppIconColors copyWith({Color? secondary, Color? onDark, Color? white}) =>
      AppIconColors(
        secondary: secondary ?? this.secondary,
        onDark: onDark ?? this.onDark,
        white: white ?? this.white,
      );

  AppIconColors lerp(AppIconColors other, double t) => AppIconColors(
    secondary: Color.lerp(secondary, other.secondary, t)!,
    onDark: Color.lerp(onDark, other.onDark, t)!,
    white: Color.lerp(white, other.white, t)!,
  );
}

/// Form-input surfaces. Standalone category, mirroring [AppChipColors].
@immutable
final class AppInputColors {
  const AppInputColors({
    required this.background,
    required this.disabledBackground,
    required this.border,
    required this.wrapBackground,
  });

  final Color background;
  final Color disabledBackground;
  final Color border;
  final Color wrapBackground;

  AppInputColors copyWith({
    Color? background,
    Color? disabledBackground,
    Color? border,
    Color? wrapBackground,
  }) => AppInputColors(
    background: background ?? this.background,
    disabledBackground: disabledBackground ?? this.disabledBackground,
    border: border ?? this.border,
    wrapBackground: wrapBackground ?? this.wrapBackground,
  );

  AppInputColors lerp(AppInputColors other, double t) => AppInputColors(
    background: Color.lerp(background, other.background, t)!,
    disabledBackground: Color.lerp(
      disabledBackground,
      other.disabledBackground,
      t,
    )!,
    border: Color.lerp(border, other.border, t)!,
    wrapBackground: Color.lerp(wrapBackground, other.wrapBackground, t)!,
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
