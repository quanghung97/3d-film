import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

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

    /// The card's technical note under `astroNote`, given to The Priest as
    /// context; at most 2000 characters, omitted when the card had none.
    @JsonKey(includeIfNull: false) String? astroNote,

    /// When the transit comes into range under `entryAt`, as an ISO-8601 UTC
    /// timestamp; omitted when unknown.
    @JsonKey(includeIfNull: false) DateTime? entryAt,

    /// When the transit leaves range under `exitAt`, as an ISO-8601 UTC
    /// timestamp; omitted when unknown.
    @JsonKey(includeIfNull: false) DateTime? exitAt,
  }) = _ConversationTransitRequest;

  /// The request body for [transit], with its times in UTC and its text cut
  /// to the backend's limits: the partner's text is not bounded, and one
  /// oversized field would otherwise fail the whole question with a 400.
  factory ConversationTransitRequest.fromTransit(ConversationTransit transit) =>
      ConversationTransitRequest(
        eventId: transit.eventId,
        title: transit.title.cutToLength(maxTitleLength),
        planet: transit.planet,
        occursAt: transit.occursAt.toUtc(),
        description: transit.description?.cutToLength(maxDescriptionLength),
        astroNote: transit.astroNote?.cutToLength(maxAstroNoteLength),
        entryAt: transit.entryAt?.toUtc(),
        exitAt: transit.exitAt?.toUtc(),
      );

  /// Longest `title` the backend accepts.
  static const maxTitleLength = 200;

  /// Longest `description` the backend accepts.
  static const maxDescriptionLength = 4000;

  /// Longest `astroNote` the backend accepts.
  static const maxAstroNoteLength = 2000;

  factory ConversationTransitRequest.fromJson(Map<String, dynamic> json) =>
      _$ConversationTransitRequestFromJson(json);
}
