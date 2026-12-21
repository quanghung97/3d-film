import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/data/transit/models/responses/upcoming_transit_why_response.dart';
import 'package:astara/data/transit/models/responses/transit_narrative_window_response.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';

part 'upcoming_transit_cache_record.freezed.dart';
part 'upcoming_transit_cache_record.g.dart';

/// What the upcoming-transit cache stores for one user and mode, as JSON
/// inside the file's encrypted envelope.
@freezed
abstract class UpcomingTransitCacheRecord with _$UpcomingTransitCacheRecord {
  const factory UpcomingTransitCacheRecord({
    /// Layout of this record under `version`; a record of any other version
    /// is read as a miss rather than migrated.
    required int version,

    /// The transits as Home last showed them, soonest first, under
    /// `transits`; empty for a quiet window.
    required List<CachedUpcomingTransit> transits,

    /// When this response was fetched under `fetchedAt`, as ISO-8601 UTC.
    required DateTime fetchedAt,

    /// Opaque fingerprint of the chart and timezone under `contextKey`.
    required String contextKey,
  }) = _UpcomingTransitCacheRecord;

  factory UpcomingTransitCacheRecord.fromJson(Map<String, dynamic> json) =>
      _$UpcomingTransitCacheRecordFromJson(json);

  /// The layout this build writes and reads. Version 5 drops version-4
  /// snapshots that may have been saved from a backend without `masterTitle`.
  static const currentVersion = 5;
}

/// One editorial angle cached with an upcoming transit.
@freezed
abstract class CachedUpcomingTransitTopic with _$CachedUpcomingTransitTopic {
  const factory CachedUpcomingTransitTopic({
    /// Stable topic identifier under `topicId`.
    required String topicId,

    /// Short topic label under `label`.
    required String label,

    /// Editorial heading under `title`.
    required String title,

    /// Topic-specific story under `narrative`.
    required String narrative,

    /// Topic's suggested question under `chatQuestion`.
    required String chatQuestion,
  }) = _CachedUpcomingTransitTopic;

  factory CachedUpcomingTransitTopic.fromJson(Map<String, dynamic> json) =>
      _$CachedUpcomingTransitTopicFromJson(json);
}

/// One cached upcoming transit: the [TransitEvent] fields an upcoming card
/// fills. Positions, ruler and division belong to the panchanga feed and
/// are never set on an upcoming card, so they are not stored.
@freezed
abstract class CachedUpcomingTransit with _$CachedUpcomingTransit {
  const factory CachedUpcomingTransit({
    /// The card's opaque id under `id`.
    required String id,

    /// The card's first planet under `planet`, in the feed's spelling.
    required AstrologyPlanet planet,

    /// The card's event type under `type`, in the feed's spelling.
    required TransitEventType type,

    /// The first planet's sign under `sign`, in the feed's spelling.
    required ZodiacSign sign,

    /// The nakshatra under `nakshatra`; empty for an upcoming card.
    required String nakshatra,

    /// When the card sorts under `occursAt`, as an ISO-8601 UTC timestamp.
    required DateTime occursAt,

    /// Optional reading window, retained when Home restores an older snapshot.
    TransitNarrativeWindowResponse? narrativeWindow,

    /// Partner classification under `timing`, retained as received. Missing
    /// values default to future; unknown stays unknown.
    @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)
    @Default(UpcomingTransitTiming.future)
    UpcomingTransitTiming timing,

    /// The card's headline under `title`; null when the partner sent none.
    String? title,

    /// The card's reading under `description`; null when it had none.
    String? description,

    /// The technical note under `astroNote`; null when the card had none.
    String? astroNote,

    /// Shared topic heading under `masterTitle`; null in older cache records.
    String? masterTitle,

    /// Routed transit house under `house`; null in older cache records.
    int? house,

    /// Editorial angles under `topics`; empty when absent from older records.
    @Default(<CachedUpcomingTransitTopic>[])
    List<CachedUpcomingTransitTopic> topics,

    /// Chart connections under `why`; null for existing version-1 records.
    UpcomingTransitWhyResponse? why,

    /// Suggested questions under `chatQuestions`, in partner order; empty
    /// when none.
    @Default(<String>[]) List<String> chatQuestions,

    /// When the transit comes into range under `entryAt`, as ISO-8601 UTC;
    /// null when unknown.
    DateTime? entryAt,

    /// When the transit is exact under `exactAt`, as ISO-8601 UTC; null
    /// when unknown or absent from older records.
    DateTime? exactAt,

    /// When the transit leaves range under `exitAt`, as ISO-8601 UTC; null
    /// when unknown.
    DateTime? exitAt,
  }) = _CachedUpcomingTransit;

  factory CachedUpcomingTransit.fromJson(Map<String, dynamic> json) =>
      _$CachedUpcomingTransitFromJson(json);
}

extension TransitEventCacheMapping on TransitEvent {
  /// This transit as the cache stores it, with its times in UTC.
  CachedUpcomingTransit toCacheRecord() => CachedUpcomingTransit(
    id: id,
    planet: planet,
    type: type,
    timing: timing,
    sign: sign,
    nakshatra: nakshatra,
    occursAt: occursAt.toUtc(),
    narrativeWindow: narrativeWindow?.toResponse(),
    title: title,
    description: description,
    astroNote: astroNote,
    masterTitle: masterTitle,
    house: house,
    topics: topics
        .map(
          (topic) => CachedUpcomingTransitTopic(
            topicId: topic.topicId,
            label: topic.label,
            title: topic.title,
            narrative: topic.narrative,
            chatQuestion: topic.chatQuestion,
          ),
        )
        .toList(growable: false),
    why: why?.toResponse(),
    chatQuestions: chatQuestions,
    entryAt: entryAt?.toUtc(),
    exactAt: exactAt?.toUtc(),
    exitAt: exitAt?.toUtc(),
  );
}

extension CachedUpcomingTransitMapping on CachedUpcomingTransit {
  /// The stored transit with its times back in device-local time, as the
  /// API mapping produces them.
  TransitEvent toEntity() => TransitEvent(
    id: id,
    planet: planet,
    type: type,
    timing: timing,
    sign: sign,
    nakshatra: nakshatra,
    occursAt: occursAt.toLocal(),
    narrativeWindow: narrativeWindow?.toEntity(),
    title: title,
    description: description,
    astroNote: astroNote,
    masterTitle: masterTitle,
    house: house,
    topics: topics
        .map(
          (topic) => TransitEventTopic(
            topicId: topic.topicId,
            label: topic.label,
            title: topic.title,
            narrative: topic.narrative,
            chatQuestion: topic.chatQuestion,
          ),
        )
        .toList(growable: false),
    why: why?.toEntity(),
    chatQuestions: chatQuestions,
    entryAt: entryAt?.toLocal(),
    exactAt: exactAt?.toLocal(),
    exitAt: exitAt?.toLocal(),
  );
}
