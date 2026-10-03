import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';

part 'conversation_transit_response.freezed.dart';
part 'conversation_transit_response.g.dart';

/// The Home transit a conversation was started from, under `transit` in the
/// conversation detail.
@freezed
abstract class ConversationTransitResponse with _$ConversationTransitResponse {
  const factory ConversationTransitResponse({
    /// The transit feed's event id under `eventId`.
    required String eventId,

    /// The headline the user saw under `title`.
    required String title,

    /// The transiting body under `planet`. An unrecognised body decodes to
    /// [AstrologyPlanet.unknown] rather than failing the whole detail.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet planet,

    /// When the transit happens under `occursAt`, as ISO-8601.
    required DateTime occursAt,

    /// The reading the user saw, as Markdown, under `description`; null when
    /// the feed supplied none.
    String? description,
  }) = _ConversationTransitResponse;

  factory ConversationTransitResponse.fromJson(Map<String, dynamic> json) =>
      _$ConversationTransitResponseFromJson(json);
}

extension ConversationTransitResponseMapping on ConversationTransitResponse {
  ConversationTransit toEntity() => ConversationTransit(
    eventId: eventId,
    title: title,
    planet: planet,
    occursAt: occursAt,
    description: description,
  );
}
