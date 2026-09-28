import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/rectification/models/requests/select_proposed_time_request.dart';
import 'package:lifelight/data/rectification/models/responses/recommended_rectification_response.dart';
import 'package:lifelight/data/rectification/models/responses/rectification_mutation_response.dart';
import 'package:lifelight/data/rectification/models/responses/rectification_session_response.dart';
import 'package:retrofit/retrofit.dart';

part 'rectification_api.g.dart';

/// Retrofit client for the rectification (Flow E) JSON endpoints. The one
/// SSE-streamed endpoint (`POST /rectification/sessions`) stays off
/// Retrofit — see `RectificationStreamDataSource`.
@RestApi()
@injectable
abstract class RectificationApi {
  @factoryMethod
  factory RectificationApi(@Named(DioScope.main) Dio dio) = _RectificationApi;

  /// Lists the caller's rectification sessions, newest-first.
  @GET('/rectification/sessions')
  Future<ApiResponse<List<RectificationSessionResponse>>> getSessions();

  /// Reports the routing facts, swap proposals and current birth date (when
  /// available). It does not return the Q&A/chat-history events.
  @GET('/rectification/recommended')
  Future<ApiResponse<RecommendedRectificationResponse>> getRecommended();

  /// Applies [proposedTimeId], unlocking the life map.
  @POST('/rectification/{sessionId}/apply')
  Future<ApiResponse<RectificationMutationResponse>> apply(
    @Path('sessionId') String sessionId,
    @Body() SelectProposedTimeRequest request,
  );

  /// Swaps the applied time to [proposedTimeId], free within the free-swap
  /// window.
  @POST('/rectification/{sessionId}/swap')
  Future<ApiResponse<RectificationMutationResponse>> swap(
    @Path('sessionId') String sessionId,
    @Body() SelectProposedTimeRequest request,
  );
}
