import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:retrofit/retrofit.dart';

part 'transit_api.g.dart';

/// Retrofit client for Home's personalized upcoming transits.
@RestApi()
@injectable
abstract class TransitApi {
  @factoryMethod
  factory TransitApi(@Named(DioScope.main) Dio dio) = _TransitApi;

  /// The user's upcoming transits in the selected app language. The server
  /// applies the user's stored astrology mode and timezone.
  @GET('/home/upcoming-transits')
  Future<ApiResponse<UpcomingTransitsResponse>> getUpcomingTransits(
    @Query('language') String languageCode,
  );
}
