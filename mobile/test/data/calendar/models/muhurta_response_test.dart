import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/calendar/models/requests/muhurta_request.dart';
import 'package:lifelight/data/calendar/models/responses/muhurta_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';

/// Trimmed from a real `POST /calendar/muhurta` answer (purpose `Contract`).
Map<String, dynamic> _window({
  String start = '00:00',
  String end = '00:15',
  String quality = 'HighlySuitable',
}) => {
  'startTime': start,
  'endTime': end,
  'quality': quality,
  'supportiveReasons': ['Lunar Strength: house 1 from natal Moon (favorable)'],
  'cautionReasons': ["Day's lunar-mansion lord Mars rules a dusthana house"],
  'infoTags': ['The Midnight Hour'],
};

void main() {
  final day = DateTime(2026, 10, 3);

  test('serializes the request with the engine purpose key and wire mode', () {
    final json = const MuhurtaRequest(
      date: '2026-10-03',
      purpose: MuhurtaPurpose.construction,
      mode: AstrologyMode.western,
      language: 'en',
      currentLatitude: 20.95,
      currentLongitude: 105.76,
      currentTimezone: 'Asia/Ho_Chi_Minh',
    ).toJson();

    expect(json, {
      'date': '2026-10-03',
      'purpose': 'Construction',
      'mode': 'western',
      'language': 'en',
      'currentLatitude': 20.95,
      'currentLongitude': 105.76,
      'currentTimezone': 'Asia/Ho_Chi_Minh',
    });
  });

  test('every purpose serializes to a key the engine recognises', () {
    expect(
      MuhurtaPurpose.values.map(
        (purpose) => MuhurtaRequest(
          date: '',
          purpose: purpose,
          mode: AstrologyMode.vedic,
          language: 'vi',
          currentLatitude: 0,
          currentLongitude: 0,
          currentTimezone: 'UTC',
        ).toJson()['purpose'],
      ),
      unorderedEquals([
        'Weddings',
        'Construction',
        'Grand opening',
        'Long travel',
        'Litigation',
        'Medical treatment',
        'Study',
        'Business',
        'Contract',
        'Finance',
        'Property',
        'Other',
      ]),
    );
  });

  test('maps a window onto the day with its reasons as the description', () {
    final windows = MuhurtaResponse.fromJson({
      'available': true,
      'sunriseTime': '05:48',
      'sunsetTime': '17:43',
      'windows': [_window(start: '10:17', end: '13:02')],
    }).toEntities(day);

    expect(windows, hasLength(1));
    final window = windows.single;
    expect(window.id, '10:17-13:02');
    expect(window.start, DateTime(2026, 10, 3, 10, 17));
    expect(window.end, DateTime(2026, 10, 3, 13, 2));
    expect(window.polarity, CalendarWindowPolarity.veryLucky);
    expect(
      window.description,
      'The Midnight Hour\n'
      '+ Lunar Strength: house 1 from natal Moon (favorable)\n'
      "- Day's lunar-mansion lord Mars rules a dusthana house",
    );
  });

  test('retains mixed windows alongside lucky and warning windows', () {
    final windows = MuhurtaResponse.fromJson({
      'available': true,
      'windows': [
        _window(start: '12:00', quality: 'Caution'),
        _window(start: '09:00', quality: 'Mixed'),
        _window(start: '07:00', quality: 'Suitable'),
      ],
    }).toEntities(day);

    expect(windows.map((window) => window.id), [
      '12:00-00:15',
      '09:00-00:15',
      '07:00-00:15',
    ]);
    expect(windows.map((window) => window.polarity), [
      CalendarWindowPolarity.caution,
      CalendarWindowPolarity.neutral,
      CalendarWindowPolarity.lucky,
    ]);
  });

  test('preserves each known tier and keeps unknown ratings non-lucky', () {
    CalendarWindowPolarity polarityOf(String quality) =>
        MuhurtaResponse.fromJson({
          'available': true,
          'windows': [_window(quality: quality)],
        }).toEntities(day).single.polarity;

    expect(polarityOf('HighlySuitable'), CalendarWindowPolarity.veryLucky);
    expect(polarityOf('Suitable'), CalendarWindowPolarity.lucky);
    expect(polarityOf('Mixed'), CalendarWindowPolarity.neutral);
    expect(polarityOf('Caution'), CalendarWindowPolarity.caution);
    expect(polarityOf('NotRecommended'), CalendarWindowPolarity.badLuck);
    expect(polarityOf('SomethingNew'), CalendarWindowPolarity.badLuck);
  });

  test(
    'keeps returned windows even when the engine marks the day unavailable',
    () {
      final windows = MuhurtaResponse.fromJson({
        'available': false,
        'windows': [_window()],
      }).toEntities(day);

      expect(windows, hasLength(1));
      expect(windows.single.id, '00:00-00:15');
    },
  );

  test('keeps all tags and reasons, including repeats, with tags first', () {
    final window = MuhurtaWindowResponse.fromJson({
      ..._window(),
      'infoTags': ['Named hour', 'Another named hour', 'Named hour'],
      'supportiveReasons': ['Support one', 'Support two', 'Support one'],
      'cautionReasons': ['Caution one', 'Caution two', 'Caution one'],
    }).toEntity(day);

    expect(
      window.description,
      [
        'Named hour',
        'Another named hour',
        'Named hour',
        '+ Support one',
        '+ Support two',
        '+ Support one',
        '- Caution one',
        '- Caution two',
        '- Caution one',
      ].join('\n'),
    );
  });
  test('preserves raw midnight labels and each reason array', () {
    final window = MuhurtaWindowResponse.fromJson({
      ..._window(start: '23:45', end: '24:00'),
      'supportiveReasons': ['Support', 'Support'],
      'cautionReasons': ['Caution'],
      'infoTags': ['Named hour', 'Named hour'],
    }).toEntity(day);
    expect(window.startTime, '23:45');
    expect(window.endTime, '24:00');
    expect(window.end, DateTime(2026, 10, 4));
    expect(window.supportiveReasons, ['Support', 'Support']);
    expect(window.cautionReasons, ['Caution']);
    expect(window.infoTags, ['Named hour', 'Named hour']);
  });

  for (final invalid in ['25:00', '24:01', '12:60', '-1:10', '12:00:00']) {
    test('rejects an invalid Muhurta local clock $invalid', () {
      expect(
        () =>
            MuhurtaWindowResponse.fromJson(_window(end: invalid)).toEntity(day),
        throwsFormatException,
      );
    });
  }
}
