import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_status_display.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/muhurta_purpose_display.dart';

extension CalendarTimeWindowDisplay on CalendarTimeWindow {
  /// The window as Figma writes it, e.g. `10:55 – 11:55`.
  String get timeRange =>
      '${startTime ?? start.toHHMM} – ${endTime ?? end.toHHMM}';

  /// Names the window's Muhurta rating for screen readers and quotes.
  String polarityLabel(AppLocalizations l10n) => switch (polarity) {
    CalendarWindowPolarity.veryLucky => l10n.calendarWindowVeryLucky,
    CalendarWindowPolarity.lucky => l10n.calendarWindowLucky,
    CalendarWindowPolarity.neutral => l10n.calendarWindowNeutral,
    CalendarWindowPolarity.caution => l10n.calendarWindowCaution,
    CalendarWindowPolarity.badLuck => l10n.calendarWindowBadLuck,
  };
}

extension CalendarTimeWindowsAskQuote on List<CalendarTimeWindow> {
  /// A bounded time/status quote. Personal intervals take priority over hours.
  String askPriestQuote({
    required DateTime day,
    required AppLocalizations l10n,
    CalendarDaySummary? summary,
    MuhurtaPurpose purpose = MuhurtaPurpose.fallback,
    String? timezone,
  }) {
    final lines = [
      day.toDDMMYYYY,
      purpose.label(l10n),
      if (timezone != null && timezone.isNotEmpty) timezone,
      if (summary != null) ...[
        l10n.calendarPersonalPhases,
        for (final phase in summary.dayTags) phase.calendarPhaseLabel(l10n),
        l10n.calendarPersonalIntervals,
      ],
    ];
    final periods =
        summary?.personalPeriods ?? const <PersonalCalendarPeriod>[];
    for (var index = 0; index < periods.length; index++) {
      final period = periods[index];
      final line =
          '${period.startTime} – ${period.endTime} · ${period.tag.calendarLabel(l10n)}';
      final remaining = periods.length - index - 1;
      final candidate = [
        ...lines,
        line,
        if (remaining > 0) l10n.calendarQuoteOmittedIntervals(remaining),
        l10n.calendarMuhurtaWindows,
        if (isNotEmpty) l10n.calendarQuoteOmittedHours(length),
      ].join('\n');
      if (candidate.length > CreateConversationInput.maxQuoteLength) {
        lines.add(l10n.calendarQuoteOmittedIntervals(periods.length - index));
        break;
      }
      lines.add(line);
    }
    lines.add(l10n.calendarMuhurtaWindows);
    for (var index = 0; index < length; index++) {
      final window = this[index];
      final line = '${window.timeRange} · ${window.polarityLabel(l10n)}';
      final remaining = length - index - 1;
      final candidate = [
        ...lines,
        line,
        if (remaining > 0) l10n.calendarQuoteOmittedHours(remaining),
      ].join('\n');
      if (candidate.length > CreateConversationInput.maxQuoteLength) {
        lines.add(l10n.calendarQuoteOmittedHours(length - index));
        break;
      }
      lines.add(line);
    }
    return lines.join('\n');
  }
}
