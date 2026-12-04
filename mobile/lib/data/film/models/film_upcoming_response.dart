import 'package:astara/data/film/film_sky_repository.dart';
import 'package:astara/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:json_annotation/json_annotation.dart';

part 'film_upcoming_response.g.dart';

@JsonSerializable(createToJson: false)
class FilmUpcomingResponse {
  const FilmUpcomingResponse({
    required this.asOf,
    required this.sky,
    required this.cards,
  });

  factory FilmUpcomingResponse.fromJson(Map<String, dynamic> json) =>
      _$FilmUpcomingResponseFromJson(json);

  /// UTC instant used to select the cards and the matching Sky sample.
  final DateTime asOf;

  /// One Sky sample with the Lahiri positions at [asOf].
  final Map<String, dynamic> sky;

  /// Rework cards in the partner's display order.
  final List<FilmUpcomingCardResponse> cards;
}

@JsonSerializable(createToJson: false)
class FilmUpcomingCardResponse {
  const FilmUpcomingCardResponse({
    required this.id,
    required this.masterTitle,
    required this.sortAtUtc,
    required this.topics,
    this.scene,
  });

  factory FilmUpcomingCardResponse.fromJson(Map<String, dynamic> json) =>
      _$FilmUpcomingCardResponseFromJson(json);

  /// Stable identity of the transit event within the deck.
  final String id;

  /// Authored Rework heading shared by all topics of this event.
  final String masterTitle;

  /// UTC event time used for the timestamp shown on the deck card.
  final DateTime sortAtUtc;

  /// Authored labels, headings and Markdown Stories in Core's topic order.
  final List<UpcomingTransitTopicResponse> topics;

  /// Recorded data for playing the event. Absent when Core lacks a scene.
  final FilmUpcomingSceneResponse? scene;
}

@JsonSerializable(createToJson: false)
class FilmUpcomingSceneResponse {
  const FilmUpcomingSceneResponse({
    required this.bodyIds,
    this.eventAtUtc,
    this.entryAtUtc,
    this.exactAtUtc,
    this.exitAtUtc,
    this.aspect,
  });

  factory FilmUpcomingSceneResponse.fromJson(Map<String, dynamic> json) =>
      _$FilmUpcomingSceneResponseFromJson(json);

  /// Bodies that must appear in the exact sample before the scene can play.
  @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
  final List<AstrologyPlanet> bodyIds;

  /// UTC instant for a single-body event.
  final DateTime? eventAtUtc;

  /// First recorded instant inside the aspect's orb, when available.
  final DateTime? entryAtUtc;

  /// Recorded UTC instant when the aspect reached its target angle.
  final DateTime? exactAtUtc;

  /// Recorded UTC instant when the aspect left its orb, when available.
  final DateTime? exitAtUtc;

  /// Direction and target angle for a two-body scene.
  final FilmUpcomingAspectResponse? aspect;
}

@JsonSerializable(createToJson: false)
class FilmUpcomingAspectResponse {
  const FilmUpcomingAspectResponse({
    required this.actorBodyId,
    required this.targetBodyId,
    required this.aspectHouse,
    required this.aspectType,
    required this.targetAngleDeg,
  });

  factory FilmUpcomingAspectResponse.fromJson(Map<String, dynamic> json) =>
      _$FilmUpcomingAspectResponseFromJson(json);

  /// Body that casts the aspect.
  @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
  final AstrologyPlanet actorBodyId;

  /// Body that receives the aspect.
  @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
  final AstrologyPlanet targetBodyId;

  /// House count in Core's Vedic drishti rule.
  final int aspectHouse;

  /// Canonical aspect type recorded by Core.
  final String aspectType;

  /// Signed angular separation in degrees, including reverse aspects.
  final double targetAngleDeg;
}

extension FilmUpcomingMapping on FilmUpcomingResponse {
  FilmUpcoming toEntity(int atUtcMs) {
    final sample = FilmSkyRepository.decodeSample(sky);
    if (asOf.millisecondsSinceEpoch != atUtcMs || sample.utcMs != atUtcMs) {
      throw const FormatException('Mismatched Film Upcoming anchor');
    }
    return FilmUpcoming(
      sky: sample,
      cards: [
        for (final card in cards)
          FilmUpcomingCard(
            id: card.id,
            masterTitle: card.masterTitle,
            sortAtUtc: card.sortAtUtc,
            topics: [
              for (final topic in card.topics)
                TransitEventTopic(
                  topicId: topic.topicId,
                  label: topic.label,
                  title: topic.title,
                  narrative: topic.narrative,
                  chatQuestion: topic.chatQuestion,
                ),
            ],
            scene: card.scene?.toEntity(),
          ),
      ],
    );
  }
}

extension on FilmUpcomingSceneResponse {
  FilmUpcomingScene? toEntity() {
    if (bodyIds.isEmpty || bodyIds.contains(AstrologyPlanet.unknown)) {
      return null;
    }
    final aspect = this.aspect;
    if (aspect != null &&
        (!bodyIds.contains(aspect.actorBodyId) ||
            !bodyIds.contains(aspect.targetBodyId))) {
      return null;
    }
    return FilmUpcomingScene(
      bodyIds: bodyIds,
      eventAtUtc: eventAtUtc,
      entryAtUtc: entryAtUtc,
      exactAtUtc: exactAtUtc,
      exitAtUtc: exitAtUtc,
      aspect: aspect == null
          ? null
          : FilmUpcomingAspect(
              actorBodyId: aspect.actorBodyId,
              targetBodyId: aspect.targetBodyId,
              aspectHouse: aspect.aspectHouse,
              aspectType: aspect.aspectType,
              targetAngleDeg: aspect.targetAngleDeg,
            ),
    );
  }
}
