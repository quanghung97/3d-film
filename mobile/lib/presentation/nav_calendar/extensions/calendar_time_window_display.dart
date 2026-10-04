import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

extension CalendarTimeWindowDisplay on CalendarTimeWindow {
  /// The window as Figma writes it, e.g. `10:55 – 11:55`.
  String get timeRange => '${start.toHHMM} – ${end.toHHMM}';

  /// Names whether the window is lucky, for screen readers and quotes.
  String polarityLabel(AppLocalizations l10n) => switch (polarity) {
    CalendarWindowPolarity.lucky => l10n.calendarWindowLucky,
    CalendarWindowPolarity.badLuck => l10n.calendarWindowBadLuck,
  };
}

extension CalendarTimeWindowsAskQuote on List<CalendarTimeWindow> {
  /// What Ask Priest quotes: the [day], then one line per window.
  String askPriestQuote({
    required DateTime day,
    required AppLocalizations l10n,
  }) => [
    day.toDDMMYYYY,
    for (final window in this)
      '${window.timeRange} · ${window.polarityLabel(l10n)}: '
          '${window.description}',
  ].join('\n');
}
