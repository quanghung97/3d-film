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

  test(
    'all five ratings have distinct localized names and quote lines',
    () async {
      final vi = await AppLocalizations.delegate.load(const Locale('vi'));
      final windows = [
        for (final polarity in CalendarWindowPolarity.values)
          CalendarTimeWindow(
            id: polarity.name,
            start: DateTime(2026, 10, 24, 0, 5),
            end: DateTime(2026, 10, 24, 0, 55),
            polarity: polarity,
            description: 'Purpose-specific meaning.',
          ),
      ];
      expect(windows.map((window) => window.polarityLabel(en)), [
        'Very lucky hour',
        'Lucky hour',
        'Neutral hour',
        'Caution hour',
        'Unlucky hour',
      ]);
      expect(windows.map((window) => window.polarityLabel(vi)), [
        'Giờ rất tốt',
        'Giờ tốt',
        'Giờ trung tính',
        'Giờ cần thận trọng',
        'Giờ xấu',
      ]);
      expect(
        windows.askPriestQuote(day: DateTime(2026, 10, 24), l10n: en),
        '24/10/2026\n'
        '00:05 – 00:55 · Very lucky hour: Purpose-specific meaning.\n'
        '00:05 – 00:55 · Lucky hour: Purpose-specific meaning.\n'
        '00:05 – 00:55 · Neutral hour: Purpose-specific meaning.\n'
        '00:05 – 00:55 · Caution hour: Purpose-specific meaning.\n'
        '00:05 – 00:55 · Unlucky hour: Purpose-specific meaning.',
      );
    },
  );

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
