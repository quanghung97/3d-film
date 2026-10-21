import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import '../../../support/calendar_phase_fixtures.dart';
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

  test(
    'bounded quote retains every raw interval after phase compression',
    () async {
      for (final locale in ['en', 'vi']) {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        final quote = List.generate(20, (_) => lucky).askPriestQuote(
          day: DateTime(2026, 10, 24),
          l10n: l10n,
          summary: calendarMultiPhaseFixture(DateTime(2026, 10, 24)),
        );
        expect(quote.length, lessThanOrEqualTo(500));
        for (final range in [
          '00:00:00 – 06:00:00',
          '06:00:00 – 12:00:00',
          '12:00:00 – 18:00:00',
          '18:00:00 – 24:00:00',
        ]) {
          expect(quote, contains(range));
        }
        expect(quote, isNot(contains('Original explanation')));
        expect(
          quote,
          contains(
            locale == 'en' ? 'time windows omitted' : 'khung giờ được lược bớt',
          ),
        );
      }
    },
  );

  test('unusually many intervals produce an explicit bounded quote', () async {
    for (final locale in ['en', 'vi']) {
      final l10n = await AppLocalizations.delegate.load(Locale(locale));
      final source = calendarMultiPhaseFixture(DateTime(2026, 10, 24));
      final quote = [lucky].askPriestQuote(
        day: source.date,
        l10n: l10n,
        summary: CalendarDaySummary(
          date: source.date,
          dayTags: source.dayTags,
          personalPeriods: List.generate(
            20,
            (_) => source.personalPeriods.first,
          ),
        ),
      );
      expect(quote.length, lessThanOrEqualTo(500));
      expect(
        quote,
        contains(
          locale == 'en'
              ? 'intervals omitted'
              : 'khoảng thời gian được lược bớt',
        ),
      );
    }
  });

  test(
    'original Muhurta midnight endpoint stays 24:00 in display and quote',
    () {
      final window = CalendarTimeWindow(
        id: 'midnight',
        start: DateTime(2026, 10, 24, 23, 35),
        end: DateTime(2026, 10, 25),
        startTime: '23:35',
        endTime: '24:00',
        polarity: CalendarWindowPolarity.caution,
        description: 'Final hour',
      );
      expect(window.timeRange, '23:35 – 24:00');
      expect(
        [window].askPriestQuote(day: DateTime(2026, 10, 24), l10n: en),
        contains('23:35 – 24:00'),
      );
    },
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
        'Less suitable hour',
      ]);
      expect(windows.map((window) => window.polarityLabel(vi)), [
        'Giờ rất tốt',
        'Giờ tốt',
        'Giờ trung tính',
        'Giờ cần thận trọng',
        'Giờ chưa phù hợp',
      ]);
      expect(
        windows.askPriestQuote(day: DateTime(2026, 10, 24), l10n: en),
        '24/10/2026\n${en.calendarPurposeFinance}\n${en.calendarMuhurtaWindows}\n'
        '00:05 – 00:55 · Very lucky hour\n'
        '00:05 – 00:55 · Lucky hour\n'
        '00:05 – 00:55 · Neutral hour\n'
        '00:05 – 00:55 · Caution hour\n'
        '00:05 – 00:55 · Less suitable hour',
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
      '24/10/2026\n${en.calendarPurposeFinance}\n${en.calendarMuhurtaWindows}\n'
      '10:55 – 11:55 · ${en.calendarWindowLucky}\n'
      '13:40 – 14:05 · ${en.calendarWindowBadLuck}',
    );
  });
}
