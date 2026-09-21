import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';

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

    /// Drishti aspect cycles under `aspects`; absent on an empty feed.
    @Default(<TransitAspectResponse>[]) List<TransitAspectResponse> aspects,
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

    /// The transiting planet under `planet`, e.g. `"Moon"`. An unrecognised
    /// body decodes to [AstrologyPlanet.unknown] instead of throwing, so a
    /// body added upstream costs one row rather than the whole feed.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet planet,

    /// What the planet did, under `eventType`, in the engine's
    /// `Title_Case` spelling (e.g. `"Nakshatra_Change"`). Kept as a string
    /// because the engine owns this value set — [toEntity] narrows it, and
    /// an unrecognised value stays renderable rather than failing parsing.
    required String eventType,

    /// The sign occupied after the event, under `sign`. Falls back to
    /// [ZodiacSign.unknown] on an unrecognised value.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown)
    required ZodiacSign sign,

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

/// Wire shape of one `TransitAspectDto`
/// (`backend/src/modules/home/dto/transit-aspect.dto.ts`).
///
/// The partner returns more than a Home row shows (`aspectType` prose, the
/// `*Local` timings, `timezone`, `orb`, `aspectSource`); only the fields a row
/// renders are modelled, so an unused field changing shape cannot break the
/// feed. `aspectType` in particular is deliberately skipped — [aspectHouse] is
/// its structured form and is what the UI localizes.
@freezed
abstract class TransitAspectResponse with _$TransitAspectResponse {
  const factory TransitAspectResponse({
    /// The partner's pair + aspect identity under `pairKey`, e.g.
    /// `"Saturn:Venus:7th House"`.
    required String pairKey,

    /// The planet casting the aspect, under `aspectingPlanet`. Drishti is
    /// directional, so this side is not interchangeable with the other.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet aspectingPlanet,

    /// The planet receiving the aspect, under `aspectedPlanet`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet aspectedPlanet,

    /// The sign the casting planet occupies, under `aspectingSign`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown)
    required ZodiacSign aspectingSign,

    /// The sign the receiving planet occupies, under `aspectedSign`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown)
    required ZodiacSign aspectedSign,

    /// The whole-sign Drishti house under `aspectHouse`, 1–12.
    required int aspectHouse,

    /// The backend's derived Western wording under
    /// `westernEquivalentAspectType`.
    ///
    /// `UNKNOWN` is an official wire value, but the field is still optional
    /// with an `unknown` default: a backend older than the derivation omits
    /// it entirely, and a required enum would throw on the whole payload —
    /// blanking the section over one absent display label. Western mode then
    /// falls back to neutral "aspects" wording; Vedic is unaffected, since it
    /// renders from [aspectHouse].
    @JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown)
    @Default(WesternEquivalentAspectType.unknown)
    WesternEquivalentAspectType westernEquivalentAspectType,

    /// Whether the casting planet is retrograde, under `aspectingRetrograde`.
    required bool aspectingRetrograde,

    /// Whether the receiving planet is retrograde, under `aspectedRetrograde`.
    required bool aspectedRetrograde,

    /// When the aspect comes into range, under `entryAtUtc`, as an ISO-8601
    /// UTC timestamp.
    required String entryAtUtc,

    /// The exact Drishti moment, under `exactAtUtc`. Drishti-derived, not the
    /// exact moment of a degree-based Western aspect.
    required String exactAtUtc,

    /// When the aspect passes out of range, under `exitAtUtc`.
    required String exitAtUtc,
  }) = _TransitAspectResponse;

  factory TransitAspectResponse.fromJson(Map<String, dynamic> json) =>
      _$TransitAspectResponseFromJson(json);
}

extension TransitNewsResponseMapping on TransitNewsResponse {
  /// The feed's events as domain rows, newest window first.
  List<TransitEvent> toEntities() =>
      events.map((event) => event.toEntity()).toList(growable: false);

  /// The feed's aspect cycles as domain rows.
  List<TransitAspect> toAspects() =>
      aspects.map((aspect) => aspect.toEntity()).toList(growable: false);
}

extension TransitAspectResponseMapping on TransitAspectResponse {
  TransitAspect toEntity() => TransitAspect(
    pairKey: pairKey,
    aspectingPlanet: aspectingPlanet,
    aspectedPlanet: aspectedPlanet,
    aspectingSign: aspectingSign,
    aspectedSign: aspectedSign,
    aspectHouse: aspectHouse,
    westernEquivalentAspectType: westernEquivalentAspectType,
    aspectingRetrograde: aspectingRetrograde,
    aspectedRetrograde: aspectedRetrograde,
    entryAt: DateTime.parse(entryAtUtc).toLocal(),
    exactAt: DateTime.parse(exactAtUtc).toLocal(),
    exitAt: DateTime.parse(exitAtUtc).toLocal(),
  );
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
