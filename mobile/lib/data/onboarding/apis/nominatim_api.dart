import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/onboarding/models/nominatim_place_response.dart';
import 'package:retrofit/retrofit.dart';

part 'nominatim_api.g.dart';

/// Retrofit client for the public OpenStreetMap Nominatim search API.
@RestApi()
@injectable
abstract class NominatimApi {
  @factoryMethod
  factory NominatimApi(@Named(DioScope.nominatim) Dio dio) = _NominatimApi;

  /// Searches city-level place candidates by free-text query.
  @GET('/search')
  Future<List<NominatimPlaceResponse>> search({
    @Query('q') required String query,
    @Query('format') required String format,
    @Query('addressdetails') required int addressDetails,
    @Query('limit') required int limit,
    @Query('featuretype') required String featureType,
    @Query('accept-language') required String acceptLanguage,
  });
}
