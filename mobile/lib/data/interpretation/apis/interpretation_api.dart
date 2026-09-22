import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/data/interpretation/models/responses/interpretation_response.dart';
import 'package:retrofit/retrofit.dart';

part 'interpretation_api.g.dart';

/// Retrofit client for F05 life-map interpretation reads.
@RestApi()
@injectable
abstract class InterpretationApi {
  @factoryMethod
  factory InterpretationApi(@Named(DioScope.main) Dio dio) = _InterpretationApi;

  /// Gets a cached-or-generated interpretation for one domain. The shared
  /// Dio interceptor supplies `Accept-Language`; mode, persona, and language
  /// are intentionally omitted from this current mobile request.
  @GET('/interpretations')
  Future<ApiResponse<InterpretationResponse>> getInterpretation(
    @Queries() InterpretationDeepDiveRequest request,
  );
}
