import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:astara/gen/fonts.gen.dart';

import 'app_colors.dart';

/// Semantic typography resolved from the nearest Material text theme.
final class AppTypography {
  AppTypography.of(BuildContext context)
    : title = AppTitleTypography(Theme.of(context).textTheme),
      body = AppBodyTypography(
        Theme.of(context).textTheme,
        Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      label = AppLabelTypography(Theme.of(context).textTheme);

  final AppTitleTypography title;
  final AppBodyTypography body;

  /// Body scale rendered with the design system's normal face (Manjari).
  /// Resolve only when requested, reusing this instance's inherited theme.
  late final AppBodyTypography normal = AppBodyTypography(
    body._text.apply(fontFamily: AppTokenFontFamilies.normal),
    body._secondary,
  );
  final AppLabelTypography label;

  /// Build only after ScreenUtilPlusInit has initialized the existing canvas.
  ///
  /// Every style resolves to the design system's serif face (Lora) via the
  /// trailing [TextTheme.apply]; per-style overrides stay weight/size only.
  static TextTheme textTheme(ColorScheme colors) => TextTheme(
    displayLarge: TextStyle(
      fontSize: 32.sp,
      height: 40 / 32,
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    ),
    headlineLarge: TextStyle(
      fontSize: 24.sp,
      height: 30 / 24,
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    ),
    headlineMedium: TextStyle(
      fontSize: 20.sp,
      height: 26 / 20,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    ),
    titleMedium: TextStyle(
      fontSize: 18.sp,
      height: 24 / 18,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    ),
    bodyLarge: TextStyle(
      fontSize: 16.sp,
      height: 22 / 16,
      fontWeight: FontWeight.w400,
      color: colors.onSurface,
    ),
    labelLarge: TextStyle(
      fontSize: 16.sp,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    ),
    bodyMedium: TextStyle(
      fontSize: 14.sp,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      color: colors.onSurface,
    ),
    bodySmall: TextStyle(
      fontSize: 12.sp,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      color: colors.onSurfaceVariant,
    ),
  ).apply(fontFamily: AppTokenFontFamilies.serif);
}

extension AppTypographyContext on BuildContext {
  AppTypography get textTheme => AppTypography.of(this);
}

final class AppTitleTypography {
  const AppTitleTypography(this._text);
  final TextTheme _text;
  TextStyle get display => _text.displayLarge!;

  /// Regular-weight display heading used on welcome and introductory screens.
  TextStyle get displayRegular => _text.displayLarge!.copyWith(
    height: 40.96 / 32,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// Splash wordmark (Figma `2582:23368`), Lora regular 40/51.2.
  TextStyle get splashWordmark => _text.displayLarge!.copyWith(
    fontSize: 40.sp,
    height: 51.2 / 40,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// Welcome offer heading, Lora 30/37.5 with Figma's -1% tracking.
  TextStyle get paywallOnboarding => _text.displayLarge!.copyWith(
    fontSize: 30.sp,
    height: 37.5 / 30,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.3.sp,
  );

  TextStyle get large => _text.headlineLarge!;

  /// Film panel title: Lora regular, 24/30.72.
  TextStyle get filmPanel => large.copyWith(
    fontWeight: FontWeight.w400,
    height: 30.72 / 24,
    letterSpacing: 0,
  );
  TextStyle get medium => _text.headlineMedium!;
  TextStyle get small => _text.titleMedium!;
}

final class AppBodyTypography {
  const AppBodyTypography(this._text, this._secondary);
  final TextTheme _text;
  final Color _secondary;
  TextStyle get regular => _text.bodyLarge!;
  TextStyle get emphasis => _text.labelLarge!;
  TextStyle get compact => _text.bodyMedium!;
  TextStyle get text1 => _text.bodyLarge!.copyWith(
    fontSize: 24.sp,
    height: 1,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 32px at the same 128% intrinsic metric, regular weight — used for the
  /// subscription card's price (Figma `601:10138`, Lora 400/32, line height
  /// 40.96). Distinct from `title.large`, which is bold at 40/32.
  TextStyle get text0Intrinsic => _text.bodyLarge!.copyWith(
    fontSize: 32.sp,
    height: 40.96 / 32,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 24px at the same 128% intrinsic metric as [text3Intrinsic] one size up —
  /// used for the subscription card's plan name (Figma `601:10132`, Lora
  /// 400/24, line height 30.72).
  TextStyle get text1Intrinsic => _text.bodyLarge!.copyWith(
    fontSize: 24.sp,
    height: 30.72 / 24,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  TextStyle get text2 => _text.bodyLarge!.copyWith(
    fontSize: 20.sp,
    height: 1,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  TextStyle get text3 => _text.bodyLarge!.copyWith(height: 1, letterSpacing: 0);

  TextStyle get text3Intrinsic => _text.bodyLarge!.copyWith(
    height: 20.48 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 16px/150% life-cycle body copy, regular serif with a 24px line height.
  /// Separate from [text3Intrinsic] (128%) and [text3Normal140] (140%).
  TextStyle get text3Comfortable150 => _text.bodyLarge!.copyWith(
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  // `height: 1` like every other base style — the design line-height lives on
  // [text4Intrinsic]. This briefly read `1.1.h`, but `height` is a unitless
  // multiplier rather than a dimension, so `.h` scaled it by screen height and
  // produced 0.78 on a 390x844 surface: tighter than the 1 it replaced, and
  // device-dependent. Use [text4Intrinsic] when you want the taller line.
  TextStyle get text4 => _text.bodyMedium!.copyWith(
    height: 1.2.h,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  TextStyle get text4Intrinsic => _text.bodyMedium!.copyWith(
    height: 17.92 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 14px onboarding introduction copy in the display serif face.
  TextStyle get text4OnboardingIntro => _text.bodyMedium!.copyWith(
    fontFamily: FontFamily.cormorantGaramond,
    height: 16.954 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  TextStyle get text4Medium => _text.bodyMedium!.copyWith(
    height: 17.92 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
  TextStyle get text5 => _text.bodySmall!.copyWith(
    height: 1,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  TextStyle get text5Intrinsic => _text.bodySmall!.copyWith(
    height: 15 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 10px/127.43% caption used for message bubble timestamps
  /// (Figma `303:1437` / `303:1441`).
  TextStyle get text6 => _text.bodySmall!.copyWith(
    fontSize: 10.sp,
    height: 1.2743,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 14px/127.43% caption, the same intrinsic-% metric as [text6] one size
  /// up — used through `.normal` for the rectification step label (Figma
  /// `297:1274`, Manjari 400/14).
  TextStyle get text4Caption => _text.bodyMedium!.copyWith(
    height: 1.2743,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 20px at the same 128% intrinsic metric as [text1Intrinsic] one size
  /// down — used for the journal write/detail app-bar titles (Figma
  /// `352:11165` / `355:11294`, Lora 600/20, line height 25.6). Distinct from
  /// [text2], which is the same size at `height: 1`.
  TextStyle get text2Intrinsic => _text.bodyLarge!.copyWith(
    fontSize: 20.sp,
    height: 25.6 / 20,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 12px at the 128% intrinsic metric used across Flow G (Figma `326:3151`
  /// body copy, `339:10065` entry preview, `341:10723` weekday initials —
  /// Lora 400/12, line height 15.36).
  ///
  /// Separate from [text5Intrinsic], which is 125% (15/12) and already has
  /// eight consumers outside the journal; widening that one to 128% would
  /// shift every existing caller, so this is additive.
  TextStyle get text5Intrinsic128 => _text.bodySmall!.copyWith(
    height: 15.36 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 14px/140%, the Manjari metric — used through `.fontNormal` for the PIN
  /// hint and calendar day numbers (Figma `860:9120` / `860:8119`, Manjari
  /// 400/14, line height 19.6). Neither [text4Intrinsic] (128%) nor
  /// [text4Caption] (127.43%) matches this ratio.
  TextStyle get text4Normal140 => _text.bodyMedium!.copyWith(
    height: 19.6 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 16px/140%, one size up from [text4Normal140] — used for the Home
  /// transit orbit's focused title (Figma `2174:27986`, Lora 600/16, line
  /// height 22.4). [text3] and [text3Intrinsic] are 100% and 128%.
  TextStyle get text3Normal140 => _text.bodyLarge!.copyWith(
    height: 22.4 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 12px/140%, the Manjari metric one size down from [text4Normal140] — used
  /// through `.fontNormal` for the entry timestamp (Figma `339:10064`,
  /// Manjari 400/12, line height 16.8).
  TextStyle get text4Mono =>
      text4Normal140.copyWith(fontFamily: 'IBM Plex Mono');

  TextStyle get text5Mono =>
      text5Normal140.copyWith(fontFamily: 'IBM Plex Mono');

  /// Small link on the Film panel: IBM Plex Mono regular, 10/14.
  TextStyle get filmCredits => text5Mono.copyWith(fontSize: 10.sp, height: 1.4);

  TextStyle get text5Normal140 => _text.bodySmall!.copyWith(
    height: 16.8 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 14px/171.43% — the rectification assistant bubble's body copy (Figma
  /// `2174:25039`, Lora 400/14, line height 24). The bubble sets a much
  /// looser line than [text4Intrinsic] (128%) or [text4Normal140] (140%).
  TextStyle get text4Bubble171 => _text.bodyMedium!.copyWith(
    height: 24 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// 10px/140%, the Manjari metric one size down from [text5Normal140] — used
  /// through `.fontNormal` for the rectification message timestamps (Figma
  /// `2174:25040` / `2174:25277`, Manjari 400/10, line height 14). [text6] is
  /// the same size at 127.43% and already has consumers elsewhere.
  TextStyle get text6Normal140 => _text.bodySmall!.copyWith(
    fontSize: 10.sp,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  TextStyle get secondary => compact.copyWith(color: _secondary);
}

final class AppLabelTypography {
  const AppLabelTypography(this._text);
  final TextTheme _text;
  TextStyle get small => _text.bodySmall!;
}

extension TextStyleX on TextStyle {
  /// Returns this token's metrics in the italic face.
  TextStyle get italic => copyWith(fontStyle: FontStyle.italic);

  /// Returns a copy of this text style with the font weight set to bold.
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);

  // Returns a copy of this text style with the font weight set to semibold.
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);

  // Returns a copy of this text style with the font weight set to medium.
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);

  // Returns a copy of this text style with the font weight set to regular.
  TextStyle get regular => copyWith(fontWeight: FontWeight.w400);

  /// Return a copy of FontFamily set to the normal font family.
  TextStyle get fontNormal => copyWith(fontFamily: AppTokenFontFamilies.normal);

  /// Return a copy of FontFamily set to the serif font family.
  TextStyle get fontSerif => copyWith(fontFamily: AppTokenFontFamilies.serif);

  TextStyle baseWhite(AppColors colors) =>
      copyWith(color: colors.text.base.white);
}
