import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';

part 'conversation_transit_request.freezed.dart';
part 'conversation_transit_request.g.dart';

/// The Home transit a new conversation is asked from, under `transit` in
/// `POST /conversations`.
@freezed
abstract class ConversationTransitRequest with _$ConversationTransitRequest {
  const factory ConversationTransitRequest({
    /// The transit feed's event id under `eventId`; opaque to the backend.
    required String eventId,

    /// The headline the user saw under `title`: the feed's title or the
    /// localized "planet in position" fallback, at most 200 characters.
    required String title,

    /// The transiting body under `planet`, in the feed's wire spelling
    /// (e.g. `"Mars"`).
    required AstrologyPlanet planet,

    /// When the transit happens under `occursAt`, as an ISO-8601 UTC
    /// timestamp.
    required DateTime occursAt,

    /// The reading the user saw, as Markdown, under `description`; omitted
    /// when the feed supplied none.
    @JsonKey(includeIfNull: false) String? description,
  }) = _ConversationTransitRequest;

  /// The request body for [transit], with its time in UTC.
  factory ConversationTransitRequest.fromTransit(ConversationTransit transit) =>
      ConversationTransitRequest(
        eventId: transit.eventId,
        title: transit.title,
        planet: transit.planet,
        occursAt: transit.occursAt.toUtc(),
        description: transit.description,
      );

  factory ConversationTransitRequest.fromJson(Map<String, dynamic> json) =>
      _$ConversationTransitRequestFromJson(json);
}
