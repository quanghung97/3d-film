import 'package:freezed_annotation/freezed_annotation.dart';

part 'mark_conversation_read_request.freezed.dart';
part 'mark_conversation_read_request.g.dart';

/// JSON body acknowledging that one completed assistant result was rendered.
@freezed
abstract class MarkConversationReadRequest with _$MarkConversationReadRequest {
  /// Creates a scoped read acknowledgement.
  const factory MarkConversationReadRequest({
    /// Wire key `assistantMessageId`: UUID of the completed assistant message
    /// the user has seen. The server advances the read marker to that
    /// message's completion time, never to the request time. Always sent.
    required String assistantMessageId,
  }) = _MarkConversationReadRequest;

  /// Decodes a read acknowledgement for model tests.
  factory MarkConversationReadRequest.fromJson(Map<String, dynamic> json) =>
      _$MarkConversationReadRequestFromJson(json);
}
