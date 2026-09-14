import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/onboarding/models/birth_place_response.dart';
import 'package:retrofit/retrofit.dart';

part 'birth_place_api.g.dart';

/// Retrofit client for the authenticated backend birthplace search endpoint.
@RestApi()
@injectable
abstract class BirthPlaceApi {
  @factoryMethod
  factory BirthPlaceApi(@Named(DioScope.main) Dio dio) = _BirthPlaceApi;

  /// Searches geocoded city, town, village, and hamlet candidates.
  @GET('/onboarding/birth-places/search')
  Future<ApiResponse<List<BirthPlaceResponse>>> search({
    @Query('q') required String query,
  });
}
