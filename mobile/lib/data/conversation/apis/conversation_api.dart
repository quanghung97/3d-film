import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/requests/create_message_request.dart';
import 'package:lifelight/data/conversation/models/requests/mark_conversation_read_request.dart';
import 'package:lifelight/data/conversation/models/requests/report_message_request.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_detail_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_unread_status_response.dart';
import 'package:lifelight/data/conversation/models/responses/send_message_result_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:retrofit/retrofit.dart';

part 'conversation_api.g.dart';

/// Retrofit client for Conversation JSON endpoints.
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

  /// Reads aggregate unread status scoped by the authenticated user's token.
  @GET('/conversations/unread-status')
  Future<ApiResponse<ConversationUnreadStatusResponse>> getUnreadStatus();

  /// Queues the first message and returns the accepted Conversation result.
  @POST('/conversations')
  Future<ApiResponse<SendMessageResultResponse>> createConversation(
    @Body() CreateConversationRequest request,
  );

  /// Reads one Conversation detail page.
  @GET('/conversations/{conversationId}')
  Future<ApiResponse<ConversationDetailResponse>> getConversation(
    @Path('conversationId') String conversationId, {
    @Query('limit') required int limit,
    @Query('after') String? after,
  });

  /// Queues a follow-up message in an existing Conversation.
  @POST('/conversations/{conversationId}/messages')
  Future<ApiResponse<SendMessageResultResponse>> sendMessage(
    @Path('conversationId') String conversationId,
    @Body() CreateMessageRequest request,
  );

  /// Re-runs the failed generation for one user message.
  ///
  /// Keyed by the user message because a failed assistant reply is withheld
  /// from the detail payload, so its id is never known to this client.
  @POST('/conversations/{conversationId}/messages/{userMessageId}/retry')
  Future<ApiResponse<SendMessageResultResponse>> retryGeneration(
    @Path('conversationId') String conversationId,
    @Path('userMessageId') String userMessageId,
  );

  /// Acknowledges one rendered completed result. The endpoint returns HTTP 204.
  @POST('/conversations/{conversationId}/read')
  Future<void> markConversationRead(
    @Path('conversationId') String conversationId,
    @Body() MarkConversationReadRequest request,
  );

  /// Reports one assistant message. The endpoint returns HTTP 201.
  @POST('/messages/{assistantMessageId}/report')
  Future<void> reportMessage(
    @Path('assistantMessageId') String assistantMessageId,
    @Body() ReportMessageRequest request,
  );
}
