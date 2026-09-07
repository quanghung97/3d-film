import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Base typography tokens.
///
/// Font sizes are already `.sp`-scaled. Add new base styles here only when a
/// new type-scale size is confirmed — never inline a `TextStyle` at a call
/// site.
abstract final class AppTextStyles {
  /// 32px display heading — screen hero titles.
  static TextStyle get displayLarge => TextStyle(
    fontSize: 32.sp,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 24px heading — section titles.
  static TextStyle get headingLarge => TextStyle(
    fontSize: 24.sp,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// 20px heading — card/dialog titles.
  static TextStyle get headingMedium => TextStyle(
    fontSize: 20.sp,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// 18px title — list/app-bar titles.
  static TextStyle get titleMedium => TextStyle(
    fontSize: 18.sp,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// 16px body text, regular weight.
  static TextStyle get bodyLarge => TextStyle(
    fontSize: 16.sp,
    height: 22 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  /// 16px body text, semibold — buttons and emphasized copy.
  static TextStyle get bodyLargeBold => TextStyle(
    fontSize: 16.sp,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// 14px body text, regular weight.
  static TextStyle get bodyMedium => TextStyle(
    fontSize: 14.sp,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  /// 14px muted body text — subtitles and secondary copy.
  static TextStyle get bodyMediumMuted => TextStyle(
    fontSize: 14.sp,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// 12px small/caption text.
  static TextStyle get bodySmall => TextStyle(
    fontSize: 12.sp,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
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
}
