import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_coordinates.dart';

enum Astara3dStoryDignity {
  unsupported,
  ownSign,
  exalted,
  debilitated,
  neutral,
}

typedef Astara3dStoryConjunction = ({AstrologyPlanet planet, double orb});

final class Astara3dStoryPlanetFact {
  const Astara3dStoryPlanetFact({
    required this.planet,
    required this.sign,
    required this.house,
    required this.longitude,
    required this.nakshatraLord,
    required this.dignity,
    required this.coLocatedPlanets,
    required this.closeConjunctions,
    required this.aspectHouses,
  });

  final AstrologyPlanet planet;
  final ZodiacSign? sign;
  final int? house;
  final double? longitude;
  final AstrologyPlanet? nakshatraLord;
  final Astara3dStoryDignity dignity;
  final List<AstrologyPlanet> coLocatedPlanets;
  final List<Astara3dStoryConjunction> closeConjunctions;
  final List<int> aspectHouses;
}

final class Astara3dStoryHouseFact {
  const Astara3dStoryHouseFact({required this.ruler, required this.occupants});

  final AstrologyPlanet ruler;
  final List<AstrologyPlanet> occupants;
}

/// Chart-supported facts for the demo's six-part narrative.
final class Astara3dStoryFacts {
  const Astara3dStoryFacts._(this._chart);

  factory Astara3dStoryFacts.fromChart(Astara3dChart chart) =>
      Astara3dStoryFacts._(chart);

  final Astara3dChart _chart;

  static const _rulers = <AstrologyPlanet>[
    AstrologyPlanet.mars,
    AstrologyPlanet.venus,
    AstrologyPlanet.mercury,
    AstrologyPlanet.moon,
    AstrologyPlanet.sun,
    AstrologyPlanet.mercury,
    AstrologyPlanet.venus,
    AstrologyPlanet.mars,
    AstrologyPlanet.jupiter,
    AstrologyPlanet.saturn,
    AstrologyPlanet.saturn,
    AstrologyPlanet.jupiter,
  ];
  static const _nakshatraLords = <AstrologyPlanet>[
    AstrologyPlanet.ketu,
    AstrologyPlanet.venus,
    AstrologyPlanet.sun,
    AstrologyPlanet.moon,
    AstrologyPlanet.mars,
    AstrologyPlanet.rahu,
    AstrologyPlanet.jupiter,
    AstrologyPlanet.saturn,
    AstrologyPlanet.mercury,
  ];
  static const _dignities = <AstrologyPlanet, (List<int>, int, int)>{
    AstrologyPlanet.sun: ([4], 0, 6),
    AstrologyPlanet.moon: ([3], 1, 7),
    AstrologyPlanet.mars: ([0, 7], 9, 3),
    AstrologyPlanet.mercury: ([2, 5], 5, 11),
    AstrologyPlanet.jupiter: ([8, 11], 3, 9),
    AstrologyPlanet.venus: ([1, 6], 11, 5),
    AstrologyPlanet.saturn: ([9, 10], 6, 0),
  };

  Astara3dStoryPlanetFact? planet(AstrologyPlanet planet) {
    final matches = _chart.bodies.where((body) => body.planet == planet);
    if (matches.isEmpty) return null;
    final body = matches.first;
    final sign = _validSign(body.sign) ? body.sign : null;
    final longitude = _longitude(body);
    final conjunctions = <Astara3dStoryConjunction>[];
    final coLocated = <AstrologyPlanet>[];
    for (final other in _chart.bodies) {
      if (other.planet == planet) continue;
      if (sign != null && other.sign == sign) coLocated.add(other.planet);
      final otherLongitude = _longitude(other);
      if (longitude == null || otherLongitude == null) continue;
      final difference = (longitude - otherLongitude).abs() % 360;
      final orb = difference <= 180 ? difference : 360 - difference;
      if (orb <= 8) conjunctions.add((planet: other.planet, orb: orb));
    }
    conjunctions.sort((a, b) {
      final byOrb = a.orb.compareTo(b.orb);
      return byOrb != 0
          ? byOrb
          : a.planet.wireValue.compareTo(b.planet.wireValue);
    });
    final nakshatraIndex = longitude == null
        ? null
        : ((longitude + 1e-10) / (360 / 27)).floor().clamp(0, 26);
    return Astara3dStoryPlanetFact(
      planet: planet,
      sign: sign,
      house: _chart.birthTimeVerified && _validHouse(body.houseNumber)
          ? body.houseNumber
          : null,
      longitude: longitude,
      nakshatraLord: nakshatraIndex == null
          ? null
          : _nakshatraLords[nakshatraIndex % _nakshatraLords.length],
      dignity: _dignity(planet, sign),
      coLocatedPlanets: List.unmodifiable(coLocated),
      closeConjunctions: List.unmodifiable(conjunctions),
      aspectHouses: _aspectHouses(body, domain: false),
    );
  }

  Astara3dStoryHouseFact? house(int houseNumber) {
    if (!_chart.birthTimeVerified || !_validHouse(houseNumber)) return null;
    final matches = _chart.houses.where((house) => house.number == houseNumber);
    if (matches.isEmpty || !_validSign(matches.first.sign)) return null;
    final occupants =
        _chart.bodies.where((body) => body.houseNumber == houseNumber).toList()
          ..sort(
            (a, b) => (_longitude(a) ?? double.infinity).compareTo(
              _longitude(b) ?? double.infinity,
            ),
          );
    return Astara3dStoryHouseFact(
      ruler: _rulers[matches.first.sign!.index],
      occupants: List.unmodifiable(occupants.map((body) => body.planet)),
    );
  }

  List<int> ruledHouses(AstrologyPlanet planet) {
    final result =
        _chart.houses
            .where((entry) => house(entry.number)?.ruler == planet)
            .map((entry) => entry.number)
            .toSet()
            .toList()
          ..sort();
    return List.unmodifiable(result);
  }

  List<int> domainAspectHouses(AstrologyPlanet planet) {
    final matches = _chart.bodies.where((body) => body.planet == planet);
    return matches.isEmpty
        ? const []
        : _aspectHouses(matches.first, domain: true);
  }

  List<int> _aspectHouses(Astara3dBody body, {required bool domain}) {
    final from = body.houseNumber;
    if (!_chart.birthTimeVerified || !_validHouse(from)) return const [];
    final offsets = switch (body.planet) {
      AstrologyPlanet.mars => const [4, 7, 8],
      AstrologyPlanet.jupiter => const [5, 7, 9],
      AstrologyPlanet.saturn => const [3, 7, 10],
      AstrologyPlanet.rahu when domain => const [-5, -7, -9],
      AstrologyPlanet.rahu || AstrologyPlanet.ketu => const <int>[],
      AstrologyPlanet.uranus ||
      AstrologyPlanet.neptune ||
      AstrologyPlanet.pluto ||
      AstrologyPlanet.unknown when domain => const <int>[],
      _ => const [7],
    };
    final retrograde =
        domain &&
        body.motion == PartnerChartPlanetMotion.retrograde &&
        (body.planet == AstrologyPlanet.mars ||
            body.planet == AstrologyPlanet.jupiter ||
            body.planet == AstrologyPlanet.saturn);
    final directed = [
      ...offsets,
      if (retrograde)
        for (final offset in offsets) -offset,
    ];
    final result = directed
        .map((offset) {
          final target = from! - 1 + offset.sign * (offset.abs() - 1);
          return (target % 12 + 12) % 12 + 1;
        })
        .toSet()
        .toList();
    if (domain) result.sort();
    return List.unmodifiable(result);
  }

  static Astara3dStoryDignity _dignity(
    AstrologyPlanet planet,
    ZodiacSign? sign,
  ) {
    final dignity = _dignities[planet];
    if (sign == null || dignity == null) {
      return Astara3dStoryDignity.unsupported;
    }
    if (dignity.$1.contains(sign.index)) return Astara3dStoryDignity.ownSign;
    if (dignity.$2 == sign.index) return Astara3dStoryDignity.exalted;
    if (dignity.$3 == sign.index) return Astara3dStoryDignity.debilitated;
    return Astara3dStoryDignity.neutral;
  }

  static double? _longitude(Astara3dBody body) {
    final degree = Astara3dCoordinates.parseDegree(body.degree);
    return !_validSign(body.sign) || degree == null
        ? null
        : body.sign!.index * 30 + degree;
  }

  static bool _validSign(ZodiacSign? sign) => sign != null && sign.index < 12;
  static bool _validHouse(int? number) =>
      number != null && number >= 1 && number <= 12;
}
