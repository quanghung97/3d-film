import 'package:injectable/injectable.dart';
import 'package:lifelight/data/astrology/apis/life_map_basic_info_api.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_basic_info_response.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/domain/astrology/i_life_map_basic_info_repository.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

/// Backend-backed implementation of the basic-info catalogs.
@LazySingleton(as: ILifeMapBasicInfoRepository)
class LifeMapBasicInfoRepositoryImpl implements ILifeMapBasicInfoRepository {
  LifeMapBasicInfoRepositoryImpl(this._api);

  final LifeMapBasicInfoApi _api;

  @override
  Future<LifeMapBasicInfoCatalog<AstrologyHouse>> loadHouses({
    required AstrologyMode mode,
  }) async => guardFailure(() async {
    return (await _api.getHouses(mode.wireValue)).requireData().toEntity();
  });

  @override
  Future<LifeMapBasicInfoCatalog<ZodiacSign>> loadSigns({
    required AstrologyMode mode,
  }) async => guardFailure(() async {
    return (await _api.getSigns(mode.wireValue)).requireData().toEntity();
  });

  @override
  Future<LifeMapBasicInfoCatalog<AstrologyPlanet>> loadPlanets({
    required AstrologyMode mode,
  }) async => guardFailure(() async {
    return (await _api.getPlanets(mode.wireValue)).requireData().toEntity();
  });
}
