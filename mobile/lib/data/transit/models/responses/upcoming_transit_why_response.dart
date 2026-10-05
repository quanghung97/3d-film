import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';

part 'upcoming_transit_why_response.freezed.dart';
part 'upcoming_transit_why_response.g.dart';

/// Accepts both Vedic node names and the partner's Western node aliases.
class UpcomingTransitPlanetConverter
    implements JsonConverter<AstrologyPlanet, String> {
  const UpcomingTransitPlanetConverter();

  @override
  AstrologyPlanet fromJson(String json) => switch (json) {
    'North Node' => AstrologyPlanet.rahu,
    'South Node' => AstrologyPlanet.ketu,
    _ => AstrologyPlanet.values.firstWhere(
      (planet) => planet.wireValue == json,
      orElse: () => AstrologyPlanet.unknown,
    ),
  };

  @override
  String toJson(AstrologyPlanet planet) => planet.wireValue;
}

/// Structured `why` returned with an upcoming transit card.
@freezed
abstract class UpcomingTransitWhyResponse with _$UpcomingTransitWhyResponse {
  const factory UpcomingTransitWhyResponse({
    /// Calculation vocabulary under `mode`: `western` or `vedic`.
    required AstrologyMode mode,

    /// All transiting bodies under `transit`, in partner order.
    @Default(<UpcomingTransitFactResponse>[])
    List<UpcomingTransitFactResponse> transit,

    /// Current period lords and their natal houses under `dashaPeriods`.
    @Default(<UpcomingTransitDashaPeriodResponse>[])
    List<UpcomingTransitDashaPeriodResponse> dashaPeriods,

    /// Direct/indirect period links under `matches`; empty for no resonance.
    @Default(<UpcomingTransitMatchResponse>[])
    List<UpcomingTransitMatchResponse> matches,

    /// Strongest link under `primaryMatch`; absent when none matched.
    UpcomingTransitMatchResponse? primaryMatch,

    /// Partner-authored labels for affected houses under `houseThemes`.
    @Default(<UpcomingTransitHouseThemeResponse>[])
    List<UpcomingTransitHouseThemeResponse> houseThemes,
  }) = _UpcomingTransitWhyResponse;

  factory UpcomingTransitWhyResponse.fromJson(Map<String, dynamic> json) =>
      _$UpcomingTransitWhyResponseFromJson(json);
}

@freezed
abstract class UpcomingTransitFactResponse with _$UpcomingTransitFactResponse {
  const factory UpcomingTransitFactResponse({
    /// Transiting body under `planet`; includes Western node aliases.
    @UpcomingTransitPlanetConverter() required AstrologyPlanet planet,

    /// Its zodiac sign under `sign`; unknown values remain renderable.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) required ZodiacSign sign,

    /// Linked chart house under `house`, numbered 1–12.
    required int house,

    /// Partner-owned link source under `source`, e.g. `aspect` or `ingress`.
    required String source,
  }) = _UpcomingTransitFactResponse;

  factory UpcomingTransitFactResponse.fromJson(Map<String, dynamic> json) =>
      _$UpcomingTransitFactResponseFromJson(json);
}

@freezed
abstract class UpcomingTransitDashaPeriodResponse
    with _$UpcomingTransitDashaPeriodResponse {
  const factory UpcomingTransitDashaPeriodResponse({
    /// Period depth under `tier`: `maha`, `antar`, `praty`, or unknown.
    @JsonKey(unknownEnumValue: TransitDashaTier.unknown)
    required TransitDashaTier tier,

    /// Period ruler under `lord`; includes North/South Node aliases.
    @UpcomingTransitPlanetConverter() required AstrologyPlanet lord,

    /// Houses ruled by the lord under `governedHouses`; empty for nodes.
    @Default(<int>[]) List<int> governedHouses,

    /// Natal placement under `occupiedHouse`; absent when unknown.
    int? occupiedHouse,

    /// Houses activated by this period under `activatedHouses`.
    @Default(<int>[]) List<int> activatedHouses,
  }) = _UpcomingTransitDashaPeriodResponse;

  factory UpcomingTransitDashaPeriodResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$UpcomingTransitDashaPeriodResponseFromJson(json);
}

@freezed
abstract class UpcomingTransitMatchResponse
    with _$UpcomingTransitMatchResponse {
  const factory UpcomingTransitMatchResponse({
    /// Matched period depth under `tier`; unknown values are preserved safely.
    @JsonKey(unknownEnumValue: TransitDashaTier.unknown)
    required TransitDashaTier tier,

    /// Matched period ruler under `lord`; accepts Western node aliases.
    @UpcomingTransitPlanetConverter() required AstrologyPlanet lord,

    /// Link strength under `relation`: `direct`, `indirect`, or unknown.
    @JsonKey(unknownEnumValue: TransitMatchRelation.unknown)
    required TransitMatchRelation relation,

    /// Body linked to the ruler under `planet`; accepts Western node aliases.
    @UpcomingTransitPlanetConverter() required AstrologyPlanet planet,

    /// Linked body's position under `sign`; unknown values remain renderable.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) required ZodiacSign sign,

    /// Linked chart house under `house`, numbered 1–12.
    required int house,

    /// Matched ruler's houses under `governedHouses`; empty for nodes.
    @Default(<int>[]) List<int> governedHouses,

    /// Matched ruler's natal placement under `occupiedHouse`; may be absent.
    int? occupiedHouse,
  }) = _UpcomingTransitMatchResponse;

  factory UpcomingTransitMatchResponse.fromJson(Map<String, dynamic> json) =>
      _$UpcomingTransitMatchResponseFromJson(json);
}

@freezed
abstract class UpcomingTransitHouseThemeResponse
    with _$UpcomingTransitHouseThemeResponse {
  const factory UpcomingTransitHouseThemeResponse({
    /// Affected chart house under `house`, numbered 1–12.
    required int house,

    /// Partner-authored house meaning under `theme`; kept as supplied.
    required String theme,
  }) = _UpcomingTransitHouseThemeResponse;

  factory UpcomingTransitHouseThemeResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$UpcomingTransitHouseThemeResponseFromJson(json);
}

extension UpcomingTransitWhyResponseMapping on UpcomingTransitWhyResponse {
  TransitWhy toEntity() => TransitWhy(
    mode: mode,
    transit: transit
        .map(
          (fact) => TransitWhyFact(
            planet: fact.planet,
            sign: fact.sign,
            house: fact.house,
            source: fact.source,
          ),
        )
        .toList(growable: false),
    dashaPeriods: dashaPeriods
        .map(
          (period) => TransitDashaPeriod(
            tier: period.tier,
            lord: period.lord,
            governedHouses: period.governedHouses,
            occupiedHouse: period.occupiedHouse,
            activatedHouses: period.activatedHouses,
          ),
        )
        .toList(growable: false),
    matches: matches.map((match) => match.toEntity()).toList(growable: false),
    primaryMatch: primaryMatch?.toEntity(),
    houseThemes: houseThemes
        .map(
          (theme) => TransitHouseTheme(house: theme.house, theme: theme.theme),
        )
        .toList(growable: false),
  );
}

extension UpcomingTransitMatchResponseMapping on UpcomingTransitMatchResponse {
  TransitWhyMatch toEntity() => TransitWhyMatch(
    tier: tier,
    lord: lord,
    relation: relation,
    planet: planet,
    sign: sign,
    house: house,
    governedHouses: governedHouses,
    occupiedHouse: occupiedHouse,
  );
}

extension TransitWhyResponseMapping on TransitWhy {
  /// Same structured payload for the encrypted local cache.
  UpcomingTransitWhyResponse toResponse() => UpcomingTransitWhyResponse(
    mode: mode,
    transit: transit
        .map(
          (fact) => UpcomingTransitFactResponse(
            planet: fact.planet,
            sign: fact.sign,
            house: fact.house,
            source: fact.source,
          ),
        )
        .toList(growable: false),
    dashaPeriods: dashaPeriods
        .map(
          (period) => UpcomingTransitDashaPeriodResponse(
            tier: period.tier,
            lord: period.lord,
            governedHouses: period.governedHouses,
            occupiedHouse: period.occupiedHouse,
            activatedHouses: period.activatedHouses,
          ),
        )
        .toList(growable: false),
    matches: matches.map((match) => match.toResponse()).toList(growable: false),
    primaryMatch: primaryMatch?.toResponse(),
    houseThemes: houseThemes
        .map(
          (theme) => UpcomingTransitHouseThemeResponse(
            house: theme.house,
            theme: theme.theme,
          ),
        )
        .toList(growable: false),
  );
}

extension TransitWhyMatchResponseMapping on TransitWhyMatch {
  UpcomingTransitMatchResponse toResponse() => UpcomingTransitMatchResponse(
    tier: tier,
    lord: lord,
    relation: relation,
    planet: planet,
    sign: sign,
    house: house,
    governedHouses: governedHouses,
    occupiedHouse: occupiedHouse,
  );
}
