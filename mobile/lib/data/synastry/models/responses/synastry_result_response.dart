import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';

part 'synastry_result_response.freezed.dart';
part 'synastry_result_response.g.dart';

@freezed
abstract class SynastryKootaScoreResponse with _$SynastryKootaScoreResponse {
  const factory SynastryKootaScoreResponse({
    /// Canonical identity from `vedicFactor`, falling back to Vedic `factor`
    /// when absent/null. Partner-added values map to a safe `unknown` label.
    @JsonKey(
      unknownEnumValue: KootaFactorEnum.unknown,
      name: 'vedicFactor',
      readValue: _readKootaFactor,
    )
    required KootaFactorEnum vedicFactor,

    /// Earned points for this factor.
    required num score,

    /// Maximum available points for this factor.
    required num maxScore,

    /// Canonical engine-authored explanation of this factor.
    required String detail,

    /// Localized explanation from Core; missing/null on saved legacy reports.
    String? detailLabel,
  }) = _SynastryKootaScoreResponse;

  factory SynastryKootaScoreResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryKootaScoreResponseFromJson(json);
}

Object? _readKootaFactor(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? json['factor'];

extension SynastryKootaScoreResponseMapping on SynastryKootaScoreResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryKootaScore toEntity() => SynastryKootaScore(
    vedicFactor: vedicFactor,
    score: score,
    maxScore: maxScore,
    detail: detailLabel ?? detail,
  );
}

@freezed
abstract class SynastryAshtaKootaResponse with _$SynastryAshtaKootaResponse {
  const factory SynastryAshtaKootaResponse({
    /// Per-factor scores, usually eight entries.
    required List<SynastryKootaScoreResponse> scores,

    /// Earned points across the factors, including fractional scores.
    required num total,

    /// Highest possible aggregate score, normally 36.
    required num maxTotal,
  }) = _SynastryAshtaKootaResponse;

  factory SynastryAshtaKootaResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryAshtaKootaResponseFromJson(json);
}

extension SynastryAshtaKootaResponseMapping on SynastryAshtaKootaResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryAshtaKoota toEntity() => SynastryAshtaKoota(
    scores: scores.map((score) => score.toEntity()).toList(growable: false),
    total: total,
    maxTotal: maxTotal,
  );
}

@freezed
abstract class SynastryLagnaComparisonResponse
    with _$SynastryLagnaComparisonResponse {
  const factory SynastryLagnaComparisonResponse({
    /// Partner A rising sign; partner-added values map to a safe display-only
    /// `unknown` value.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) required ZodiacSign signA,

    /// Partner B rising sign; partner-added values map to `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) required ZodiacSign signB,

    /// Whether both rising signs match.
    required bool sameSign,

    /// Relationship between the two sign lords; unknown values fail fast.
    required SynastryLordRelationship lordRelationship,
  }) = _SynastryLagnaComparisonResponse;

  factory SynastryLagnaComparisonResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryLagnaComparisonResponseFromJson(json);
}

extension SynastryLagnaComparisonResponseMapping
    on SynastryLagnaComparisonResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryLagnaComparison toEntity() => SynastryLagnaComparison(
    signA: signA,
    signB: signB,
    sameSign: sameSign,
    lordRelationship: lordRelationship,
  );
}

@freezed
abstract class SynastryHouseOverlayResponse
    with _$SynastryHouseOverlayResponse {
  const factory SynastryHouseOverlayResponse({
    /// Planet whose house position is described. Partner-added planets map to
    /// the display-only `unknown` fallback.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet planet,

    /// `A` or `B`, owner of [planet]; unknown labels fail fast.
    required SynastryPartnerLabel ownerLabel,

    /// House in the other partner's chart, 1–12.
    required int houseInPartnerChart,
  }) = _SynastryHouseOverlayResponse;

  factory SynastryHouseOverlayResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryHouseOverlayResponseFromJson(json);
}

extension SynastryHouseOverlayResponseMapping on SynastryHouseOverlayResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryHouseOverlay toEntity() => SynastryHouseOverlay(
    planet: planet,
    ownerLabel: ownerLabel,
    houseInPartnerChart: houseInPartnerChart,
  );
}

@freezed
abstract class SynastryCrossAspectResponse with _$SynastryCrossAspectResponse {
  const factory SynastryCrossAspectResponse({
    /// Aspect source planet; partner-added values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet fromPlanet,

    /// `A` or `B` owning [fromPlanet]; unknown labels fail fast.
    required SynastryPartnerLabel fromOwner,

    /// Target house in the other chart.
    required int toHouseInOtherChart,

    /// `A` or `B` owning the target house; unknown labels fail fast.
    required SynastryPartnerLabel toOwner,

    /// Number of houses spanned by this aspect.
    required int houseCount,

    /// Engine-provided strength label.
    required String strength,
  }) = _SynastryCrossAspectResponse;

  factory SynastryCrossAspectResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryCrossAspectResponseFromJson(json);
}

extension SynastryCrossAspectResponseMapping on SynastryCrossAspectResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryCrossAspect toEntity() => SynastryCrossAspect(
    fromPlanet: fromPlanet,
    fromOwner: fromOwner,
    toHouseInOtherChart: toHouseInOtherChart,
    toOwner: toOwner,
    houseCount: houseCount,
    strength: strength,
  );
}

@freezed
abstract class SynastryTightConjunctionResponse
    with _$SynastryTightConjunctionResponse {
  const factory SynastryTightConjunctionResponse({
    /// Planet from partner A; partner-added values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet planetA,

    /// Planet from partner B; partner-added values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    required AstrologyPlanet planetB,

    /// Sign containing the conjunction; partner-added values map to `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) required ZodiacSign sign,

    /// Separation between planets in degrees.
    required double orbDegrees,
  }) = _SynastryTightConjunctionResponse;

  factory SynastryTightConjunctionResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$SynastryTightConjunctionResponseFromJson(json);
}

extension SynastryTightConjunctionResponseMapping
    on SynastryTightConjunctionResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryTightConjunction toEntity() => SynastryTightConjunction(
    planetA: planetA,
    planetB: planetB,
    sign: sign,
    orbDegrees: orbDegrees,
  );
}

@freezed
abstract class SynastryFactsResponse with _$SynastryFactsResponse {
  const factory SynastryFactsResponse({
    /// Planet-to-house overlays between charts.
    required List<SynastryHouseOverlayResponse> houseOverlay,

    /// Cross-chart aspect facts.
    required List<SynastryCrossAspectResponse> crossAspects,

    /// Close planetary conjunctions.
    required List<SynastryTightConjunctionResponse> tightConjunctions,

    /// Rising-sign relationship; absent from the Free preview projection.
    SynastryLagnaComparisonResponse? lagnaComparison,
  }) = _SynastryFactsResponse;

  factory SynastryFactsResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryFactsResponseFromJson(json);
}

extension SynastryFactsResponseMapping on SynastryFactsResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryFacts toEntity() => SynastryFacts(
    lagnaComparison: lagnaComparison?.toEntity(),
    houseOverlay: houseOverlay
        .map((overlay) => overlay.toEntity())
        .toList(growable: false),
    crossAspects: crossAspects
        .map((aspect) => aspect.toEntity())
        .toList(growable: false),
    tightConjunctions: tightConjunctions
        .map((conjunction) => conjunction.toEntity())
        .toList(growable: false),
  );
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

extension SynastryBirthInfoResponseMapping on SynastryBirthInfoResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryBirthInfo toEntity() => SynastryBirthInfo(
    date: date,
    time: time,
    place: place,
    latitude: latitude,
    longitude: longitude,
    timezone: timezone,
  );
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

extension SynastryPartnerInfoResponseMapping on SynastryPartnerInfoResponse {
  /// Converts this response to its corresponding domain entity.
  SynastryPartnerInfo toEntity() =>
      SynastryPartnerInfo(birthInfo: birthInfo.toEntity(), ascSign: ascSign);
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
    partnerA: partnerA.toEntity(),
    partnerB: partnerB.toEntity(),
    ashtaKoota: ashtaKoota.toEntity(),
    synastry: synastry.toEntity(),
  );
}
