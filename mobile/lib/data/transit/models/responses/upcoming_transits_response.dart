import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/data/transit/models/responses/upcoming_transit_why_response.dart';
import 'package:astara/data/transit/models/responses/transit_narrative_window_response.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/shared/extensions/string_extensions.dart';

part 'upcoming_transits_response.freezed.dart';
part 'upcoming_transits_response.g.dart';

/// Wire shape of `GET /home/upcoming-transits`
/// (`backend/src/modules/home/dto/`, contract
/// `docs/specs/planning/home-upcoming-transits/`).
///
/// `asOf` and `empty` are not modelled: nothing reads the partner's query
/// anchor, and `empty` is `cards.isEmpty`.
@freezed
abstract class UpcomingTransitsResponse with _$UpcomingTransitsResponse {
  const factory UpcomingTransitsResponse({
    /// The user's transit cards under `cards`: a 90-day horizon plus the
    /// partner's lookback window, at most 20, in returned `sortAtUtc` order.
    /// Empty when the user has no partner chart yet or the window is quiet.
    @Default(<UpcomingTransitCardResponse>[])
    List<UpcomingTransitCardResponse> cards,
  }) = _UpcomingTransitsResponse;

  factory UpcomingTransitsResponse.fromJson(Map<String, dynamic> json) =>
      _$UpcomingTransitsResponseFromJson(json);
}

/// Wire shape of one `UpcomingTransitCardDto`.
///
/// Only what the orbit, detail and ask flow use is modelled; `kind`,
/// `highlighted`, `resonance` and the other milestones are deliberately
/// skipped. Text the partner has none of arrives as `''`.
@freezed
abstract class UpcomingTransitCardResponse with _$UpcomingTransitCardResponse {
  const factory UpcomingTransitCardResponse({
    /// Opaque card identifier under `id`; also the conversation snapshot's
    /// `eventId`.
    required String id,

    /// The partner's event type under `eventType`, passed through by the
    /// backend unnarrowed. A value this build does not know, such as an
    /// aspect card's, maps to [TransitEventType.unknown].
    @JsonKey(unknownEnumValue: TransitEventType.unknown)
    required TransitEventType eventType,

    /// The card's headline under `title`.
    required String title,

    /// The card's template-rendered reading under `narrative`.
    required String narrative,

    /// Technical prose for the detail under `astroNote`: display-mode planet
    /// names, the numbered house and the period lord.
    required String astroNote,

    /// When the card sorts under `sortAtUtc`, as an ISO-8601 UTC timestamp;
    /// the date the orbit shows.
    required String sortAtUtc,

    /// The transit's window under `milestones`.
    required UpcomingTransitMilestonesResponse milestones,

    /// Shared heading for the card's topics under `masterTitle`; absent on
    /// older backend responses.
    String? masterTitle,

    /// Routed transit house under `house`, from 1 through 12 when available.
    int? house,

    /// Ordered editorial angles under `topics`; empty or absent for older
    /// responses. Each angle supplies its own title, story and chat question.
    @Default(<UpcomingTransitTopicResponse>[])
    List<UpcomingTransitTopicResponse> topics,

    /// Classification under `timing`: just_happened, ongoing or future,
    /// relative to the partner's query anchor. Missing/null defaults to
    /// future for older responses; unrecognised values stay unknown.
    @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)
    @Default(UpcomingTransitTiming.future)
    UpcomingTransitTiming timing,

    /// Suggested questions under `chatQuestions`, in partner order; empty
    /// when absent or when the partner has no suggestions.
    @Default(<String>[]) List<String> chatQuestions,

    /// The card's first transiting planet under `planet` (`why.transit[0]`),
    /// also for a two-planet aspect card. Absent in a direct partner response;
    /// mapping then reads `why.transit[0].planet`. Unknown bodies stay safe.
    @UpcomingTransitPlanetConverter()
    @Default(AstrologyPlanet.unknown)
    AstrologyPlanet planet,

    /// The first planet's sign under `sign`; [ZodiacSign.unknown] when
    /// unrecognised or absent; mapping then uses `why.transit[0].sign`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown)
    @Default(ZodiacSign.unknown)
    ZodiacSign sign,

    /// All chart connections under `why`; absent in older backend responses.
    UpcomingTransitWhyResponse? why,

    /// Optional reading period under `narrativeWindow`, distinct from sort order.
    TransitNarrativeWindowResponse? narrativeWindow,
  }) = _UpcomingTransitCardResponse;

  factory UpcomingTransitCardResponse.fromJson(Map<String, dynamic> json) =>
      _$UpcomingTransitCardResponseFromJson(json);
}

/// Wire shape of one `UpcomingTransitTopic` in a reworked card.
@freezed
abstract class UpcomingTransitTopicResponse
    with _$UpcomingTransitTopicResponse {
  const factory UpcomingTransitTopicResponse({
    /// Stable identifier for this topic under `topicId`.
    required String topicId,

    /// Short navigation label under `label`.
    required String label,

    /// Topic-specific editorial heading under `title`.
    required String title,

    /// Topic-specific reading under `narrative`.
    required String narrative,

    /// Suggested question under `chatQuestion`.
    required String chatQuestion,
  }) = _UpcomingTransitTopicResponse;

  factory UpcomingTransitTopicResponse.fromJson(Map<String, dynamic> json) =>
      _$UpcomingTransitTopicResponseFromJson(json);
}

extension UpcomingTransitTopicResponseMapping on UpcomingTransitTopicResponse {
  TransitEventTopic toEntity() => TransitEventTopic(
    topicId: topicId,
    label: label,
    title: title,
    narrative: narrative,
    chatQuestion: chatQuestion,
  );
}

/// Wire shape of a card's `milestones`; `earlierMilestoneMissing` is unused.
@freezed
abstract class UpcomingTransitMilestonesResponse
    with _$UpcomingTransitMilestonesResponse {
  const factory UpcomingTransitMilestonesResponse({
    /// When the transit comes into range under `entryAtUtc`, as an ISO-8601
    /// UTC timestamp; null when the partner has no entry time.
    String? entryAtUtc,

    /// When the transit is exact under `exactAtUtc`, as an ISO-8601 UTC
    /// timestamp; null when the partner has no exact time.
    String? exactAtUtc,

    /// When the transit leaves range under `exitAtUtc`, as an ISO-8601 UTC
    /// timestamp; null when the partner has no exit time.
    String? exitAtUtc,
  }) = _UpcomingTransitMilestonesResponse;

  factory UpcomingTransitMilestonesResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$UpcomingTransitMilestonesResponseFromJson(json);
}

extension UpcomingTransitsResponseMapping on UpcomingTransitsResponse {
  /// The cards as the orbit's transits, in the partner's order. A card whose
  /// planet this build does not know is dropped: the orbit draws each
  /// transit as its planet and has nothing to draw for it.
  List<TransitEvent> toEntities() => cards
      .map((card) => card.toEntity())
      .where((event) => event.planet != AstrologyPlanet.unknown)
      .toList(growable: false);
}

extension UpcomingTransitCardResponseMapping on UpcomingTransitCardResponse {
  TransitEvent toEntity() => TransitEvent(
    id: id,
    planet: planet == AstrologyPlanet.unknown
        ? why?.transit.firstOrNull?.planet ?? AstrologyPlanet.unknown
        : planet,
    type: eventType,
    timing: timing,
    sign: sign == ZodiacSign.unknown
        ? why?.transit.firstOrNull?.sign ?? ZodiacSign.unknown
        : sign,
    // An upcoming card names no nakshatra; its headline is the card title.
    nakshatra: '',
    occursAt:
        (narrativeWindow?.startAtUtc.toDateTimeOrNull ??
                DateTime.parse(sortAtUtc))
            .toLocal(),
    narrativeWindow: narrativeWindow?.toEntity(),
    title: _present(title),
    description: _present(narrative),
    astroNote: _present(astroNote),
    masterTitle: masterTitle,
    house: house,
    topics: topics.map((topic) => topic.toEntity()).toList(growable: false),
    why: why?.toEntity(),
    chatQuestions: chatQuestions
        .where((question) => !question.isNullOrBlank)
        .toList(growable: false),
    entryAt: milestones.entryAtUtc.isNullOrBlank
        ? null
        : DateTime.parse(milestones.entryAtUtc!).toLocal(),
    exactAt: milestones.exactAtUtc.isNullOrBlank
        ? null
        : DateTime.parse(milestones.exactAtUtc!).toLocal(),
    exitAt: milestones.exitAtUtc.isNullOrBlank
        ? null
        : DateTime.parse(milestones.exitAtUtc!).toLocal(),
  );
}

/// The partner sends `''` for text it has none of; the entity says absent.
String? _present(String text) => text.isNullOrBlank ? null : text;
