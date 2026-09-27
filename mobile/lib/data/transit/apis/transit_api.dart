import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/transit/models/responses/transit_news_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:retrofit/retrofit.dart';

part 'transit_api.g.dart';

/// Retrofit client for the F10 transit-news reads
/// (`backend/src/modules/home/controllers/home.controller.ts`).
@RestApi()
@injectable
abstract class TransitApi {
  @factoryMethod
  factory TransitApi(@Named(DioScope.main) Dio dio) = _TransitApi;

  /// Latest panchanga transit news in the reader's selected vocabulary.
  @GET('/transit-news/latest')
  Future<ApiResponse<TransitNewsResponse>> getLatest(
    @Query('mode') AstrologyMode mode,
  );
}
