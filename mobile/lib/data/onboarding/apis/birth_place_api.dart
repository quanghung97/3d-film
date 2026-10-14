import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/onboarding/models/photon_search_response.dart';
import 'package:retrofit/retrofit.dart';

part 'birth_place_api.g.dart';

/// Retrofit client calling the public Photon geocoder directly.
@RestApi()
@injectable
abstract class BirthPlaceApi {
  @factoryMethod
  factory BirthPlaceApi(@Named(DioScope.photon) Dio dio) = _BirthPlaceApi;

  /// Searches geocoded city, town, village, and hamlet candidates.
  @GET('/api/')
  Future<PhotonSearchResponse> search({
    @Query('q') required String query,
    @Query('limit') int limit = 7,
    @Query('lang') String language = 'default',
  });
}
