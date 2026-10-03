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
    // Figma pads the house and name cells 24pt on their trailing side.
    final cellPadding = EdgeInsets.only(right: 24.w);

    return Container(
      key: ChartKey.lifeMapHouse(number),
      // A floor rather than Figma's fixed 46pt, so two-line Vietnamese
      // meanings and large text grow the row instead of clipping.
      constraints: BoxConstraints(minHeight: 46.h),
      decoration: isFirst
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: colors.border.faint)),
            ),
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            flex: 20,
            child: Padding(
              padding: cellPadding,
              child: Text(label, style: primaryStyle),
            ),
          ),
          Expanded(
            flex: 35,
            child: Padding(
              padding: cellPadding,
              child: Text(
                name,
                key: ChartKey.lifeMapHouseName(number),
                style: primaryStyle,
              ),
            ),
          ),
          Expanded(
            flex: 45,
            child: Text(
              meaning,
              key: ChartKey.lifeMapHouseThemes(number),
              style: secondaryStyle,
            ),
          ),
        ],
      ),
    );
  }
}
