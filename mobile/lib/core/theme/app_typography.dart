import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';

/// Semantic typography resolved from the nearest Material text theme.
final class AppTypography {
  AppTypography.of(BuildContext context)
    : title = AppTitleTypography(Theme.of(context).textTheme),
      body = AppBodyTypography(
        Theme.of(context).textTheme,
        Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      normal = AppBodyTypography(
        Theme.of(
          context,
        ).textTheme.apply(fontFamily: AppTokenFontFamilies.normal),
        Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      label = AppLabelTypography(Theme.of(context).textTheme);

  final AppTitleTypography title;
  final AppBodyTypography body;

  /// Body scale rendered with the design system's normal face (Manjari).
  final AppBodyTypography normal;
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
  TextStyle get large => _text.headlineLarge!;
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
  TextStyle get text4 => _text.bodyMedium!.copyWith(
    height: 1,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  TextStyle get text4Intrinsic => _text.bodyMedium!.copyWith(
    height: 17.92 / 14,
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
  TextStyle get secondary => compact.copyWith(color: _secondary);
}

final class AppLabelTypography {
  const AppLabelTypography(this._text);
  final TextTheme _text;
  TextStyle get small => _text.bodySmall!;
}

extension TextStyleX on TextStyle {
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
}
