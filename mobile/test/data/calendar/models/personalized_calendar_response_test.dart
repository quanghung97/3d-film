import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/calendar/models/requests/personalized_calendar_request.dart';
import 'package:lifelight/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';

Map<String, dynamic> _phase(
  String tag,
  String start,
  String end,
  String startAt,
  String endAt,
) => {
  'tag': tag,
  'startTime': start,
  'endTime': end,
  'startAt': startAt,
  'endAt': endAt,
};

Map<String, dynamic> _period(String tag, String start, String end) => {
  'tag': tag,
  'startTime': start,
  'endTime': end,
  'moonSign': 'Aries',
  'nakshatra': 'Ashwini',
  'nakshatraLord': 'Ketu',
  'lunarMansion': '',
  'mansionLord': '',
  'personal': {
    'taraBala': <String, dynamic>{'taraName': 'Janma', 'nature': 'neutral'},
    'chandraBala': {'houseFromNatalMoon': 1, 'favorable': true},
    'supportive': ['Support one', 'Support one'],
    'cautions': ['Caution one'],
    'explanation': 'Complete explanation',
  },
};

Map<String, dynamic> _day({String date = '2026-11-01'}) => {
  'date': date,
  'dayTags': [
    _phase(
      'supportive',
      '00:00:00',
      '01:40:00',
      '2026-11-01T00:00:00-04:00',
      '2026-11-01T01:40:00-04:00',
    ),
    _phase(
      'caution',
      '01:40:00',
      '01:20:00',
      '2026-11-01T01:40:00-04:00',
      '2026-11-01T01:20:00-05:00',
    ),
    _phase(
      'supportive',
      '01:20:00',
      '24:00:00',
      '2026-11-01T01:20:00-05:00',
      '2026-11-02T00:00:00-05:00',
    ),
  ],
  'personalPeriods': [
    _period('supportive', '00:00:00', '01:40:00'),
    _period('caution', '01:40:00', '01:20:00'),
    _period('neutral', '01:20:00', '12:00:00'),
    _period('supportive', '12:00:00', '24:00:00'),
  ],
};

PersonalizedCalendarResponse _parse(Map<String, dynamic> day) =>
    PersonalizedCalendarResponse.fromJson({
      'days': [day],
    });

void main() {
  for (final count in [1, 2, 3]) {
    test('retains $count chronological representative phases', () {
      final source = _day();
      source['dayTags'] = (source['dayTags'] as List).take(count).toList();
      final mapped = _parse(source).toEntities().single;
      expect(mapped.dayTags, hasLength(count));
      expect(mapped.personalPeriods, hasLength(4));
    });
  }
  test('retains required summary phases and all raw intervals on the wire', () {
    final source = _day();
    final serialized = _parse(source).days.single.toJson();
    expect(serialized['dayTags'], source['dayTags']);
    expect(serialized['personalPeriods'], source['personalPeriods']);
    expect(serialized.containsKey('personal'), isFalse);
  });

  test('maps repeated phases in response order with exact DST offsets', () {
    final day = _parse(_day()).toEntities().single;
    expect(day.date, DateTime(2026, 11));
    expect(day.dayTags.map((phase) => phase.tag), [
      AstrologyTag.supportive,
      AstrologyTag.caution,
      AstrologyTag.supportive,
    ]);
    final phase = day.dayTags[1];
    expect(phase.startTime, '01:40:00');
    expect(phase.endTime, '01:20:00');
    expect(phase.startAt, '2026-11-01T01:40:00-04:00');
    expect(phase.endAt, '2026-11-01T01:20:00-05:00');
    expect(
      DateTime.parse(phase.endAt).difference(DateTime.parse(phase.startAt)),
      const Duration(minutes: 40),
    );
    expect(day.dayTags.last.endTime, '24:00:00');
  });

  test('maps every interval and nested factors without deriving tags', () {
    final source = _day();
    final day = _parse(source).toEntities().single;
    expect(day.personalPeriods, hasLength(4));
    final period = day.personalPeriods[2];
    expect(period.tag, AstrologyTag.neutral);
    expect(period.moonSign, 'Aries');
    expect(period.nakshatra, 'Ashwini');
    expect(period.nakshatraLord, 'Ketu');
    expect(period.lunarMansion, '');
    expect(period.mansionLord, '');
    expect(period.personal.taraBala.taraName, 'Janma');
    expect(period.personal.taraBala.nature, TaraNature.neutral);
    expect(period.personal.chandraBala.houseFromNatalMoon, 1);
    expect(period.personal.chandraBala.favorable, isTrue);
    expect(period.personal.supportive, ['Support one', 'Support one']);
    expect(period.personal.cautions, ['Caution one']);
    expect(period.personal.explanation, 'Complete explanation');
    expect(day.personalPeriods.last.endTime, '24:00:00');
  });

  for (final field in ['dayTags', 'personalPeriods']) {
    for (final value in [null, 'missing']) {
      test('rejects $value required $field without a legacy fallback', () {
        final source = _day();
        if (value == 'missing') {
          source.remove(field);
        } else {
          source[field] = null;
        }
        source['personal'] = {'tag': 'supportive'};
        expect(() => _parse(source), throwsA(isA<Object>()));
      });
    }
    test('rejects an unknown required tag in $field', () {
      final source = _day();
      (source[field] as List<Map<String, dynamic>>).first['tag'] = 'ecstatic';
      expect(() => _parse(source), throwsArgumentError);
    });
  }

  test('maps western mansion fields and preserves empty Vedic fields', () {
    final source = _day();
    final period =
        (source['personalPeriods'] as List<Map<String, dynamic>>).first;
    period.addAll(<String, dynamic>{
      'nakshatra': '',
      'nakshatraLord': '',
      'lunarMansion': 'The Fertile One',
      'mansionLord': 'Venus',
    });
    final mapped = _parse(source).toEntities().single;
    final result = mapped.personalPeriods.first;
    expect(result.nakshatra, '');
    expect(result.nakshatraLord, '');
    expect(result.lunarMansion, 'The Fertile One');
    expect(result.mansionLord, 'Venus');
  });

  test('rejects malformed factors and unknown Tara nature', () {
    for (final replacement in ['future-nature', null]) {
      final source = _day();
      final period =
          (source['personalPeriods'] as List<Map<String, dynamic>>).first;
      final personal = period['personal'] as Map<String, dynamic>;
      final tara = personal['taraBala'] as Map<String, dynamic>;
      tara['nature'] = replacement;
      expect(() => _parse(source), throwsA(isA<Object>()));
    }
  });

  test('preserves neutral Tara and unknown Chandra house zero', () {
    final source = _day();
    final period =
        (source['personalPeriods'] as List<Map<String, dynamic>>).first;
    final personal = period['personal'] as Map<String, dynamic>;
    personal['chandraBala'] = <String, dynamic>{
      'houseFromNatalMoon': 0,
      'favorable': false,
    };
    final mapped = _parse(source).toEntities().single.personalPeriods.first;
    expect(mapped.personal.taraBala.nature, TaraNature.neutral);
    expect(mapped.personal.chandraBala.houseFromNatalMoon, 0);
    expect(mapped.personal.chandraBala.favorable, isFalse);
    expect(mapped.tag, AstrologyTag.supportive);
  });

  for (final field in [
    'taraBala',
    'chandraBala',
    'supportive',
    'cautions',
    'explanation',
  ]) {
    test('rejects missing required personal factor $field', () {
      final source = _day();
      final period =
          (source['personalPeriods'] as List<Map<String, dynamic>>).first;
      (period['personal'] as Map<String, dynamic>).remove(field);
      expect(() => _parse(source), throwsA(isA<TypeError>()));
    });
  }

  test('request serializes mode, language and optional timezone', () {
    const request = PersonalizedCalendarRequest(
      from: '2026-10-01',
      to: '2026-10-31',
      mode: AstrologyMode.vedic,
      language: 'vi',
      currentTimezone: 'Asia/Tokyo',
    );
    expect(request.toJson(), {
      'from': '2026-10-01',
      'to': '2026-10-31',
      'mode': 'vedic',
      'language': 'vi',
      'currentTimezone': 'Asia/Tokyo',
    });
    expect(
      request
          .copyWith(currentTimezone: null)
          .toJson()
          .containsKey('currentTimezone'),
      isFalse,
    );
  });

  for (final bad in [
    '2026-02-29',
    '2026-02-31',
    '2026-13-01',
    '2026-10-03T10:00:00Z',
    '2026-10-03 10:00',
    '20261003',
    '2026-1-3',
    'tomorrow',
    '',
  ]) {
    test('rejects the non date-only value "$bad"', () {
      expect(() => _parse(_day(date: bad)).toEntities(), throwsFormatException);
    });
  }
}
