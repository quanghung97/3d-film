import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';

part 'ask_turn_response.freezed.dart';
part 'ask_turn_response.g.dart';

@freezed
abstract class AskTurnResponse with _$AskTurnResponse {
  const factory AskTurnResponse({
    /// Stable Ask turn identifier returned under the `id` wire key.
    required String id,

    /// Server-assigned daily session identifier returned under `sessionId`.
    required String sessionId,

    /// Original user inquiry returned under `question`.
    required String question,

    /// Server lifecycle value under `status`.
    required AskTurnStatus status,

    /// Astrology system under `mode`.
    required AskMode mode,

    /// Server creation timestamp under `createdAt` in ISO-8601 form.
    required DateTime createdAt,

    /// Revealed reply text under `answer`; absent until an envelope is opened.
    String? answer,

    /// Truncated Markdown reply under `answerPreview` from the paginated list.
    String? answerPreview,

    /// Nullable server timestamp under `envelopeOpenedAt` marking an opened letter.
    DateTime? envelopeOpenedAt,

    /// Nullable server timestamp under `answeredAt` when a reply was generated.
    DateTime? answeredAt,
  }) = _AskTurnResponse;

  factory AskTurnResponse.fromJson(Map<String, dynamic> json) =>
      _$AskTurnResponseFromJson(json);
}

extension AskTurnResponseMapping on AskTurnResponse {
  AskTurnEntity toEntity() => AskTurnEntity(
    id: id,
    sessionId: sessionId,
    question: question,
    answer: answer ?? answerPreview,
    status: status,
    mode: mode,
    envelopeOpenedAt: envelopeOpenedAt,
    answeredAt: answeredAt,
    createdAt: createdAt,
  );
}
