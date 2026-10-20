import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/common/widgets/app_calendar_month/widgets/app_calendar_day_cell.dart';
import 'package:lifelight/common/widgets/app_calendar_month/widgets/week_day_label_row.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/keys/app_calendar_month_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

/// Month calendar grid (Figma `calendar` in the Calendar tab, `2174:26658`):
/// a header with prev/next chevrons, a weekday row, and a day grid built from
/// [AppCalendarDayCell], drawn on the night sky. Reusable wherever the app
/// needs a month picker — not journal-specific.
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
    this.statuses,
    this.statusMarkerKeyBuilder,
    this.statusSemanticLabelBuilder,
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

  /// Known day status by date-only day; days absent from the map show none.
  final Map<DateTime, AstrologyTag>? statuses;

  /// Builds the key on a day's status dot, supplied by the caller.
  final Key Function(DateTime day)? statusMarkerKeyBuilder;

  /// Builds a day's localized status semantics label, supplied by the caller
  /// so this common widget stays free of feature localization.
  final String? Function(DateTime day, AstrologyTag status)?
  statusSemanticLabelBuilder;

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

    // Figma `calendar` (`2174:26658`): the month sits straight on the night
    // sky, 8pt in from the content column and 16pt above and below.
    return Padding(
      // The 48pt chevron hit targets extend 11pt above/below the 26pt
      // source label, sharing the surrounding 16pt whitespace.
      padding: EdgeInsets.fromLTRB(8.w, 5.r, 0, 16.r),
      child: Column(
        children: [
          //* Header Section: localized month/year with prev/next chevrons.
          _CalendarHeader(
            month: month,
            colors: colors,
            prevMonthKey: prevMonthKey,
            onPrevMonth: onPrevMonth,
            nextMonthKey: nextMonthKey,
            onNextMonth: onNextMonth,
          ),
          SizedBox(height: 5.r),
          //* Weekday Row Section.
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: WeekDayLabelRow(colors: colors),
          ),
          SizedBox(height: 8.r),
          //* Day Grid Section: one row per week the month touches.
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Column(
              key: gridKey ?? AppCalendarMonthKey.grid,
              children: [
                for (var row = 0; row < gridDays.length ~/ 7; row++) ...[
                  if (row > 0) SizedBox(height: 8.r),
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
          ),
        ],
      ),
    );
  }

  Widget _dayCell(DateTime day, DateTime todayDateOnly) {
    final isCurrentMonth = day.month == month.month && day.year == month.year;
    final isToday = day == todayDateOnly;
    final isSelected = selectedDay != null && day == selectedDay;
    final hasJournal = hasJournalDays.contains(day);
    final AstrologyTag? status;
    if (isCurrentMonth) {
      status = statuses?[day];
    } else {
      status = null;
    }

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
      dayNumberKey: AppCalendarMonthKey.dayNumber(day),
      todayMarkerKey: AppCalendarMonthKey.todayMarker(day),
      journalSelectedItemKey: AppCalendarMonthKey.selectedMarker(day),
      status: status,
      statusMarkerKey: statusMarkerKeyBuilder?.call(day),
      statusSemanticLabel: status == null
          ? null
          : statusSemanticLabelBuilder?.call(day, status),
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
    // Figma `2174:26659`: a nav group (chevron, month, chevron) centred in
    // the header row. The label keeps its natural width (Figma's 184pt group
    // is 16+12+16 chevron slots around a 128pt October label) so longer
    // localized months grow the group, capped by the parent, and wrap
    // rather than clip or shrink.
    return SizedBox(
      key: AppCalendarMonthKey.header,
      width: double.infinity,
      child: Center(
        child: IntrinsicWidth(
          child: Row(
            children: [
              _ChevronButton(
                key: prevMonthKey ?? AppCalendarMonthKey.prevMonth,
                onTap: onPrevMonth,
                turns: 0,
              ),
              Flexible(
                child: Text(
                  DateFormat.yMMMM(
                    Localizations.localeOf(context).toString(),
                  ).format(month),
                  key: AppCalendarMonthKey.monthLabel,
                  textAlign: TextAlign.center,
                  style: context.textTheme.body.text2Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
              ),
              _ChevronButton(
                key: nextMonthKey ?? AppCalendarMonthKey.nextMonth,
                onTap: onNextMonth,
                turns: 0.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({required this.onTap, required this.turns, super.key});

  final VoidCallback onTap;
  final double turns;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      onPressed: onTap,
      variant: .link,
      trailing: RotatedBox(
        quarterTurns: (turns * 4).round(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.r),
          child: Assets.icons.chevronLeft.svg(height: 12.r, width: 12.r),
        ),
      ),
    );
  }
}
