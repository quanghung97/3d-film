import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';

part 'synastry_result_response.freezed.dart';
part 'synastry_result_response.g.dart';

@freezed
abstract class SynastryKootaScoreResponse with _$SynastryKootaScoreResponse {
  const factory SynastryKootaScoreResponse({
    /// Name of one of the eight compatibility factors.
    required String factor,

    /// Earned points for this factor.
    required num score,

    /// Maximum available points for this factor.
    required num maxScore,

    /// Engine-authored explanation of this factor.
    required String detail,
  }) = _SynastryKootaScoreResponse;

  factory SynastryKootaScoreResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryKootaScoreResponseFromJson(json);
}

@freezed
abstract class SynastryAshtaKootaResponse with _$SynastryAshtaKootaResponse {
  const factory SynastryAshtaKootaResponse({
    /// Per-factor scores, usually eight entries.
    required List<SynastryKootaScoreResponse> scores,

    /// Earned score across the factors.
    required int total,

    /// Highest possible aggregate score, normally 36.
    required int maxTotal,
  }) = _SynastryAshtaKootaResponse;

  factory SynastryAshtaKootaResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryAshtaKootaResponseFromJson(json);
}

@freezed
abstract class SynastryLagnaComparisonResponse
    with _$SynastryLagnaComparisonResponse {
  const factory SynastryLagnaComparisonResponse({
    /// Partner A rising sign.
    required String signA,

    /// Partner B rising sign.
    required String signB,

    /// Whether both rising signs match.
    required bool sameSign,

    /// Relationship between the two sign lords.
    required SynastryLordRelationship lordRelationship,
  }) = _SynastryLagnaComparisonResponse;

  factory SynastryLagnaComparisonResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryLagnaComparisonResponseFromJson(json);
}

@freezed
abstract class SynastryHouseOverlayResponse
    with _$SynastryHouseOverlayResponse {
  const factory SynastryHouseOverlayResponse({
    /// Planet whose house position is described.
    required String planet,

    /// `A` or `B`, owner of [planet].
    required SynastryPartnerLabel ownerLabel,

    /// House in the other partner's chart, 1–12.
    required int houseInPartnerChart,
  }) = _SynastryHouseOverlayResponse;

  factory SynastryHouseOverlayResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryHouseOverlayResponseFromJson(json);
}

@freezed
abstract class SynastryCrossAspectResponse with _$SynastryCrossAspectResponse {
  const factory SynastryCrossAspectResponse({
    /// Aspect source planet.
    required String fromPlanet,

    /// `A` or `B` owning [fromPlanet].
    required SynastryPartnerLabel fromOwner,

    /// Target house in the other chart.
    required int toHouseInOtherChart,

    /// `A` or `B` owning the target house.
    required SynastryPartnerLabel toOwner,

    /// Number of houses spanned by this aspect.
    required int houseCount,

    /// Engine-provided strength label.
    required String strength,
  }) = _SynastryCrossAspectResponse;

  factory SynastryCrossAspectResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryCrossAspectResponseFromJson(json);
}

@freezed
abstract class SynastryTightConjunctionResponse
    with _$SynastryTightConjunctionResponse {
  const factory SynastryTightConjunctionResponse({
    /// Planet from partner A.
    required String planetA,

    /// Planet from partner B.
    required String planetB,

    /// Sign containing the conjunction.
    required String sign,

    /// Separation between planets in degrees.
    required double orbDegrees,
  }) = _SynastryTightConjunctionResponse;

  factory SynastryTightConjunctionResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$SynastryTightConjunctionResponseFromJson(json);
}

@freezed
abstract class SynastryFactsResponse with _$SynastryFactsResponse {
  const factory SynastryFactsResponse({
    /// Rising-sign relationship for the pair.
    required SynastryLagnaComparisonResponse lagnaComparison,

    /// Planet-to-house overlays between charts.
    required List<SynastryHouseOverlayResponse> houseOverlay,

    /// Cross-chart aspect facts.
    required List<SynastryCrossAspectResponse> crossAspects,

    /// Close planetary conjunctions.
    required List<SynastryTightConjunctionResponse> tightConjunctions,
  }) = _SynastryFactsResponse;

  factory SynastryFactsResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryFactsResponseFromJson(json);
}

@freezed
abstract class SynastryBirthInfoResponse with _$SynastryBirthInfoResponse {
  const factory SynastryBirthInfoResponse({
    /// Calendar birth date in `YYYY-MM-DD`.
    required String date,

    /// Birth wall-clock time in `HH:mm:ss`.
    required String time,

    /// Name of the birth location.
    required String place,

    /// Birth latitude, decimal degrees.
    required double latitude,

    /// Birth longitude, decimal degrees.
    required double longitude,

    /// IANA timezone at birth.
    required String timezone,
  }) = _SynastryBirthInfoResponse;

  factory SynastryBirthInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryBirthInfoResponseFromJson(json);
}

@freezed
abstract class SynastryPartnerInfoResponse with _$SynastryPartnerInfoResponse {
  const factory SynastryPartnerInfoResponse({
    /// Engine's birth details for one partner.
    required SynastryBirthInfoResponse birthInfo,

    /// Rising sign computed for this partner.
    required String ascSign,
  }) = _SynastryPartnerInfoResponse;

  factory SynastryPartnerInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryPartnerInfoResponseFromJson(json);
}

@freezed
abstract class SynastryResultResponse with _$SynastryResultResponse {
  const factory SynastryResultResponse({
    /// Core-vedic calculation mode for this result.
    required AstrologyMode mode,

    /// The first partner's birth and rising sign.
    required SynastryPartnerInfoResponse partnerA,

    /// The second partner's birth and rising sign.
    required SynastryPartnerInfoResponse partnerB,

    /// Eight-factor compatibility score.
    required SynastryAshtaKootaResponse ashtaKoota,

    /// Chart comparison/overlay facts.
    required SynastryFactsResponse synastry,
  }) = _SynastryResultResponse;

  factory SynastryResultResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryResultResponseFromJson(json);
}

extension SynastryResultResponseMapping on SynastryResultResponse {
  SynastryCompatibilityResult toEntity() => SynastryCompatibilityResult(
    mode: mode,
    partnerA: _partnerToEntity(partnerA),
    partnerB: _partnerToEntity(partnerB),
    ashtaKoota: SynastryAshtaKoota(
      scores: ashtaKoota.scores
          .map(
            (s) => SynastryKootaScore(
              factor: s.factor,
              score: s.score,
              maxScore: s.maxScore,
              detail: s.detail,
            ),
          )
          .toList(growable: false),
      total: ashtaKoota.total,
      maxTotal: ashtaKoota.maxTotal,
    ),
    synastry: SynastryFacts(
      lagnaComparison: SynastryLagnaComparison(
        signA: synastry.lagnaComparison.signA,
        signB: synastry.lagnaComparison.signB,
        sameSign: synastry.lagnaComparison.sameSign,
        lordRelationship: synastry.lagnaComparison.lordRelationship,
      ),
      houseOverlay: synastry.houseOverlay
          .map(
            (h) => SynastryHouseOverlay(
              planet: h.planet,
              ownerLabel: h.ownerLabel,
              houseInPartnerChart: h.houseInPartnerChart,
            ),
          )
          .toList(growable: false),
      crossAspects: synastry.crossAspects
          .map(
            (a) => SynastryCrossAspect(
              fromPlanet: a.fromPlanet,
              fromOwner: a.fromOwner,
              toHouseInOtherChart: a.toHouseInOtherChart,
              toOwner: a.toOwner,
              houseCount: a.houseCount,
              strength: a.strength,
            ),
          )
          .toList(growable: false),
      tightConjunctions: synastry.tightConjunctions
          .map(
            (c) => SynastryTightConjunction(
              planetA: c.planetA,
              planetB: c.planetB,
              sign: c.sign,
              orbDegrees: c.orbDegrees,
            ),
          )
          .toList(growable: false),
    ),
  );

  SynastryPartnerInfo _partnerToEntity(SynastryPartnerInfoResponse partner) =>
      SynastryPartnerInfo(
        ascSign: partner.ascSign,
        birthInfo: SynastryBirthInfo(
          date: partner.birthInfo.date,
          time: partner.birthInfo.time,
          place: partner.birthInfo.place,
          latitude: partner.birthInfo.latitude,
          longitude: partner.birthInfo.longitude,
          timezone: partner.birthInfo.timezone,
        ),
      );
}
