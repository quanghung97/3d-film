import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_time_window_display.dart';

void main() {
  late AppLocalizations en;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  final lucky = CalendarTimeWindow(
    id: 'w1',
    start: DateTime(2026, 10, 24, 10, 55),
    end: DateTime(2026, 10, 24, 11, 55),
    polarity: CalendarWindowPolarity.lucky,
    description: 'Good for setting out.',
  );
  final unlucky = CalendarTimeWindow(
    id: 'w2',
    start: DateTime(2026, 10, 24, 13, 40),
    end: DateTime(2026, 10, 24, 14, 5),
    polarity: CalendarWindowPolarity.badLuck,
    description: 'Hold off on contracts.',
  );

  test('a window reads as a 24-hour range with an en dash', () {
    expect(lucky.timeRange, '10:55 – 11:55');
    expect(unlucky.timeRange, '13:40 – 14:05');
  });

  test('a window names its polarity in the reader\'s language', () {
    expect(lucky.polarityLabel(en), en.calendarWindowLucky);
    expect(unlucky.polarityLabel(en), en.calendarWindowBadLuck);
  });

  test('the Ask Priest quote names the day and every window on it', () {
    final quote = [
      lucky,
      unlucky,
    ].askPriestQuote(day: DateTime(2026, 10, 24), l10n: en);

    expect(
      quote,
      '24/10/2026\n'
      '10:55 – 11:55 · ${en.calendarWindowLucky}: Good for setting out.\n'
      '13:40 – 14:05 · ${en.calendarWindowBadLuck}: Hold off on contracts.',
    );
  });
}
