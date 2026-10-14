import 'dart:async';

import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/astrology/i_life_map_basic_info_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';

class FakeLifeMapBasicInfoRepository implements ILifeMapBasicInfoRepository {
  FakeLifeMapBasicInfoRepository({this.language = 'vi'});

  String language;
  final houseCalls = <AstrologyMode>[];
  final signCalls = <AstrologyMode>[];
  final planetCalls = <AstrologyMode>[];
  bool failHouses = false;
  bool failPlanets = false;
  Completer<LifeMapBasicInfoCatalog<AstrologyHouse>>? pendingHouses;
  Completer<LifeMapBasicInfoCatalog<AstrologyPlanet>>? pendingPlanets;

  @override
  Future<LifeMapBasicInfoCatalog<AstrologyHouse>> loadHouses({
    required AstrologyMode mode,
  }) async {
    houseCalls.add(mode);
    if (failHouses) throw const AppFailure(AppFailureReason.unknown);
    if (pendingHouses case final pending?) return pending.future;
    return LifeMapBasicInfoCatalog(
      mode: mode,
      language: language,
      items: [
        for (final house in AstrologyHouse.values)
          if (house.number != null)
            LifeMapBasicInfo(
              id: house,
              name: 'API house ${house.number}',
              meaning: 'API house description ${house.number} ($language).',
            ),
      ],
    );
  }

  @override
  Future<LifeMapBasicInfoCatalog<ZodiacSign>> loadSigns({
    required AstrologyMode mode,
  }) async {
    signCalls.add(mode);
    return LifeMapBasicInfoCatalog(
      mode: mode,
      language: language,
      items: [
        for (final sign in ZodiacSign.values)
          if (sign != ZodiacSign.unknown &&
              sign != ZodiacSign.purvaBhadrapadaNakshatra)
            LifeMapBasicInfo(
              id: sign,
              name: 'API sign ${sign.name}',
              meaning: 'API sign description ${sign.name} ($language).',
            ),
      ],
    );
  }

  @override
  Future<LifeMapBasicInfoCatalog<AstrologyPlanet>> loadPlanets({
    required AstrologyMode mode,
  }) async {
    planetCalls.add(mode);
    if (failPlanets) throw const AppFailure(AppFailureReason.unknown);
    if (pendingPlanets case final pending?) return pending.future;
    return LifeMapBasicInfoCatalog(
      mode: mode,
      language: language,
      items: [
        for (final planet in [
          AstrologyPlanet.sun,
          AstrologyPlanet.moon,
          AstrologyPlanet.mars,
          AstrologyPlanet.mercury,
          AstrologyPlanet.jupiter,
          AstrologyPlanet.venus,
          AstrologyPlanet.saturn,
          AstrologyPlanet.rahu,
          AstrologyPlanet.ketu,
        ])
          LifeMapBasicInfo(
            id: planet,
            name: 'API planet ${planet.name}',
            meaning: 'API planet description ${planet.name} ($language).',
          ),
      ],
    );
  }
}
