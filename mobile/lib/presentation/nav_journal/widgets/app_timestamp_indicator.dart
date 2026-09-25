import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// N-6 — clock icon plus `date · time` (Figma `352:11140` `timestamp-indicator`,
/// 16dp inset, 251x24). Shared by the write/edit and detail screens; the
/// owning screen supplies its own key when instantiating (testing.md).
class AppTimestampIndicator extends StatelessWidget {
  const AppTimestampIndicator({required this.timestamp, super.key});

  final DateTime timestamp;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final locale = Localizations.localeOf(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Assets.icons.iconJournalTimestampClock.image(width: 16.r, height: 16.r),
        SizedBox(width: AppSpacing.xs),
        Text(
          '${timestamp.toStringWithPattern(locale: locale, patterns: 'MMM d, yyyy')}'
          ' • '
          '${timestamp.toLocaleTimeWithPeriod(locale: locale)}',
          style: context.textTheme.body.text5Normal140.fontNormal.copyWith(
            color: colors.text.base.white,
          ),
        ),
      ],
    );
  }
}
