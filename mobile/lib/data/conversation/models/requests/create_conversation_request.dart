import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';

import 'conversation_transit_request.dart';

part 'create_conversation_request.freezed.dart';
part 'create_conversation_request.g.dart';

/// JSON body for `POST /conversations`.
@freezed
abstract class CreateConversationRequest with _$CreateConversationRequest {
  @JsonSerializable(explicitToJson: true)
  const factory CreateConversationRequest({
    /// Client-generated UUID used for idempotency under `clientMessageId`.
    required String clientMessageId,

    /// Non-blank first user message serialized under `message`.
    required String message,

    /// Language code selected for generation serialized under `language`.
    required String language,

    /// Required astrology system serialized under `mode` (`western` or `vedic`).
    required AstrologyMode mode,

    /// Saved authenticated-user reading voice serialized under `readingVoice`.
    required ReadingVoiceEnum readingVoice,

    /// Saved authenticated-user interpretation depth serialized under `readingLength`.
    required ReadingDepthEnum readingLength,

    /// Optional finite current latitude under `currentLatitude`.
    @JsonKey(includeIfNull: false) double? currentLatitude,

    /// Optional finite current longitude under `currentLongitude`.
    @JsonKey(includeIfNull: false) double? currentLongitude,

    /// The Home transit the question is asked from, under `transit`; omitted
    /// for an ordinary conversation.
    @JsonKey(includeIfNull: false) ConversationTransitRequest? transit,

    /// The passage of the transit's reading the question quotes, under
    /// `quote` (at most 500 characters); omitted when nothing was quoted.
    @JsonKey(includeIfNull: false) String? quote,
  }) = _CreateConversationRequest;

  /// Converts validated domain input into the exact create request body.
  factory CreateConversationRequest.fromInput(CreateConversationInput input) =>
      CreateConversationRequest(
        clientMessageId: input.clientMessageId,
        message: input.message,
        language: input.language,
        mode: input.mode,
        readingVoice: input.readingVoice,
        readingLength: input.readingLength,
        currentLatitude: input.currentLatitude,
        currentLongitude: input.currentLongitude,
        transit: switch (input.transit) {
          final transit? => ConversationTransitRequest.fromTransit(transit),
          null => null,
        },
        quote: input.quote,
      );

  factory CreateConversationRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateConversationRequestFromJson(json);
}
