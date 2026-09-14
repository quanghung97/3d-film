import 'package:freezed_annotation/freezed_annotation.dart';

part 'ask_turn_entity.freezed.dart';

/// Lifecycle values published for an Ask turn by the backend.
enum AskTurnStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('answered')
  answered,
  @JsonValue('failed')
  failed,
  @JsonValue('refunded')
  refunded,
}

/// Astrology system selected for the Ask reply.
enum AskMode {
  @JsonValue('vedic')
  vedic,
  @JsonValue('western')
  western,
}

@freezed
abstract class AskTurnEntity with _$AskTurnEntity {
  const factory AskTurnEntity({
    required String id,
    required String sessionId,
    required String question,
    required AskTurnStatus status,
    required AskMode mode,
    required DateTime createdAt,
    String? answer,
    DateTime? envelopeOpenedAt,
    DateTime? answeredAt,
  }) = _AskTurnEntity;
}
