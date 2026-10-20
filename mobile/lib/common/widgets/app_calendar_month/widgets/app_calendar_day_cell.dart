import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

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
    this.dayNumberKey,
    this.todayMarkerKey,
    this.journalSelectedItemKey,
    this.status,
    this.statusMarkerKey,
    this.statusSemanticLabel,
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

  /// Key on the day number, supplied by the owning feature for tests.
  final Key? dayNumberKey;

  /// Key on the today background, supplied by the owning feature for tests.
  final Key? todayMarkerKey;

  /// Key on the selected day ornate frame, supplied by the owning feature for tests.
  final Key? journalSelectedItemKey;

  /// Backend reading of the day, or `null` when unknown (nothing is drawn).
  final AstrologyTag? status;

  /// Key on the status dot, supplied by the caller for tests.
  final Key? statusMarkerKey;

  /// Localized accessibility label for the status dot, supplied by the caller.
  final String? statusSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textColor = isSelected
        ? colors.text.darkBlue.primary
        : isCurrentMonth
        ? colors.text.base.white
        : colors.text.base.whiteSecondary;

    // The grid keeps a 32pt cell; the background wraps only the number and
    // the markers actually shown underneath it.
    final cell = 32.r;
    final numberHeight = 20.r;
    final starSize = 17.r;
    // Figma status dot (`2548:26768`): 4pt, 26pt below the cell top.
    final statusDotSize = 4.r;
    final statusDotTop = 26.r;
    final contentTop = (cell - numberHeight) / 2;
    final hasStatus = isCurrentMonth && status != null;
    final contentBottom = hasJournal
        ? 23.r + starSize
        : hasStatus
        ? statusDotTop + statusDotSize
        : contentTop + numberHeight;
    final contentHeight = contentBottom - contentTop;
    final contentCenterY = contentTop + contentHeight / 2;
    final selectedSize = math.max(cell, contentHeight + 6.r);

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: cell,
        height: cell,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (isSelected)
              Positioned(
                key: journalSelectedItemKey,
                left: (cell - selectedSize) / 2,
                top: contentCenterY - selectedSize / 2,
                width: selectedSize,
                height: selectedSize,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.subtleCardBorder,
                  ),
                ),
              ),
            if (isToday && !isSelected)
              Positioned(
                key: todayMarkerKey,
                left: (cell - selectedSize) / 2,
                top: contentCenterY - selectedSize / 2,
                width: selectedSize,
                height: selectedSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.stroke.strokeColor3,
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: contentTop,
              height: numberHeight,
              child: Center(
                child: Text(
                  '$day',
                  key: dayNumberKey,
                  style: context.textTheme.body.text4Normal140.fontNormal
                      .copyWith(color: textColor),
                ),
              ),
            ),
            if (hasStatus)
              Positioned(
                left: (cell - statusDotSize) / 2,
                top: statusDotTop,
                width: statusDotSize,
                height: statusDotSize,
                child: Semantics(
                  container: true,
                  label: statusSemanticLabel,
                  child: DecoratedBox(
                    key: statusMarkerKey,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: switch (status!) {
                        AstrologyTag.supportive => AppColors.calendarSupportive,
                        AstrologyTag.neutral => AppColors.calendarNeutral,
                        AstrologyTag.caution => AppColors.calendarCaution,
                      },
                    ),
                  ),
                ),
              ),
            if (hasJournal)
              Positioned(
                left: (cell - starSize) / 2,
                top: contentTop + contentHeight - starSize,
                width: starSize,
                height: starSize,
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
