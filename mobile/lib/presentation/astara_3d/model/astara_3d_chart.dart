import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';

/// Normalized chart facts consumed by the Astara 3D scene and film timeline.
final class Astara3dChart {
  const Astara3dChart({
    required this.mode,
    required this.birthTimeVerified,
    this.birthDate,
    this.birthTime,
    this.ascendantSign,
    this.ascendantDegree,
    this.bodies = const [],
    this.houses = const [],
    this.aspects = const [],
    this.lifePeriods = const [],
  });

  /// Builds a scene model from either chart mode without deriving missing data.
  factory Astara3dChart.fromResult(
    PartnerChartResult result, {
    required bool birthTimeVerified,
  }) {
    final rawHouses = _housesFrom(result);
    final houses = <Astara3dHouse>[];
    final aspects = <Astara3dAspect>[];
    final bodiesByPlanet = <AstrologyPlanet, Astara3dBody>{};

    for (final rawHouse in rawHouses) {
      final number = rawHouse.number;
      final validNumber = number != null && number >= 1 && number <= 12;

      final housePlanets = <AstrologyPlanet>[];
      for (final rawBody in rawHouse.planets) {
        final planet = rawBody.planet;
        if (planet == null || planet == AstrologyPlanet.unknown) continue;
        if (validNumber && birthTimeVerified) housePlanets.add(planet);
        final knownHouseNumber = birthTimeVerified && validNumber
            ? number
            : null;
        final existing = bodiesByPlanet[planet];
        if (existing == null ||
            (existing.houseNumber == null && knownHouseNumber != null)) {
          bodiesByPlanet[planet] = Astara3dBody(
            planet: planet,
            sign: existing?.sign ?? _knownSign(rawBody.sign),
            degree: existing?.degree ?? rawBody.degree,
            houseNumber: existing?.houseNumber ?? knownHouseNumber,
            motion: existing?.motion ?? rawBody.motion,
            isCombust: existing?.isCombust ?? rawBody.isCombust,
            status: existing?.status ?? rawBody.status,
            statusCategory: existing?.statusCategory ?? rawBody.statusCategory,
            lunarMansion: existing?.lunarMansion ?? rawBody.lunarMansion,
            lunarMansionLord:
                existing?.lunarMansionLord ??
                _knownPlanet(rawBody.lunarMansionLord),
            lunarMansionQuarter:
                existing?.lunarMansionQuarter ?? rawBody.lunarMansionQuarter,
          );
        }
      }

      if (!birthTimeVerified || !validNumber) continue;

      houses.add(
        Astara3dHouse(
          number: number,
          sign: _knownSign(rawHouse.sign),
          planets: List.unmodifiable(housePlanets),
        ),
      );

      for (final aspect in rawHouse.aspects) {
        final sourcePlanet = _knownPlanet(aspect.planet);
        if (sourcePlanet == null) continue;
        aspects.add(
          Astara3dAspect(
            sourcePlanet: sourcePlanet,
            targetHouseNumber: number,
            houseCount: aspect.houseCount,
            strength: aspect.strength,
          ),
        );
      }
    }

    houses.sort((a, b) => a.number.compareTo(b.number));
    aspects.sort((a, b) {
      final byHouse = a.targetHouseNumber.compareTo(b.targetHouseNumber);
      return byHouse != 0
          ? byHouse
          : a.sourcePlanet.index.compareTo(b.sourcePlanet.index);
    });
    final bodies = AstrologyPlanet.values
        .where(bodiesByPlanet.containsKey)
        .map((planet) => bodiesByPlanet[planet]!)
        .toList(growable: false);

    return Astara3dChart(
      mode: result.mode,
      birthTimeVerified: birthTimeVerified,
      birthDate: birthTimeVerified ? result.birthInfo?.date : null,
      birthTime: birthTimeVerified ? result.birthInfo?.time : null,
      ascendantSign: birthTimeVerified ? _ascendantSignFrom(result) : null,
      ascendantDegree: birthTimeVerified ? _ascendantDegreeFrom(result) : null,
      bodies: List.unmodifiable(bodies),
      houses: List.unmodifiable(houses),
      aspects: List.unmodifiable(aspects),
      lifePeriods: birthTimeVerified
          ? List.unmodifiable(result.lifePeriods)
          : const [],
    );
  }

  /// Calculation system reported by the source chart.
  final AstrologyMode mode;

  /// Whether the account has confirmed the birth time used by house-based data.
  final bool birthTimeVerified;

  /// Source birth date in `YYYY-MM-DD` form, preserved only when verified.
  final String? birthDate;

  /// Source wall-clock birth time in `HH:mm:ss` form, preserved only when verified.
  final String? birthTime;

  /// Ascendant sign, present only when the birth time is verified.
  final ZodiacSign? ascendantSign;

  /// Provider-formatted degree within the ascendant sign, when reported.
  final String? ascendantDegree;

  /// Planet positions present in the source chart, in scene display order.
  final List<Astara3dBody> bodies;

  /// Houses reported by the source chart, empty for unverified birth time.
  final List<Astara3dHouse> houses;

  /// Aspects reported by the source chart, empty for unverified birth time.
  final List<Astara3dAspect> aspects;

  /// Major periods provided by the source chart, empty when time is unverified.
  final List<ChartLifePeriod> lifePeriods;
}

/// One known planet and the source position fields available for it.
final class Astara3dBody {
  const Astara3dBody({
    required this.planet,
    this.sign,
    this.degree,
    this.houseNumber,
    this.motion,
    this.isCombust,
    this.status,
    this.statusCategory,
    this.lunarMansion,
    this.lunarMansionLord,
    this.lunarMansionQuarter,
  });

  /// Stable identity from the shared astrology enum.
  final AstrologyPlanet planet;

  /// Reported zodiac sign, or null when absent or unknown.
  final ZodiacSign? sign;

  /// Provider-formatted degree text, or null when absent.
  final String? degree;

  /// Reported house number, or null when house data is unavailable.
  final int? houseNumber;

  /// Reported direct or retrograde motion, or null when absent.
  final PartnerChartPlanetMotion? motion;

  /// Reported combustion flag, or null when absent.
  final bool? isCombust;

  /// Provider-authored status label, or null when absent.
  final String? status;

  /// Provider-authored status category, or null when absent.
  final String? statusCategory;

  /// Vedic nakshatra or Western lunar mansion, when provided.
  final String? lunarMansion;

  /// Lord of the Vedic nakshatra or Western lunar mansion, when provided.
  final AstrologyPlanet? lunarMansionLord;

  /// Vedic pada or Western mansion quarter, when provided.
  final int? lunarMansionQuarter;

  /// Scene identity shared by body selection and timeline cues.
  String get id => 'planet-${planet.wireValue.toLowerCase()}';
}

/// One source-reported house and the chart bodies assigned to it.
final class Astara3dHouse {
  const Astara3dHouse({
    required this.number,
    this.sign,
    this.planets = const [],
  });

  /// Source-reported 1-based house number.
  final int number;

  /// Reported sign, or null when absent or unrecognized.
  final ZodiacSign? sign;

  /// Bodies listed in this house by the chart source.
  final List<AstrologyPlanet> planets;

  /// Scene identity shared by house selection and timeline cues.
  String get id => 'house-$number';
}

/// A source-reported planet-to-house aspect link.
final class Astara3dAspect {
  const Astara3dAspect({
    required this.sourcePlanet,
    required this.targetHouseNumber,
    this.houseCount,
    this.strength,
  });

  /// Source planet named by the chart engine.
  final AstrologyPlanet sourcePlanet;

  /// House whose source record contains this aspect.
  final int targetHouseNumber;

  /// Number of houses covered by the source aspect record, when provided.
  final int? houseCount;

  /// Provider-authored aspect strength label, when provided.
  final String? strength;

  /// Scene identity shared by aspect selection and timeline cues.
  String get id =>
      'aspect-${sourcePlanet.wireValue.toLowerCase()}-house-$targetHouseNumber';
}

List<_RawHouse> _housesFrom(PartnerChartResult result) => switch (result) {
  VedicPartnerChartResult(:final houses) => [
    for (final house in houses ?? const <VedicPartnerChartHouse>[])
      _RawHouse(
        number: house.house,
        sign: house.sign,
        planets: [
          for (final planet
              in house.planets ?? const <VedicPartnerChartPlanet>[])
            _RawBody.from(planet),
        ],
        aspects: house.aspectedBy ?? const [],
      ),
  ],
  WesternPartnerChartResult(:final houses) => [
    for (final house in houses ?? const <WesternPartnerChartHouse>[])
      _RawHouse(
        number: house.house,
        sign: house.sign,
        planets: [
          for (final planet
              in house.planets ?? const <WesternPartnerChartPlanet>[])
            _RawBody.from(planet),
        ],
        aspects: house.aspectedBy ?? const [],
      ),
  ],
};

ZodiacSign? _ascendantSignFrom(PartnerChartResult result) =>
    _ascendantSignFromSource(result);

String? _ascendantDegreeFrom(PartnerChartResult result) => switch (result) {
  VedicPartnerChartResult(:final ascendant) => ascendant?.degree,
  WesternPartnerChartResult(:final ascendant) => ascendant?.degree,
};

ZodiacSign? _ascendantSignFromSource(PartnerChartResult result) {
  final topLevelSign = switch (result) {
    VedicPartnerChartResult(:final ascendant) => _knownSign(ascendant?.sign),
    WesternPartnerChartResult(:final ascendant) => _knownSign(ascendant?.sign),
  };
  if (topLevelSign != null) return topLevelSign;

  final houseSigns = switch (result) {
    VedicPartnerChartResult(:final houses) => [
      for (final house in houses ?? const <VedicPartnerChartHouse>[])
        (number: house.house, sign: house.ascendantSign),
    ],
    WesternPartnerChartResult(:final houses) => [
      for (final house in houses ?? const <WesternPartnerChartHouse>[])
        (number: house.house, sign: house.ascendantSign),
    ],
  };
  for (final houseSign in houseSigns) {
    if (houseSign.number == 1) {
      final sign = _knownSign(houseSign.sign);
      if (sign != null) return sign;
    }
  }
  for (final houseSign in houseSigns) {
    final sign = _knownSign(houseSign.sign);
    if (sign != null) return sign;
  }
  return null;
}

ZodiacSign? _knownSign(ZodiacSign? sign) =>
    sign == null || sign == ZodiacSign.unknown ? null : sign;

AstrologyPlanet? _knownPlanet(AstrologyPlanet? planet) =>
    planet == null || planet == AstrologyPlanet.unknown ? null : planet;

final class _RawHouse {
  const _RawHouse({
    required this.number,
    required this.sign,
    required this.planets,
    required this.aspects,
  });

  final int? number;
  final ZodiacSign? sign;
  final List<_RawBody> planets;
  final List<PartnerChartAspect> aspects;
}

final class _RawBody {
  const _RawBody({
    required this.planet,
    required this.sign,
    required this.degree,
    required this.motion,
    required this.isCombust,
    required this.status,
    required this.statusCategory,
    required this.lunarMansion,
    required this.lunarMansionLord,
    required this.lunarMansionQuarter,
  });

  factory _RawBody.from(PartnerChartPlanet planet) => switch (planet) {
    final VedicPartnerChartPlanet value => _RawBody(
      planet: value.planet,
      sign: value.sign,
      degree: value.degree,
      motion: value.motion,
      isCombust: value.isCombust,
      status: value.status,
      statusCategory: value.statusCategory,
      lunarMansion: value.nakshatra,
      lunarMansionLord: value.nakshatraLord,
      lunarMansionQuarter: value.pada,
    ),
    final WesternPartnerChartPlanet value => _RawBody(
      planet: value.planet,
      sign: value.sign,
      degree: value.degree,
      motion: value.motion,
      isCombust: value.isCombust,
      status: value.status,
      statusCategory: value.statusCategory,
      lunarMansion: value.lunarMansion,
      lunarMansionLord: value.mansionLord,
      lunarMansionQuarter: value.mansionQuarter,
    ),
    final PartnerChartPlanet value => _RawBody(
      planet: value.planet,
      sign: value.sign,
      degree: value.degree,
      motion: value.motion,
      isCombust: value.isCombust,
      status: value.status,
      statusCategory: value.statusCategory,
      lunarMansion: null,
      lunarMansionLord: null,
      lunarMansionQuarter: null,
    ),
  };

  final AstrologyPlanet? planet;
  final ZodiacSign? sign;
  final String? degree;
  final PartnerChartPlanetMotion? motion;
  final bool? isCombust;
  final String? status;
  final String? statusCategory;
  final String? lunarMansion;
  final AstrologyPlanet? lunarMansionLord;
  final int? lunarMansionQuarter;
}
