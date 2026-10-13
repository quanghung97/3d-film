import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/astrology/models/responses/partner_chart_result_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';

void main() {
  test('maps a Vedic PartnerChartResult and its typed chart values', () {
    final result = PartnerChartResultResponse.fromJson(_vedicJson());

    expect(result, isA<VedicPartnerChartResultResponse>());
    expect(result.mode, AstrologyMode.vedic);

    final entity = result.toEntity() as VedicPartnerChartResult;
    final birthInfo = entity.birthInfo!;
    final ascendant = entity.ascendant!;
    final house = entity.houses!.single;
    final planet = house.planets!.single;
    expect(birthInfo.gender, SynastryProfileGender.male);
    expect(ascendant.sign, ZodiacSign.leo);
    expect(planet.planet, AstrologyPlanet.sun);
    expect(planet.motion, PartnerChartPlanetMotion.retrograde);
    expect(
      entity.dasha!.vimshottariDasha!.mahadashas!.single['lord'],
      'Saturn',
    );
    expect(entity.varga?['D9']?['Sun']?.sign, ZodiacSign.aries);
  });

  test('maps a Western PartnerChartResult and keeps raw provider payloads', () {
    final result = PartnerChartResultResponse.fromJson(_westernJson());

    expect(result, isA<WesternPartnerChartResultResponse>());
    final entity = result.toEntity() as WesternPartnerChartResult;
    final birthInfo = entity.birthInfo!;
    final ascendant = entity.ascendant!;
    final house = entity.houses!.single;
    final planet = house.planets!.single;

    expect(entity.mode, AstrologyMode.western);
    expect(birthInfo.gender, SynastryProfileGender.female);
    expect(ascendant.mansionLord, AstrologyPlanet.moon);
    expect(planet.maturityStage, 'adult');
    expect(entity.period!.planetaryPeriods!.currentPeriod?['lord'], 'Moon');
    expect(entity.harmonicCharts?['H1']?['Sun']?['sign'], 'Aries');
  });

  test(
    'maps Western North Node and South Node without losing their identity',
    () {
      for (final entry in {
        'North Node': AstrologyPlanet.rahu,
        'South Node': AstrologyPlanet.ketu,
      }.entries) {
        final response = WesternPartnerChartPlanetResponse.fromJson({
          'planet': entry.key,
          'sign': 'Leo',
          'degree': '14°26′',
        });
        expect(response.toEntity().planet, entry.value);
      }
    },
  );

  test('uses safe unknown fallbacks for additive planet and sign values', () {
    final json = _vedicJson();
    final houses = json['houses'] as List<dynamic>;
    final jsonHouse = houses.single as Map<String, dynamic>;
    final jsonPlanet =
        (jsonHouse['planets'] as List<dynamic>).single as Map<String, dynamic>;
    jsonHouse['sign'] = 'Future Sign';
    jsonPlanet['planet'] = 'Future Planet';

    final entity =
        PartnerChartResultResponse.fromJson(json).toEntity()
            as VedicPartnerChartResult;

    final house = entity.houses!.single;
    final planet = house.planets!.single;
    expect(house.sign, ZodiacSign.unknown);
    expect(planet.planet, AstrologyPlanet.unknown);
  });

  test(
    'ignores obsolete birth-info orientation values without parsing them',
    () {
      final response = PartnerChartBirthInfoResponse.fromJson({
        ..._birthInfo(gender: 'other'),
        'sexualOrientation': 'retired-value',
      });
      expect(response.toEntity().gender, SynastryProfileGender.other);
      expect(response.toJson(), isNot(contains('sexualOrientation')));
    },
  );

  test('keeps optional chart data nullable when the payload is sparse', () {
    final result = PartnerChartResultResponse.fromJson({'mode': 'vedic'});

    final entity = result.toEntity() as VedicPartnerChartResult;
    expect(entity.isEnrichment, isNull);
    expect(entity.birthInfo, isNull);
    expect(entity.moonLongitude, isNull);
    expect(entity.ascendant, isNull);
    expect(entity.houses, isNull);
    expect(entity.dasha, isNull);
    expect(entity.varga, isNull);
  });
}

Map<String, dynamic> _birthInfo({
  String gender = 'male',
  String? sexualOrientation,
}) => {
  'date': '1990-05-15',
  'time': '10:30:00',
  'place': 'Hanoi',
  'latitude': 21.0285,
  'longitude': 105.8542,
  'timezone': 'Asia/Ho_Chi_Minh',
  'gender': gender,
  'sexualOrientation': sexualOrientation,
};

Map<String, dynamic> _vedicJson() => {
  'mode': 'vedic',
  'isEnrichment': false,
  'birthInfo': _birthInfo(),
  'moonLongitude': 123.45,
  'ascendant': {
    'degree': '12°30\'00"',
    'sign': 'Leo',
    'nakshatra': 'Magha',
    'nakshatraLord': 'Ketu',
    'pada': 2,
  },
  'houses': [
    {
      'house': 1,
      'sanskrit': 'Tanu',
      'meaning': 'Self',
      'sign': 'Leo',
      'houseLord': 'Sun',
      'planets': [
        {
          'planet': 'Sun',
          'sign': 'Leo',
          'degree': '15°00\'00"',
          'motion': 'R',
          'speed': '1.0',
          'status': 'own_sign',
          'statusCategory': 'strong',
          'isCombust': false,
          'combustType': null,
          'sunDistance': 0,
          'sanskrit': 'Surya',
          'nakshatra': 'Magha',
          'nakshatraLord': 'Ketu',
          'pada': 2,
          'avastha': 'bal',
          'isVargottama': true,
        },
      ],
      'aspectedBy': [
        {'planet': 'Saturn', 'houseCount': 3, 'strength': 'full'},
      ],
      'ascendant': 'Lagna',
      'ascendantSign': 'Leo',
      'ascendantNakshatra': 'Magha',
      'ascendantNakshatraLord': 'Ketu',
      'ascendantPada': 2,
    },
  ],
  'dasha': {
    'vimshottariDasha': {
      'currentDasha': {'lord': 'Venus'},
      'mahadashas': [
        {'lord': 'Saturn', 'start': '2020-01-01'},
      ],
    },
  },
  'varga': {
    'D9': {
      'Sun': {'sign': 'Aries', 'signIndex': 1, 'houseFromLagna': 9},
    },
  },
};

Map<String, dynamic> _westernJson() => {
  'mode': 'western',
  'isEnrichment': true,
  'birthInfo': _birthInfo(gender: 'female', sexualOrientation: 'bisexual'),
  'moonLongitude': null,
  'ascendant': {
    'degree': '4°00\'00"',
    'sign': 'Aries',
    'lunarMansion': 'Ashwini',
    'mansionLord': 'Moon',
    'mansionQuarter': 1,
  },
  'houses': [
    {
      'house': 1,
      'meaning': 'Self',
      'sign': 'Aries',
      'houseLord': 'Mars',
      'planets': [
        {
          'planet': 'Moon',
          'sign': 'Aries',
          'degree': '10°00\'00"',
          'motion': 'D',
          'speed': '13.2',
          'status': 'direct',
          'statusCategory': 'normal',
          'isCombust': false,
          'combustType': null,
          'sunDistance': 90,
          'lunarMansion': 'Ashwini',
          'mansionLord': 'Ketu',
          'mansionQuarter': 1,
          'maturityStage': 'adult',
          'isChartConsistent': true,
        },
      ],
      'aspectedBy': [],
      'ascendant': 'Ascendant',
      'ascendantSign': 'Aries',
      'ascendantMansion': 'Ashwini',
      'ascendantMansionLord': 'Ketu',
      'ascendantQuarter': 1,
    },
  ],
  'period': {
    'planetaryPeriods': {
      'currentPeriod': {'lord': 'Moon'},
      'majorPeriods': [
        {'lord': 'Sun', 'start': '2026-01-01'},
      ],
    },
  },
  'harmonicCharts': {
    'H1': {
      'Sun': {'sign': 'Aries'},
    },
  },
};
