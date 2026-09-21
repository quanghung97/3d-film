import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_calendar_month.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_entry_calendar_card.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Time Wheel tab (G-13): month calendar plus the selected day's entries.
class JournalCalendarView extends StatelessWidget {
  const JournalCalendarView({
    required this.month,
    required this.calendarDays,
    required this.selectedDay,
    required this.dayEntriesStatus,
    required this.dayEntries,
    required this.onDaySelected,
    required this.onPrevMonth,
    required this.onNextMonth,
    super.key,
  });

  final DateTime month;
  final List<JournalCalendarDay> calendarDays;
  final DateTime? selectedDay;
  final AppBlocStatus dayEntriesStatus;
  final List<JournalEntry> dayEntries;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    final hasJournalDays = calendarDays
        .where((d) => d.hasJournal)
        .map(_parseDay)
        .whereType<DateTime>()
        .toSet();

    return SingleChildScrollView(
      // Figma `341:10344`: every element in this tab spans x=16..374 — the
      // panel, the day label and the entry cards all sit inside a 16dp
      // gutter rather than bleeding to the screen edge.
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Figma `363:12018` wraps the grid in DialogBg (`720:9110`) — the
          // parchment panel. Without it the month sits on the bare starfield
          // and the dark day numbers are hard to read, the same way the entry
          // cards were before they got their paper fill.
          Stack(
            children: [
              const Positioned.fill(child: AppDialogBg()),
              // Figma `341:10344`: the panel spans y=217..543 around content
              // at y=233..498 — 16dp of inset above and 45dp below, and 16dp
              // in from each edge (x=32 inside a panel starting at x=16).
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 45.h),
                child: AppCalendarMonth(
                  key: NavJournalKey.calendarMonth,
                  month: month,
                  hasJournalDays: hasJournalDays,
                  selectedDay: selectedDay,
                  onDaySelected: onDaySelected,
                  onPrevMonth: onPrevMonth,
                  onNextMonth: onNextMonth,
                  prevMonthKey: NavJournalKey.calendarPrevMonth,
                  nextMonthKey: NavJournalKey.calendarNextMonth,
                  dayKeyBuilder: NavJournalKey.calendarDay,
                  weekdayLabels: [
                    l10n.journalCalendarWeekdaySu,
                    l10n.journalCalendarWeekdayMo,
                    l10n.journalCalendarWeekdayTu,
                    l10n.journalCalendarWeekdayWe,
                    l10n.journalCalendarWeekdayTh,
                    l10n.journalCalendarWeekdayFr,
                    l10n.journalCalendarWeekdaySa,
                  ],
                ),
              ),
            ],
          ),
          // Figma `341:10344`: the panel ends at y=543 and
          // `date-preview-section` starts at y=606.
          SizedBox(height: 63.h),
          if (selectedDay != null) _buildDayEntries(context, l10n, colors),
        ],
      ),
    );
  }

  Widget _buildDayEntries(
    BuildContext context,
    AppLocalizations l10n,
    AppColors colors,
  ) {
    if (dayEntriesStatus.isLoading) {
      return const Center(child: AppCircularProgress(size: 24));
    }
    if (dayEntries.isEmpty) {
      return Text(
        l10n.journalCalendarDayEntriesEmpty,
        key: NavJournalKey.calendarDayEntriesEmpty,
        style: context.textTheme.body.text4Intrinsic.copyWith(
          color: colors.text.base.whiteSecondary,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Figma `341:10344` labels the selected day above its entries
        // (`date-preview-section` y=606, card at y=638 — a 32dp gap).
        Text(
          selectedDay!.toStringWithPattern(
            locale: Localizations.localeOf(context),
            patterns: 'MMM d, yyyy',
          ),
          key: NavJournalKey.calendarDayLabel,
          style: context.textTheme.body.text4Medium.copyWith(
            color: colors.text.base.white,
          ),
        ),
        // Figma: the label ends at y=626 and the card starts at y=638.
        SizedBox(height: AppSpacing.md),
        for (final entry in dayEntries) ...[
          JournalEntryCalendarCard(
            key: NavJournalKey.entryCard(entry.id),
            entry: entry,
          ),
          SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  DateTime? _parseDay(JournalCalendarDay day) {
    final parts = day.day.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final dayOfMonth = int.tryParse(parts[2]);
    if (year == null || month == null || dayOfMonth == null) return null;
    return DateTime(year, month, dayOfMonth);
  }
}
