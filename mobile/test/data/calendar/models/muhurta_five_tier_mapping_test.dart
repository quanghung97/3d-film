import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/calendar/models/responses/muhurta_response.dart';

void main() {
  final day = DateTime(2026, 10, 24);
  const tiers = [
    ('HighlySuitable', 'veryLucky'),
    ('Suitable', 'lucky'),
    ('Mixed', 'neutral'),
    ('Caution', 'caution'),
    ('NotRecommended', 'badLuck'),
  ];

  Map<String, dynamic> window(String quality, int hour) => {
    'startTime': '${hour.toString().padLeft(2, '0')}:05',
    'endTime': '${hour.toString().padLeft(2, '0')}:55',
    'quality': quality,
    'infoTags': ['Named hour'],
    'supportiveReasons': ['Purpose-specific support'],
    'cautionReasons': ['Purpose-specific caution'],
  };

  test(
    'retains all five SDK qualities in response order without collapsing',
    () {
      final windows = MuhurtaResponse.fromJson({
        'available': true,
        'windows': [
          for (var index = 0; index < tiers.length; index++)
            window(tiers[index].$1, index + 7),
        ],
      }).toEntities(day);

      expect(windows, hasLength(5));
      expect(windows.map((value) => value.polarity.name), [
        for (final tier in tiers) tier.$2,
      ]);
      for (var index = 0; index < windows.length; index++) {
        final value = windows[index];
        final hour = index + 7;
        expect(value.start, DateTime(2026, 10, 24, hour, 5));
        expect(value.end, DateTime(2026, 10, 24, hour, 55));
        expect(
          value.id,
          '${hour.toString().padLeft(2, '0')}:05-'
          '${hour.toString().padLeft(2, '0')}:55',
        );
        expect(
          value.description,
          'Named hour\n+ Purpose-specific support\n- Purpose-specific caution',
        );
      }
    },
  );

  for (final (quality, polarity) in tiers) {
    test('$quality maps distinctly to $polarity', () {
      final response = MuhurtaWindowResponse.fromJson(window(quality, 9));
      expect(response.toEntity(day).polarity.name, polarity);
      expect(response.toJson()['quality'], quality);
    });
  }

  test('unknown quality retains the existing non-lucky fallback', () {
    expect(
      MuhurtaWindowResponse.fromJson(
        window('FutureQuality', 9),
      ).toEntity(day).polarity.name,
      'badLuck',
    );
  });

  test('unavailable flag does not hide any returned quality', () {
    final windows = MuhurtaResponse.fromJson({
      'available': false,
      'windows': [
        for (var index = 0; index < tiers.length; index++)
          window(tiers[index].$1, index + 7),
      ],
    }).toEntities(day);

    expect(windows.map((value) => value.polarity.name), [
      for (final tier in tiers) tier.$2,
    ]);
  });

  test('local date, midnight and end-of-day interpretation are unchanged', () {
    final windows = MuhurtaResponse.fromJson({
      'available': true,
      'windows': [
        {...window('Mixed', 0), 'startTime': '00:00', 'endTime': '00:15'},
        {...window('Caution', 23), 'startTime': '23:45', 'endTime': '24:00'},
      ],
    }).toEntities(DateTime(2026, 12, 31));

    expect(windows, hasLength(2));
    expect(windows.first.start, DateTime(2026, 12, 31));
    expect(windows.first.end, DateTime(2026, 12, 31, 0, 15));
    expect(windows.last.start, DateTime(2026, 12, 31, 23, 45));
    expect(windows.last.end, DateTime(2027));
  });
}
