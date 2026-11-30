import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/astrology/models/requests/life_map_chart_request.dart';
import 'package:astara/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:astara/data/astrology/models/requests/pratyantardasha_request.dart';
import 'package:astara/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:retrofit/retrofit.dart';

part 'life_map_chart_api.g.dart';

/// Retrofit client for the Home Life Map chart detail endpoint.
@RestApi()
@injectable
abstract class LifeMapChartApi {
  @factoryMethod
  factory LifeMapChartApi(@Named(DioScope.main) Dio dio) = _LifeMapChartApi;

  /// Loads the persisted chart with explicit app content language and chart mode.
  @POST('/home/lifemap/chart')
  Future<ApiResponse<LifeMapChartResponse>> getChart(
    @Body() LifeMapChartRequest request,
  );

  /// Loads the authenticated user's stored chart without applying a mode filter.
  @GET('/home/lifemap/chart')
  Future<ApiResponse<LifeMapChartResponse>> getStoredChart();

  @POST('/vedic/pratyantardasha')
  Future<ApiResponse<PratyantardashaResponse>> getMinorPeriods(
    @Body() PratyantardashaRequest request,
  );
}
