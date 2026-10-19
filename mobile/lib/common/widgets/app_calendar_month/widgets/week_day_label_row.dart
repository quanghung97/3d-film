import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';

class WeekDayLabelRow extends StatelessWidget {
  const WeekDayLabelRow({required this.colors, super.key});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weekdayLabels = [
      l10n.journalCalendarWeekdaySu,
      l10n.journalCalendarWeekdayMo,
      l10n.journalCalendarWeekdayTu,
      l10n.journalCalendarWeekdayWe,
      l10n.journalCalendarWeekdayTh,
      l10n.journalCalendarWeekdayFr,
      l10n.journalCalendarWeekdaySa,
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final label in weekdayLabels)
          SizedBox(
            width: 32.w,
            height: 23.r,
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.textTheme.body.text5Intrinsic128.semibold
                    .copyWith(color: colors.text.base.whiteSecondary),
              ),
            ),
          ),
      ],
    );
  }
}
