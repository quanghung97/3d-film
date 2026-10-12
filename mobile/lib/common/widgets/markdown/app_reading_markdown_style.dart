import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// The night-sky reading styles shared by Chart/Life Map and transit detail.
abstract final class AppReadingMarkdownStyle {
  static TextStyle body(BuildContext context) => context
      .textTheme
      .body
      .text4Intrinsic
      .copyWith(color: context.appColors.text.base.whiteSecondary);

  static LifelightMarkdownStyleSheet styleSheet(BuildContext context) {
    final colors = context.appColors;
    final text = body(context);
    final heading = text.semibold;

    EdgeInsets headingPadding(double top) =>
        EdgeInsets.only(top: top, bottom: AppSpacing.xs);

    return LifelightMarkdownStyleSheet(
      blockSpacing: AppSpacing.sm,
      strongStyle: text.semibold,
      emphasisStyle: text.italic,
      heading: HeadingStyle(
        showDivider: false,
        levelTextStyles: {
          1: heading.copyWith(fontSize: text.fontSize! * 1.15),
          2: heading.copyWith(fontSize: text.fontSize! * 1.08),
          3: heading,
          4: heading,
          5: heading,
          6: heading,
        },
        levelPaddings: {
          1: headingPadding(AppSpacing.md),
          2: headingPadding(AppSpacing.md),
          3: headingPadding(AppSpacing.sm),
          4: headingPadding(AppSpacing.sm),
          5: headingPadding(AppSpacing.sm),
          6: headingPadding(AppSpacing.sm),
        },
      ),
      blockQuote: BlockQuoteStyle(
        barColor: colors.border.secondary,
        barWidth: 2.w,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        textStyle: text.italic,
      ),
      list: ListStyle(
        bulletColor: text.color,
        markerTextStyle: text,
        indent: AppSpacing.lg,
        gapAfterMarker: AppSpacing.sm,
      ),
      table: TableStyle(
        borderColor: colors.border.secondary,
        headerBackground: colors.surface.assistantBubble,
        headerTextStyle: heading,
      ),
      link: LinkStyle(
        color: colors.text.base.white,
        decoration: TextDecoration.underline,
      ),
    );
  }
}
