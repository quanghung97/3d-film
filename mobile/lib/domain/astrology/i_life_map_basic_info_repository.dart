import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

/// Reads the localized house and planet catalogs.
abstract interface class ILifeMapBasicInfoRepository {
  Future<LifeMapBasicInfoCatalog<AstrologyHouse>> loadHouses({
    required AstrologyMode mode,
  });

  Future<LifeMapBasicInfoCatalog<ZodiacSign>> loadSigns({
    required AstrologyMode mode,
  });

  Future<LifeMapBasicInfoCatalog<AstrologyPlanet>> loadPlanets({
    required AstrologyMode mode,
  });
}
