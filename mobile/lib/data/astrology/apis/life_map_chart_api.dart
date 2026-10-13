import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:lifelight/data/astrology/models/requests/pratyantardasha_request.dart';
import 'package:lifelight/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:retrofit/retrofit.dart';

part 'life_map_chart_api.g.dart';

/// Retrofit client for the Home Life Map chart detail endpoint.
@RestApi()
@injectable
abstract class LifeMapChartApi {
  @factoryMethod
  factory LifeMapChartApi(@Named(DioScope.main) Dio dio) = _LifeMapChartApi;

  /// Loads the authenticated user's persisted chart for the detail sheet.
  @GET('/home/lifemap/chart')
  Future<ApiResponse<LifeMapChartResponse>> getChart();

  @POST('/vedic/pratyantardasha')
  Future<ApiResponse<PratyantardashaResponse>> getMinorPeriods(
    @Body() PratyantardashaRequest request,
  );
}
