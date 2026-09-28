import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// One row in the Life Map house table.
class LifeMapHouseRow extends StatelessWidget {
  const LifeMapHouseRow({
    required this.number,
    required this.label,
    required this.name,
    required this.meaning,
    required this.isLast,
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

  /// Whether this is the final visible row in the table.
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final primaryStyle = body.text5Intrinsic128.copyWith(
      color: colors.text.darkBlue.primary,
    );
    final secondaryStyle = body.text5Intrinsic128.copyWith(
      color: colors.text.muted,
    );

    return Container(
      key: HomeKey.lifeMapHouse(number),
      constraints: BoxConstraints(minHeight: 48.h),
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.border.strong)),
            ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          children: [
            Expanded(flex: 20, child: Text(label, style: primaryStyle.medium)),
            Expanded(
              flex: 35,
              child: Text(
                name,
                key: HomeKey.lifeMapHouseName(number),
                style: primaryStyle.medium,
              ),
            ),
            Expanded(
              flex: 45,
              child: Text(
                meaning,
                key: HomeKey.lifeMapHouseThemes(number),
                style: secondaryStyle.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
