import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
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
    final textColor = isSelected
        ? colors.text.darkBlue.primary
        : isCurrentMonth
        ? colors.text.base.white
        : colors.text.base.whiteSecondary;

    // Figma `calendar-type` (`363:12256`): a 32pt cell on the night sky.
    // Today's ornate frame and the journal star overhang it on purpose.
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 32.r,
        height: 32.r,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (isSelected)
              Positioned.fill(
                key: journalSelectedItemKey,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.subtleCardBorder,
                  ),
                ),
              ),
            if (isToday)
              Positioned(
                key: todayMarkerKey,
                left: -1.r,
                top: -5.r,
                width: 34.r,
                height: 43.r,
                child: Assets.icons.iconJournalCalendarToday.image(
                  fit: BoxFit.contain,
                ),
              ),
            Text(
              '$day',
              style: context.textTheme.body.text4Normal140.fontNormal.copyWith(
                color: textColor,
              ),
            ),
            if (hasJournal)
              Positioned(
                left: 8.r,
                top: 23.r,
                width: 17.r,
                height: 17.r,
                child: Assets.icons.iconJournalCalendarStar.image(
                  key: journalMarkerKey,
                  fit: BoxFit.contain,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
