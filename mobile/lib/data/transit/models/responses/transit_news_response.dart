import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';

part 'transit_news_response.freezed.dart';
part 'transit_news_response.g.dart';

/// Wire shape of `TransitNewsResponse`
/// (`backend/src/modules/home/services/transit-news.service.ts`).
@freezed
abstract class TransitNewsResponse with _$TransitNewsResponse {
  const factory TransitNewsResponse({
    /// When the backend read the feed, under `asOf`, as an ISO-8601 UTC
    /// timestamp.
    required String asOf,

    /// Whether both collections came back empty, under `empty`. A valid
    /// state, not a failure — Home hides the section instead of erroring.
    required bool empty,

    /// Gochara events under `events`; absent on an empty feed.
    @Default(<TransitEventResponse>[]) List<TransitEventResponse> events,
  }) = _TransitNewsResponse;

  factory TransitNewsResponse.fromJson(Map<String, dynamic> json) =>
      _$TransitNewsResponseFromJson(json);
}

/// Wire shape of one `PanchangaEvent`
/// (`backend/src/modules/vedic/interfaces/vedic-rest.interface.ts`).
///
/// The partner returns richer facts than Home shows (`occursAtLocal`,
/// `longitude`, `nakshatraLord`, `pada`, `timezone`, `from`, `to`); only the
/// fields a row renders are modelled, so an unused field changing shape cannot
/// break the feed.
@freezed
abstract class TransitEventResponse with _$TransitEventResponse {
  const factory TransitEventResponse({
    /// Stable event identifier under `id`.
    required String id,

    /// The transiting planet under `planet`, e.g. `"Moon"`.
    required String planet,

    /// What the planet did, under `eventType`, in the engine's
    /// `Title_Case` spelling (e.g. `"Nakshatra_Change"`). Kept as a string
    /// because the engine owns this value set — [toEntity] narrows it, and
    /// an unrecognised value stays renderable rather than failing parsing.
    required String eventType,

    /// The sign occupied after the event, under `sign`.
    required String sign,

    /// The nakshatra occupied after the event, under `nakshatra`.
    required String nakshatra,

    /// When the event occurs, under `occursAtUtc`, as an ISO-8601 UTC
    /// timestamp. The `from` and `to` wire fields are position values, not
    /// timestamps, so they are intentionally not parsed as dates here.
    required String occursAtUtc,
  }) = _TransitEventResponse;

  factory TransitEventResponse.fromJson(Map<String, dynamic> json) =>
      _$TransitEventResponseFromJson(json);
}

extension TransitNewsResponseMapping on TransitNewsResponse {
  /// The feed's events as domain rows, newest window first.
  List<TransitEvent> toEntities() =>
      events.map((event) => event.toEntity()).toList(growable: false);
}

extension TransitEventResponseMapping on TransitEventResponse {
  TransitEvent toEntity() => TransitEvent(
    id: id,
    planet: planet,
    type: _eventType,
    sign: sign,
    nakshatra: nakshatra,
    occursAt: DateTime.parse(occursAtUtc).toLocal(),
  );

  /// Narrows the engine's `eventType` spelling, falling back to
  /// [TransitEventType.unknown] so a value added upstream costs one
  /// undescribed row rather than the whole feed.
  TransitEventType get _eventType => switch (eventType) {
    'Sign_Change' => TransitEventType.signChange,
    'Nakshatra_Change' => TransitEventType.nakshatraChange,
    'Pada_Change' => TransitEventType.padaChange,
    'Retrograde' => TransitEventType.retrograde,
    'Direct' => TransitEventType.direct,
    _ => TransitEventType.unknown,
  };
}
