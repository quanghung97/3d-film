import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/common/widgets/app_calendar_month/widgets/app_calendar_day_cell.dart';
import 'package:lifelight/common/widgets/app_calendar_month/widgets/week_day_label_row.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Month calendar grid (N-2, Figma `calendar-grid` `341:10721`): a header
/// with prev/next chevrons, a weekday row, and a 6x7 day grid built from
/// [AppCalendarDayCell]. Reusable wherever the app needs a month picker
/// (journal, alerts, events per UC-JOUR-S-02) — not journal-specific.
class AppCalendarMonth extends StatelessWidget {
  const AppCalendarMonth({
    required this.month,
    required this.hasJournalDays,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onPrevMonth,
    required this.onNextMonth,
    this.today,
    this.prevMonthKey,
    this.nextMonthKey,
    this.gridKey,
    this.dayKeyBuilder,
    this.journalMarkerKeyBuilder,
    super.key,
  });

  /// First-of-month representative of the displayed month.
  final DateTime month;

  /// Date-only days (normalized to midnight) that have at least one entry.
  final Set<DateTime> hasJournalDays;

  final DateTime? selectedDay;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  /// Injectable "today" for deterministic tests; defaults to [DateTime.now].
  final DateTime? today;

  final Key? prevMonthKey;
  final Key? nextMonthKey;
  final Key? gridKey;

  /// Builds the per-cell test key, supplied by the owning feature (testing.md
  /// — shared widgets accept explicit keys rather than importing feature
  /// keys). Defaults to a widget-local key when the caller doesn't need one.
  final Key Function(DateTime day)? dayKeyBuilder;

  /// Builds the key on a day's journal marker, supplied by the owning feature.
  final Key Function(DateTime day)? journalMarkerKeyBuilder;

  /// The 42 (6x7) dates shown in the grid, including the leading/trailing
  /// days from the adjacent months needed to fill whole weeks.
  List<DateTime> _gridDays() {
    final firstOfMonth = DateTime(month.year, month.month);
    // DateTime.weekday is 1=Monday..7=Sunday; the grid starts on Sunday.
    final leadingDays = firstOfMonth.weekday % 7;
    final gridStart = firstOfMonth.subtract(Duration(days: leadingDays));
    // Only the weeks the month actually touches. Figma `341:10344` draws five
    // rows for October 2026; padding every month to six adds an empty week
    // that pushes everything below the calendar down by a row.
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final weeks = ((leadingDays + daysInMonth) / 7).ceil();
    return List.generate(
      weeks * 7,
      (index) => gridStart.add(Duration(days: index)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final today = this.today ?? DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);
    final gridDays = _gridDays();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: AppDialogBg()),
        Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            top: 16.h,
            right: 16.w,
            bottom: 40.h,
          ),
          child: Column(
            children: [
              //* Header Section: localized month/year with prev/next chevrons.
              // Figma `341:10344` (`calendar-header`) sets the month flush left and
              // pairs both chevrons on the right, rather than centring the label
              // between them.
              _CalendarHeader(
                month: month,
                colors: colors,
                prevMonthKey: prevMonthKey,
                onPrevMonth: onPrevMonth,
                nextMonthKey: nextMonthKey,
                onNextMonth: onNextMonth,
              ),
              // Figma `341:10344`: header ends at y=259, `grid-days` starts at 275.
              SizedBox(height: 16.h),
              //* Weekday Row Section. Figma `grid-days` is 23dp tall, taller than
              // the 12/128% label itself.
              WeekDayLabelRow(colors: colors),
              SizedBox(height: 12.h),
              //* Day Grid Section: 6 rows x 7 columns.
              Column(
                key: gridKey,
                children: [
                  for (var row = 0; row < gridDays.length ~/ 7; row++) ...[
                    if (row > 0) SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var col = 0; col < 7; col++)
                          _dayCell(gridDays[row * 7 + col], todayDateOnly),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: -14.w,
          bottom: -40.h,
          child: Assets.images.journal.sun.image(height: 84.r, width: 84.r),
        ),
        Positioned(
          right: -4.w,
          bottom: -32.h,
          child: RotatedBox(
            //* Rotate 165 degrees
            quarterTurns: (165 / 360).round(),
            child: Assets.images.journal.bookStar.image(
              height: 84.r,
              width: 84.r,
            ),
          ),
        ),
      ],
    );
  }

  Widget _dayCell(DateTime day, DateTime todayDateOnly) {
    final isCurrentMonth = day.month == month.month && day.year == month.year;
    final isToday = day == todayDateOnly;
    final isSelected = selectedDay != null && day == selectedDay;
    final hasJournal = hasJournalDays.contains(day);

    return AppCalendarDayCell(
      key:
          dayKeyBuilder?.call(day) ??
          ValueKey('calendar-day-${day.toIso8601String()}'),
      day: day.day,
      isCurrentMonth: isCurrentMonth,
      isToday: isToday,
      isSelected: isSelected,
      hasJournal: hasJournal,
      journalMarkerKey: journalMarkerKeyBuilder?.call(day),
      onTap: () => onDaySelected(day),
    );
  }
}

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.month,
    required this.colors,
    required this.prevMonthKey,
    required this.onPrevMonth,
    required this.nextMonthKey,
    required this.onNextMonth,
  });

  final DateTime month;
  final AppColors colors;
  final Key? prevMonthKey;
  final VoidCallback onPrevMonth;
  final Key? nextMonthKey;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            DateFormat.yMMMM().format(month),
            style: context.textTheme.body.text2Intrinsic.copyWith(
              color: colors.text.darkBlue.primary,
            ),
          ),
        ),
        _ChevronButton(key: prevMonthKey, onTap: onPrevMonth, turns: 0),
        SizedBox(width: 4.w),
        _ChevronButton(key: nextMonthKey, onTap: onNextMonth, turns: 0.5),
      ],
    );
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({required this.onTap, required this.turns, super.key});

  final VoidCallback onTap;
  final double turns;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(8.r),
        child: RotatedBox(
          quarterTurns: (turns * 4).round(),
          child: Assets.icons.chevronLeft.svg(
            height: 10.r,
            width: 8.r,
            color: AppColors.colorA39E93,
          ),
        ),
      ),
    );
  }
}
