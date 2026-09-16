import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';

part 'create_message_request.freezed.dart';
part 'create_message_request.g.dart';

/// JSON body for a Conversation follow-up message.
@freezed
abstract class CreateMessageRequest with _$CreateMessageRequest {
  /// Creates a strict follow-up request.
  const factory CreateMessageRequest({
    /// Client-generated idempotency key.
    required String clientMessageId,

    /// Non-blank follow-up text.
    required String message,
  }) = _CreateMessageRequest;

  /// Converts validated domain input into the exact wire body.
  factory CreateMessageRequest.fromInput(SendMessageInput input) =>
      CreateMessageRequest(
        clientMessageId: input.clientMessageId,
        message: input.message,
      );

  /// Decodes a follow-up request for model tests.
  factory CreateMessageRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateMessageRequestFromJson(json);
}
