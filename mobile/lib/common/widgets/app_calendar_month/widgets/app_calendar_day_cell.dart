import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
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
    this.journalSelectedItemKey,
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

  /// Key on the selected day ornate frame, supplied by the owning feature for tests.
  final Key? journalSelectedItemKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textColor = isCurrentMonth
        ? colors.text.darkBlue.primary
        : colors.text.darkBlue.primary.withValues(alpha: 0.5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        width: 40.w,
        height: 40.w,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (isSelected)
              Positioned(
                key: journalSelectedItemKey,
                top: -5.h,
                left: -3.w,
                right: -3.w,
                bottom: hasJournal ? 0 : 10.h,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blueGrey.withValues(alpha: 0.5),
                  ),
                ),
              ),
            if (isToday)
              Positioned(
                key: todayMarkerKey,
                top: -10.h,
                left: -10.w,
                right: -10.w,
                bottom: hasJournal ? -8.h : 4.h,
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
                // The box always reserves the marker's space so day numbers
                // stay aligned whether or not the day has an entry, but the
                // KEY goes on the star itself: a key on the reserved box is
                // present even on days with no journal, which makes
                // "no marker" untestable and misreports the day's state to
                // anything selecting by key.
                SizedBox(
                  width: 12.w,
                  height: 12.w,
                  child: hasJournal
                      ? Assets.icons.iconJournalCalendarStar.image(
                          key: journalMarkerKey,
                          fit: BoxFit.contain,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
