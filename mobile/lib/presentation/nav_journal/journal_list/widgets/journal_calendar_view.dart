import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_calendar_month/app_calendar_month.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_entry_list_card.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_load_failed.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Time Wheel tab (G-13): month calendar plus the selected day's entries.
class JournalCalendarView extends StatelessWidget {
  const JournalCalendarView({
    required this.month,
    required this.calendarDays,
    required this.calendarStatus,
    required this.selectedDay,
    required this.dayEntriesStatus,
    required this.dayEntries,
    required this.onDaySelected,
    required this.onRetryCalendar,
    required this.onPrevMonth,
    required this.onNextMonth,
    super.key,
  });

  final DateTime month;
  final List<JournalCalendarDay> calendarDays;
  final AppBlocStatus calendarStatus;
  final DateTime? selectedDay;
  final AppBlocStatus dayEntriesStatus;
  final List<JournalEntry> dayEntries;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onRetryCalendar;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    // The month grid is meaningless without its markers, so a failed load
    // replaces it outright rather than drawing an empty calendar that looks
    // like a month with no entries.
    if (calendarStatus.isFailure) {
      return JournalLoadFailed(
        key: NavJournalKey.calendarError,
        message: l10n.journalLoadFailedMessage,
        retryLabel: l10n.journalRetryCta,
        retryButtonKey: NavJournalKey.calendarRetryButton,
        onRetry: onRetryCalendar,
      );
    }

    final hasJournalDays = calendarDays
        .where((d) => d.hasJournal)
        .map(_parseDay)
        .whereType<DateTime>()
        .toSet();

    return SingleChildScrollView(
      // Figma `341:10344`: every element in this tab spans x=16..374 — the
      // panel, the day label and the entry cards all sit inside a 16dp
      // gutter rather than bleeding to the screen edge.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Figma `363:12018` wraps the grid in DialogBg (`720:9110`) — the
          // parchment panel. Without it the month sits on the bare starfield
          // and the dark day numbers are hard to read, the same way the entry
          // cards were before they got their paper fill.
          AppCalendarMonth(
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
          ),
          // Figma `341:10344`: the panel ends at y=543 and
          // `date-preview-section` starts at y=606.
          SizedBox(height: 63.h),
          if (selectedDay != null) _buildDayEntries(context, l10n, colors),
        ],
      ),
    );
  }

  /// Figma `341:10344` labels the selected day above its entries
  /// (`date-preview-section` y=606, card at y=638 — a 32dp gap). Shared by the
  /// populated and empty branches so both carry the same heading.
  Widget _dayLabel(BuildContext context, AppColors colors) => Text(
    selectedDay!.toStringWithPattern(
      locale: Localizations.localeOf(context),
      patterns: 'MMM d, yyyy',
    ),
    key: NavJournalKey.calendarDayLabel,
    style: context.textTheme.body.text4Medium.copyWith(
      color: colors.text.base.white,
    ),
  );

  Widget _buildDayEntries(
    BuildContext context,
    AppLocalizations l10n,
    AppColors colors,
  ) {
    if (dayEntriesStatus.isLoading) {
      return const Center(child: AppCircularProgress(size: 24));
    }
    // Before the empty check: a failed day read leaves `dayEntries` empty too,
    // and telling the user "no entries on this day" when we simply could not
    // fetch them is a lie they cannot act on.
    if (dayEntriesStatus.isFailure) {
      return JournalLoadFailed(
        key: NavJournalKey.calendarError,
        message: l10n.journalLoadFailedMessage,
        retryLabel: l10n.journalRetryCta,
        retryButtonKey: NavJournalKey.calendarRetryButton,
        onRetry: () => onDaySelected(selectedDay!),
      );
    }
    if (dayEntries.isEmpty) {
      // Named for the selected day, not the whole journal: the generic
      // "your journal is waiting" copy reads as though nothing was ever
      // written, which is wrong — and alarming — for a user who has entries
      // on other days and simply tapped a quiet one.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _dayLabel(context, colors),
          SizedBox(height: AppSpacing.md),
          Text(
            l10n.journalCalendarDayEmpty,
            key: NavJournalKey.calendarDayEntriesEmpty,
            style: context.textTheme.body.text4.copyWith(
              color: colors.text.base.white,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _dayLabel(context, colors),
        // Figma: the label ends at y=626 and the card starts at y=638.
        SizedBox(height: AppSpacing.md),
        for (final entry in dayEntries) ...[
          JournalEntryListCard(
            key: NavJournalKey.entryCard(entry.id),
            entry: entry,
            onTap: () => onOpenEntry(context, entry),
          ),
          SizedBox(height: AppSpacing.md),
        ],
        SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  void onOpenEntry(BuildContext context, JournalEntry entry) {
    context.push(Routes.journalDetail, extra: entry);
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
