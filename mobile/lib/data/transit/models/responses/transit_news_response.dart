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
/// The partner provides positions before/after the event, mode-specific
/// divisions/rulers, and an optional Markdown description for the detail.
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
    /// `Title_Case` spelling. An unrecognised value maps to
    /// [TransitEventType.unknown] so it stays renderable rather than failing
    /// the whole feed.
    @JsonKey(unknownEnumValue: TransitEventType.unknown)
    required TransitEventType eventType,

    /// When the event occurs, under `occursAtUtc`, as an ISO-8601 UTC
    /// timestamp. The `from` and `to` wire fields are position values, not
    /// timestamps, so they are intentionally not parsed as dates here.
    required String occursAtUtc,

    /// The sign occupied after the event, under `sign`. Falls back to
    /// [ZodiacSign.unknown] on an unrecognised value.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) required ZodiacSign sign,

    /// Position before the event under `from`; not a time or necessarily a sign.
    String? from,

    /// Position after the event under `to`; not a time or necessarily a sign.
    String? to,

    /// The Vedic nakshatra occupied after the event, under `nakshatra`.
    /// Absent when the backend serves the Western projection.
    String? nakshatra,

    /// Vedic ruler under `nakshatraLord`; absent in Western projection.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? nakshatraLord,

    /// Vedic division under `pada` (1–4); absent in Western projection.
    int? pada,

    /// The Western lunar mansion occupied after the event, under
    /// `lunarMansion`. Absent when the backend serves the Vedic projection.
    String? lunarMansion,

    /// Western lunar-mansion ruler under `mansionLord`; absent in Vedic mode.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? mansionLord,

    /// Western division under `mansionQuarter` (1–4); absent in Vedic mode.
    int? mansionQuarter,

    /// Partner-provided Markdown description under `description`.
    String? description,
  }) = _TransitEventResponse;

  factory TransitEventResponse.fromJson(Map<String, dynamic> json) =>
      _$TransitEventResponseFromJson(json);
}

/// Wire shape of one `TransitAspectDto`
/// (`backend/src/modules/home/dto/transit-aspect.dto.ts`).
///
/// The partner returns more than Home displays (`aspectType` prose, the
/// `*Local` timings, `timezone`, `orb`, `aspectSource`); only the fields the
/// cards and detail sheet use are modelled. `aspectType` in particular is
/// deliberately skipped — [aspectHouse] is its structured form and is what
/// the UI localizes.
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

    /// Partner-provided Markdown description under `description`.
    String? description,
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
    description: description,
    entryAt: DateTime.parse(entryAtUtc).toLocal(),
    exactAt: DateTime.parse(exactAtUtc).toLocal(),
    exitAt: DateTime.parse(exitAtUtc).toLocal(),
  );
}

extension TransitEventResponseMapping on TransitEventResponse {
  TransitEvent toEntity() => TransitEvent(
    id: id,
    planet: planet,
    type: eventType,
    sign: sign,
    nakshatra: nakshatra ?? lunarMansion ?? '',
    fromPosition: from,
    toPosition: to,
    ruler: nakshatraLord ?? mansionLord,
    division: pada ?? mansionQuarter,
    description: description,
    occursAt: DateTime.parse(occursAtUtc).toLocal(),
  );
}
