import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// One row in the Life Map house table (Figma `Row` `2174:27254`).
class LifeMapHouseRow extends StatelessWidget {
  const LifeMapHouseRow({
    required this.number,
    required this.label,
    required this.name,
    required this.meaning,
    required this.isFirst,
    super.key,
  });

  /// Stable house number used for the row and its test keys.
  final int number;

  /// Localized house-number label.
  final String label;

  /// Backend-derived house title or sign label.
  final String name;

  /// Backend-derived free-form house meaning.
  final String meaning;

  /// Whether this is the first row, which Figma draws without a top rule.
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final primaryStyle = body.text5Intrinsic128.copyWith(
      color: colors.text.base.white,
    );
    final secondaryStyle = body.text5Intrinsic128.copyWith(
      color: colors.text.base.whiteSecondary,
    );

    return Container(
      key: ChartKey.lifeMapHouse(number),
      // A floor rather than Figma's fixed 46pt, so three-line meanings and
      // large text grow the row instead of clipping. The rule is drawn
      // inside that 46pt, as Figma's INSIDE stroke is.
      constraints: BoxConstraints(minHeight: 46.h),
      decoration: isFirst
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: colors.border.faint)),
            ),
      // Two 15.36pt lines plus this padding still fit within the 46pt floor.
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        children: [
          // Figma's house and name text is auto-width and runs into its cell's
          // 24pt trailing padding, so only the column width wraps it; the
          // fixed-width themes text does respect that padding.
          Expanded(flex: 20, child: Text(label, style: primaryStyle)),
          Expanded(
            flex: 35,
            child: Text(
              name,
              key: ChartKey.lifeMapHouseName(number),
              style: primaryStyle,
            ),
          ),
          Expanded(
            flex: 45,
            child: Padding(
              padding: EdgeInsets.only(right: 24.w),
              child: Text(
                meaning,
                key: ChartKey.lifeMapHouseThemes(number),
                style: secondaryStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
