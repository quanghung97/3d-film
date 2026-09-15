import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/data/conversation/models/responses/send_message_result_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:retrofit/retrofit.dart';

part 'conversation_api.g.dart';

/// Retrofit client for the Conversation list and create endpoints.
@RestApi()
@injectable
abstract class ConversationApi {
  @factoryMethod
  factory ConversationApi(@Named(DioScope.main) Dio dio) = _ConversationApi;

  /// Lists conversations using the optional opaque cursor and requested limit.
  @GET('/conversations')
  Future<ApiResponse<List<ConversationSummaryResponse>>> getConversations({
    @Query('limit') required int limit,
    @Query('after') String? after,
  });

  /// Queues the first message and returns the accepted Conversation result.
  @POST('/conversations')
  Future<ApiResponse<SendMessageResultResponse>> createConversation(
    @Body() CreateConversationRequest request,
  );
}
