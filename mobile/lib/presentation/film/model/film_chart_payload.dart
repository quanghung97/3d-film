import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';

/// Privacy-safe chart data consumed by the Film web scene.
final class FilmChartPayload {
  FilmChartPayload._({
    required this.mode,
    required this.locale,
    required this.referenceDate,
    required this.birthTimeVerified,
    required this.opening,
    required this.ascendant,
    required this.bodies,
    required this.houses,
    required this.aspects,
    required this.lifePeriods,
  });

  factory FilmChartPayload.fromChart({
    required PartnerChartResult chart,
    required bool birthTimeVerified,
    required String locale,
    required DateTime referenceDate,
    DateTime? birthDate,
    int? birthHour,
    int? birthMinute,
    String? birthTimezone,
    double? birthLatitude,
    double? birthLongitude,
  }) {
    final bodies = <Map<String, Object?>>[];
    final seenPlanets = <AstrologyPlanet>{};
    for (final (houseNumber, planet) in _positionedPlanets(chart)) {
      final identity = planet.planet;
      final sign = filmSignWireValue(planet.sign);
      if (identity == null ||
          identity == AstrologyPlanet.unknown ||
          sign == null ||
          !seenPlanets.add(identity)) {
        continue;
      }
      final planetName = _filmPlanetWireValue(identity, chart.mode)!;
      bodies.add({
        'id': identity.wireValue.toLowerCase(),
        'planet': planetName,
        'sign': sign,
        if (planet.degree != null) 'degree': planet.degree,
        if (birthTimeVerified && planet is VedicPartnerChartPlanet) ...{
          if (planet.nakshatra != null) 'nakshatra': planet.nakshatra,
          if (planet.pada != null) 'pada': planet.pada,
        },
        if (birthTimeVerified && planet is WesternPartnerChartPlanet) ...{
          if (planet.lunarMansion != null) 'nakshatra': planet.lunarMansion,
          if (planet.mansionQuarter != null) 'pada': planet.mansionQuarter,
        },
        if (birthTimeVerified && _validHouseNumber(houseNumber))
          'houseNumber': houseNumber,
        if (planet.motion != null) 'motion': planet.motion!.name,
        if (planet.speed != null) 'speed': planet.speed,
        if (planet.status != null) 'status': planet.status,
        if (planet.statusCategory != null)
          'statusCategory': planet.statusCategory,
        if (planet.isCombust != null) 'isCombust': planet.isCombust,
        if (planet.combustType != null) 'combustType': planet.combustType,
        if (planet.sunDistance?.isFinite == true)
          'sunDistance': planet.sunDistance,
      });
    }

    final verifiedData = birthTimeVerified ? _verifiedData(chart) : null;
    final opening = _openingContext(
      enabled: birthTimeVerified,
      birthDate: birthDate,
      birthHour: birthHour,
      birthMinute: birthMinute,
      timezone: birthTimezone,
      latitude: birthLatitude,
      longitude: birthLongitude,
    );
    return FilmChartPayload._(
      mode: chart.mode.wireValue,
      locale: locale,
      referenceDate: referenceDate.toYYYYMMDD(),
      birthTimeVerified: birthTimeVerified,
      opening: opening,
      ascendant: verifiedData?.ascendant,
      bodies: bodies,
      houses: verifiedData?.houses,
      aspects: verifiedData?.aspects,
      lifePeriods: birthTimeVerified
          ? [
              for (final period in chart.lifePeriods)
                ?_periodToJson(period, chart.mode),
            ]
          : null,
    );
  }

  /// Astrology engine mode using the stable `vedic` or `western` wire value.
  final String mode;

  /// Caller-supplied language code or locale tag used by the web scene.
  final String locale;

  /// Reference calendar day in the wire format `YYYY-MM-DD`.
  final String referenceDate;

  /// Whether house-dependent chart fields can be trusted for this user.
  final bool birthTimeVerified;

  /// Verified local birth context for the procedural opening; omits identity,
  /// city and coordinates unless a complete valid coordinate pair is present.
  final Map<String, Object?>? opening;

  /// Ascendant fields, omitted when unavailable or birth time is unverified.
  final Map<String, Object?>? ascendant;

  /// Unique recognized bodies with a usable zodiac sign; degree is optional.
  /// `houseNumber` is included only when birth time is verified and known.
  final List<Map<String, Object?>> bodies;

  /// Houses numbered 1–12; omitted when birth time is unverified.
  final List<Map<String, Object?>>? houses;

  /// Flattened aspects targeting a house; omitted when time is unverified.
  final List<Map<String, Object?>>? aspects;

  /// Major periods only, with English Markdown meaning; omitted when time is unverified.
  final List<Map<String, Object?>>? lifePeriods;

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'mode': mode,
    'locale': locale,
    'referenceDate': referenceDate,
    'birthTimeVerified': birthTimeVerified,
    if (opening != null) 'opening': opening,
    'bodies': bodies,
    if (ascendant != null) 'ascendant': ascendant,
    if (houses != null) 'houses': houses,
    if (aspects != null) 'aspects': aspects,
    if (lifePeriods != null) 'lifePeriods': lifePeriods,
  };
}

Map<String, Object?>? _openingContext({
  required bool enabled,
  required DateTime? birthDate,
  required int? birthHour,
  required int? birthMinute,
  required String? timezone,
  required double? latitude,
  required double? longitude,
}) {
  final zone = timezone?.trim();
  if (!enabled ||
      birthDate == null ||
      birthDate.year < 1000 ||
      birthDate.year > 9999 ||
      birthHour == null ||
      birthHour < 0 ||
      birthHour > 23 ||
      birthMinute == null ||
      birthMinute < 0 ||
      birthMinute > 59 ||
      zone == null ||
      zone.isEmpty) {
    return null;
  }

  final hasCoordinates =
      latitude?.isFinite == true &&
      longitude?.isFinite == true &&
      latitude! >= -90 &&
      latitude <= 90 &&
      longitude! >= -180 &&
      longitude <= 180;
  return {
    'birthDate':
        '${birthDate.year.toString().padLeft(4, '0')}-'
        '${birthDate.month.toString().padLeft(2, '0')}-'
        '${birthDate.day.toString().padLeft(2, '0')}',
    'birthHour': birthHour,
    'birthMinute': birthMinute,
    'timezone': zone,
    if (hasCoordinates) 'latitude': latitude,
    if (hasCoordinates) 'longitude': longitude,
  };
}

typedef _PositionedPlanet = (int? houseNumber, PartnerChartPlanet planet);

List<_PositionedPlanet> _positionedPlanets(PartnerChartResult chart) {
  final result = <_PositionedPlanet>[
    ...switch (chart) {
      VedicPartnerChartResult(:final houses) => [
        for (final house in houses ?? const <VedicPartnerChartHouse>[])
          for (final planet
              in house.planets ?? const <VedicPartnerChartPlanet>[])
            (house.house, planet),
      ],
      WesternPartnerChartResult(:final houses) => [
        for (final house in houses ?? const <WesternPartnerChartHouse>[])
          for (final planet
              in house.planets ?? const <WesternPartnerChartPlanet>[])
            (house.house, planet),
      ],
    },
  ];
  result.sort((a, b) => (a.$1 ?? 0).compareTo(b.$1 ?? 0));
  return result;
}

({
  Map<String, Object?>? ascendant,
  List<Map<String, Object?>> houses,
  List<Map<String, Object?>> aspects,
})
_verifiedData(PartnerChartResult chart) {
  final ascendant = switch (chart) {
    VedicPartnerChartResult(:final ascendant) => _vedicAscendant(ascendant),
    WesternPartnerChartResult(:final ascendant) => _westernAscendant(ascendant),
  };
  final houses = <Map<String, Object?>>[];
  final aspects = <Map<String, Object?>>[];
  final aspectIdCounts = <String, int>{};
  final sourceHouses = _chartHouses(chart)
    ..sort((a, b) => (a.number ?? 0).compareTo(b.number ?? 0));

  for (final house in sourceHouses) {
    final number = house.number;
    if (!_validHouseNumber(number)) continue;
    final sign = filmSignWireValue(house.sign);
    houses.add({
      'id': 'house-$number',
      'number': number,
      ...?_optionalField('sign', sign),
      ...?_optionalField('lord', _filmPlanetWireValue(house.lord, chart.mode)),
      'planets': [
        for (final planet in house.planets)
          if (planet != null && planet != AstrologyPlanet.unknown)
            _filmPlanetWireValue(planet, chart.mode)!,
      ],
    });

    for (final aspect in house.aspectedBy ?? const <PartnerChartAspect>[]) {
      final sourcePlanet = aspect.planet;
      if (sourcePlanet == null || sourcePlanet == AstrologyPlanet.unknown) {
        continue;
      }
      final key = '${sourcePlanet.wireValue.toLowerCase()}-house-$number';
      final duplicateIndex = aspectIdCounts.update(
        key,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      aspects.add({
        'id': duplicateIndex == 1 ? key : '$key-$duplicateIndex',
        'sourcePlanet': _filmPlanetWireValue(sourcePlanet, chart.mode),
        'targetHouseNumber': number,
        if (aspect.strength != null) 'strength': aspect.strength,
        if (aspect.houseCount != null) 'houseCount': aspect.houseCount,
      });
    }
  }

  return (ascendant: ascendant, houses: houses, aspects: aspects);
}

List<_HouseInput> _chartHouses(PartnerChartResult chart) => switch (chart) {
  VedicPartnerChartResult(:final houses) => [
    for (final house in houses ?? const <VedicPartnerChartHouse>[])
      _HouseInput(
        number: house.house,
        sign: house.sign,
        lord: house.houseLord,
        planets: [
          for (final planet
              in house.planets ?? const <VedicPartnerChartPlanet>[])
            planet.planet,
        ],
        aspectedBy: house.aspectedBy,
      ),
  ],
  WesternPartnerChartResult(:final houses) => [
    for (final house in houses ?? const <WesternPartnerChartHouse>[])
      _HouseInput(
        number: house.house,
        sign: house.sign,
        lord: house.houseLord,
        planets: [
          for (final planet
              in house.planets ?? const <WesternPartnerChartPlanet>[])
            planet.planet,
        ],
        aspectedBy: house.aspectedBy,
      ),
  ],
};

final class _HouseInput {
  const _HouseInput({
    required this.number,
    required this.sign,
    required this.lord,
    required this.planets,
    required this.aspectedBy,
  });

  final int? number;
  final ZodiacSign? sign;
  final AstrologyPlanet? lord;
  final List<AstrologyPlanet?> planets;
  final List<PartnerChartAspect>? aspectedBy;
}

Map<String, Object?>? _vedicAscendant(VedicPartnerChartAscendant? source) {
  if (source == null) return null;
  final sign = filmSignWireValue(source.sign);
  if (sign == null) return null;
  return {
    'sign': sign,
    if (source.degree != null) 'degree': source.degree,
    if (source.nakshatra != null) 'nakshatra': source.nakshatra,
    ...?_optionalField('nakshatraLord', _planetWireValue(source.nakshatraLord)),
    if (source.pada != null) 'pada': source.pada,
  };
}

Map<String, Object?>? _westernAscendant(WesternPartnerChartAscendant? source) {
  if (source == null) return null;
  final sign = filmSignWireValue(source.sign);
  if (sign == null) return null;
  return {
    'sign': sign,
    if (source.degree != null) 'degree': source.degree,
    if (source.lunarMansion != null) 'lunarMansion': source.lunarMansion,
    ...?_optionalField(
      'mansionLord',
      _filmPlanetWireValue(source.mansionLord, AstrologyMode.western),
    ),
    if (source.mansionQuarter != null) 'mansionQuarter': source.mansionQuarter,
  };
}

Map<String, Object?>? _periodToJson(
  ChartLifePeriod period,
  AstrologyMode mode,
) {
  if (period.planet == AstrologyPlanet.unknown) return null;
  return {
    'planet': _filmPlanetWireValue(period.planet, mode),
    'start': period.start.toYYYYMMDD(),
    'end': period.end.toYYYYMMDD(),
  };
}

String? _planetWireValue(AstrologyPlanet? planet) =>
    planet == null || planet == AstrologyPlanet.unknown
    ? null
    : planet.wireValue;

String? _filmPlanetWireValue(AstrologyPlanet? planet, AstrologyMode mode) {
  final wireValue = _planetWireValue(planet);
  if (wireValue == null || mode == AstrologyMode.vedic) return wireValue;
  return switch (planet) {
    AstrologyPlanet.rahu => 'North Node',
    AstrologyPlanet.ketu => 'South Node',
    _ => wireValue,
  };
}

Map<String, Object?>? _optionalField(String key, Object? value) =>
    value == null ? null : {key: value};

String? filmSignWireValue(ZodiacSign? sign) => switch (sign) {
  ZodiacSign.aries => 'Aries',
  ZodiacSign.taurus => 'Taurus',
  ZodiacSign.gemini => 'Gemini',
  ZodiacSign.cancer => 'Cancer',
  ZodiacSign.leo => 'Leo',
  ZodiacSign.virgo => 'Virgo',
  ZodiacSign.libra => 'Libra',
  ZodiacSign.scorpio => 'Scorpio',
  ZodiacSign.sagittarius => 'Sagittarius',
  ZodiacSign.capricorn => 'Capricorn',
  ZodiacSign.aquarius => 'Aquarius',
  ZodiacSign.pisces => 'Pisces',
  ZodiacSign.purvaBhadrapadaNakshatra || ZodiacSign.unknown || null => null,
};

bool _validHouseNumber(int? number) =>
    number != null && number >= 1 && number <= 12;
