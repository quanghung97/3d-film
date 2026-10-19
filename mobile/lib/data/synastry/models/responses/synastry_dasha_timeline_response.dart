import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

part 'synastry_dasha_timeline_response.freezed.dart';
part 'synastry_dasha_timeline_response.g.dart';

String _stringValue(Object? value) => value.toString();

@freezed
abstract class SynastryDashaEventResponse with _$SynastryDashaEventResponse {
  const factory SynastryDashaEventResponse({
    /// Classification of the transit event; unknown values fail fast.
    required SynastryDashaEventKind kind,

    /// Planet involved in the transit.
    required String planet,

    /// Event timestamp expressed in UTC.
    required String occursAtUtc,

    /// Engine-authored event description.
    required String detail,
  }) = _SynastryDashaEventResponse;

  factory SynastryDashaEventResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryDashaEventResponseFromJson(json);
}

@freezed
abstract class SynastryDashaSignalsResponse
    with _$SynastryDashaSignalsResponse {
  const factory SynastryDashaSignalsResponse({
    /// Relationship signal label for the point.
    @JsonKey(fromJson: _stringValue, toJson: _stringValue)
    required String relationship,

    /// Strength signal label for the point.
    @JsonKey(fromJson: _stringValue, toJson: _stringValue)
    required String strength,

    /// Source divisional-chart identifier.
    @JsonKey(fromJson: _stringValue, toJson: _stringValue)
    required String varga,

    /// Optional count of contributing events.
    int? eventDensity,
  }) = _SynastryDashaSignalsResponse;

  factory SynastryDashaSignalsResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryDashaSignalsResponseFromJson(json);
}

@freezed
abstract class SynastryDashaPointResponse with _$SynastryDashaPointResponse {
  const factory SynastryDashaPointResponse({
    /// First date of this point's range (YYYY-MM-DD).
    required String startDate,

    /// Last date of this point's range (YYYY-MM-DD).
    required String endDate,

    /// Date selected as representative of the range.
    required String representativeDate,

    /// Partner A's major dasha ruler; unknown identifiers use a display fallback.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet mahaLordA,

    /// Partner A's subperiod ruler; unknown identifiers use a display fallback.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet antarLordA,

    /// Partner A's nested ruler; unknown identifiers use a display fallback.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet pratyantarLordA,

    /// Partner B's major dasha ruler; unknown identifiers use a display fallback.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet mahaLordB,

    /// Partner B's subperiod ruler; unknown identifiers use a display fallback.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet antarLordB,

    /// Partner B's nested ruler; unknown identifiers use a display fallback.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet pratyantarLordB,

    /// Supportive, neutral or caution classification; unknown values fail.
    required SynastryDashaTag tag,

    /// Engine-calculated point score.
    required num score,

    /// Signals associated with this point.
    required SynastryDashaSignalsResponse signals,

    /// Localized engine explanation; absent or null for older saved timelines.
    String? meaning,

    /// Optional contributing event list.
    List<SynastryDashaEventResponse>? events,
  }) = _SynastryDashaPointResponse;

  factory SynastryDashaPointResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryDashaPointResponseFromJson(json);
}

@freezed
abstract class SynastryDashaTimelineResponse
    with _$SynastryDashaTimelineResponse {
  const factory SynastryDashaTimelineResponse({
    /// Requested `1y`, `3y`, or `7y` selection; unknown values fail fast.
    required SynastryWindowPreset windowPreset,

    /// Yearly or monthly aggregation from the engine; unknown values fail.
    required SynastryDashaGranularity granularity,

    /// Calendar anchor selected by the engine.
    required String anchorDate,

    /// Real timeline start date, never inferred from the preset.
    required String from,

    /// Real timeline end date, never inferred from the preset.
    required String to,

    /// Chronological timeline points.
    required List<SynastryDashaPointResponse> points,

    /// Number of merged points when returned by the engine.
    int? mergedCount,
  }) = _SynastryDashaTimelineResponse;

  factory SynastryDashaTimelineResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryDashaTimelineResponseFromJson(json);
}

extension SynastryDashaTimelineResponseMapping
    on SynastryDashaTimelineResponse {
  SynastryDashaTimeline toEntity() => SynastryDashaTimeline(
    windowPreset: windowPreset,
    granularity: granularity,
    anchorDate: anchorDate,
    from: from,
    to: to,
    mergedCount: mergedCount,
    points: points
        .map(
          (p) => SynastryDashaPoint(
            startDate: p.startDate,
            endDate: p.endDate,
            representativeDate: p.representativeDate,
            mahaLordA: p.mahaLordA,
            antarLordA: p.antarLordA,
            pratyantarLordA: p.pratyantarLordA,
            mahaLordB: p.mahaLordB,
            antarLordB: p.antarLordB,
            pratyantarLordB: p.pratyantarLordB,
            tag: p.tag,
            score: p.score,
            meaning: p.meaning,
            signals: SynastryDashaSignals(
              relationship: p.signals.relationship,
              strength: p.signals.strength,
              varga: p.signals.varga,
              eventDensity: p.signals.eventDensity,
            ),
            events: p.events
                ?.map(
                  (e) => SynastryDashaEvent(
                    kind: e.kind,
                    planet: e.planet,
                    occursAtUtc: e.occursAtUtc,
                    detail: e.detail,
                  ),
                )
                .toList(growable: false),
          ),
        )
        .toList(growable: false),
  );
}
