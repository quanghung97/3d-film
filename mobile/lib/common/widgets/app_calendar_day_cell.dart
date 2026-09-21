import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// One cell of `AppCalendarMonth` (N-3, Figma component-set `363:12256`).
///
/// Figma models 5 mutually-exclusive variants (`Default`, `previous-day`,
/// `hasJournal`, `selected`, `today`), but `hasJournal` can coexist with
/// `selected`/`today` at runtime (a selected or current day can also have an
/// entry) even though Figma never draws that combination. This widget takes
/// independent booleans and composes them, rather than forking a widget per
/// visual variant.
class AppCalendarDayCell extends StatelessWidget {
  const AppCalendarDayCell({
    required this.day,
    required this.isCurrentMonth,
    required this.isToday,
    required this.isSelected,
    required this.hasJournal,
    this.onTap,
    this.journalMarkerKey,
    this.todayMarkerKey,
    super.key,
  });

  /// Day-of-month number to display.
  final int day;

  /// Whether [day] belongs to the displayed month (`false` for the leading/
  /// trailing days used to fill the 6x7 grid — Figma's `previous-day`).
  final bool isCurrentMonth;

  /// Whether [day] is the real-world current date.
  final bool isToday;

  /// Whether [day] is the calendar's currently selected date.
  final bool isSelected;

  /// Whether at least one journal entry exists on [day].
  final bool hasJournal;

  final VoidCallback? onTap;

  /// Key on the star marker, supplied by the owning feature for tests.
  final Key? journalMarkerKey;

  /// Key on the today ornate frame, supplied by the owning feature for tests.
  final Key? todayMarkerKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textColor = isCurrentMonth
        ? colors.text.darkBlue.primary
        : colors.text.muted.withValues(alpha: 0.5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        width: 32.w,
        height: 32.w,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (isSelected)
              Container(
                decoration: BoxDecoration(
                  gradient: AppGradients.subtleCardBorder,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
            if (isToday)
              SizedBox(
                key: todayMarkerKey,
                width: 34.w,
                height: 43.h,
                child: Assets.icons.iconJournalCalendarToday.image(
                  fit: BoxFit.contain,
                ),
              ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: context.textTheme.body.text4Normal140.fontNormal
                      .copyWith(color: textColor),
                ),
                if (hasJournal)
                  SizedBox(
                    key: journalMarkerKey,
                    width: 8.w,
                    height: 8.w,
                    child: Assets.icons.iconJournalCalendarStar.image(
                      fit: BoxFit.contain,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
