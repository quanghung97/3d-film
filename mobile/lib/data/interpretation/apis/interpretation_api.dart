import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:astara/data/interpretation/models/responses/interpretation_response.dart';
import 'package:retrofit/retrofit.dart';

part 'interpretation_api.g.dart';

/// Retrofit client for F05 life-map interpretation reads.
@RestApi()
@injectable
abstract class InterpretationApi {
  @factoryMethod
  factory InterpretationApi(@Named(DioScope.main) Dio dio) = _InterpretationApi;

  /// Gets a cached-or-generated interpretation for one domain. The shared
  /// Dio interceptor supplies `Accept-Language`; reading style and length are
  /// resolved from the authenticated user by the backend.
  @GET('/interpretations')
  Future<ApiResponse<InterpretationResponse>> getInterpretation(
    @Queries() InterpretationDeepDiveRequest request,
  );
}
