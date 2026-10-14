import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_basic_info_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:retrofit/retrofit.dart';

part 'life_map_basic_info_api.g.dart';

/// Retrofit client for house, sign and planet explanation catalogs.
@RestApi()
@injectable
abstract class LifeMapBasicInfoApi {
  @factoryMethod
  factory LifeMapBasicInfoApi(@Named(DioScope.main) Dio dio) =
      _LifeMapBasicInfoApi;

  /// Loads all twelve houses; `mode` is `vedic` or `western`.
  @GET('/vedic/basic-info/houses')
  Future<ApiResponse<LifeMapHouseInfoResponse>> getHouses(
    @Query('mode') String mode,
  );

  /// Loads sign explanations; joined to the selected house's actual chart sign.
  @GET('/vedic/basic-info/signs')
  Future<ApiResponse<LifeMapSignInfoResponse>> getSigns(
    @Query('mode') String mode,
  );

  /// Loads all nine planets; `mode` is `vedic` or `western`.
  @GET('/vedic/basic-info/planets')
  Future<ApiResponse<LifeMapPlanetInfoResponse>> getPlanets(
    @Query('mode') String mode,
  );
}
