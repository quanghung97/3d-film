import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/data/astrology/models/responses/chart_life_period_mapping.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';

part 'partner_chart_result_response.freezed.dart';
part 'partner_chart_result_response.g.dart';

/// Transport model for backend `PartnerChartResult`.
///
/// The backend discriminates the payload with `mode`: Vedic results expose
/// `dasha`/`varga`, while Western results expose `period`/`harmonicCharts`.
@Freezed(fromJson: true, toJson: true, unionKey: 'mode')
sealed class PartnerChartResultResponse with _$PartnerChartResultResponse {
  /// Vedic chart result under `mode: 'vedic'`.
  @FreezedUnionValue('vedic')
  const factory PartnerChartResultResponse.vedic({
    /// Whether this is an enrichment chart.
    bool? isEnrichment,

    /// Birth data echoed by the chart engine.
    PartnerChartBirthInfoResponse? birthInfo,

    /// Moon longitude in degrees, or null when unavailable.
    double? moonLongitude,

    /// Vedic ascendant details.
    VedicPartnerChartAscendantResponse? ascendant,

    /// Vedic houses in chart order.
    List<VedicPartnerChartHouseResponse>? houses,

    /// Vimshottari dasha data.
    PartnerChartDashaResponse? dasha,

    /// Optional divisional-chart positions keyed by engine-defined names.
    Map<String, Map<String, PartnerChartVargaPositionResponse>>? varga,
  }) = VedicPartnerChartResultResponse;

  /// Western chart result under `mode: 'western'`.
  @FreezedUnionValue('western')
  const factory PartnerChartResultResponse.western({
    /// Whether this is an enrichment chart.
    bool? isEnrichment,

    /// Birth data echoed by the chart engine.
    PartnerChartBirthInfoResponse? birthInfo,

    /// Moon longitude in degrees, or null when unavailable.
    double? moonLongitude,

    /// Western ascendant details.
    WesternPartnerChartAscendantResponse? ascendant,

    /// Western houses in chart order.
    List<WesternPartnerChartHouseResponse>? houses,

    /// Planetary period data.
    PartnerChartPeriodResponse? period,

    /// Optional harmonic-chart payload keyed by engine-defined names.
    Map<String, Map<String, Map<String, dynamic>>>? harmonicCharts,
  }) = WesternPartnerChartResultResponse;

  /// Decodes either the Vedic or Western chart variant from its `mode` key.
  factory PartnerChartResultResponse.fromJson(Map<String, dynamic> json) =>
      _$PartnerChartResultResponseFromJson(json);
}

extension PartnerChartResultResponseMode on PartnerChartResultResponse {
  /// Calculation system represented by this response variant.
  AstrologyMode get mode => switch (this) {
    VedicPartnerChartResultResponse() => AstrologyMode.vedic,
    WesternPartnerChartResultResponse() => AstrologyMode.western,
  };
}

/// Transport representation of the chart engine's echoed birth details.
@freezed
abstract class PartnerChartBirthInfoResponse
    with _$PartnerChartBirthInfoResponse {
  const factory PartnerChartBirthInfoResponse({
    /// Birth date in `YYYY-MM-DD` format.
    String? date,

    /// Birth time in `HH:mm:ss` format.
    String? time,

    /// Birth place label used by the engine.
    String? place,

    /// Birth latitude in decimal degrees.
    double? latitude,

    /// Birth longitude in decimal degrees.
    double? longitude,

    /// IANA timezone at the birth place.
    String? timezone,

    /// Profile gender under the backend's `male`/`female`/`other` values.
    SynastryProfileGender? gender,
  }) = _PartnerChartBirthInfoResponse;

  factory PartnerChartBirthInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$PartnerChartBirthInfoResponseFromJson(json);
}

/// One planet-to-house aspect returned by the chart engine.
@freezed
abstract class PartnerChartAspectResponse with _$PartnerChartAspectResponse {
  const factory PartnerChartAspectResponse({
    /// Planet producing the aspect; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet,

    /// Number of houses covered by the aspect.
    int? houseCount,

    /// Provider-authored aspect strength label.
    String? strength,
  }) = _PartnerChartAspectResponse;

  factory PartnerChartAspectResponse.fromJson(Map<String, dynamic> json) =>
      _$PartnerChartAspectResponseFromJson({
        ...json,
        'planet': _canonicalWesternNode(json['planet']),
      });
}

/// Shared transport fields for a Vedic planet.
@freezed
abstract class VedicPartnerChartPlanetResponse
    with _$VedicPartnerChartPlanetResponse {
  const factory VedicPartnerChartPlanetResponse({
    /// Planet name; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet,

    /// Zodiac sign occupied by the planet; unknown additive values map to
    /// `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,

    /// Provider-formatted position in degrees.
    String? degree,

    /// Retrograde (`R`) or direct (`D`) motion marker.
    PartnerChartPlanetMotion? motion,

    /// Provider-formatted orbital speed.
    String? speed,

    /// Provider-authored status label.
    String? status,

    /// Provider-authored status category.
    String? statusCategory,

    /// Whether the planet is combust.
    bool? isCombust,

    /// Combustion subtype, or null when not combust.
    String? combustType,

    /// Distance from the Sun in provider-defined units.
    double? sunDistance,

    /// Sanskrit planet name.
    String? sanskrit,

    /// Vedic lunar mansion name.
    String? nakshatra,

    /// Lunar-mansion ruler; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? nakshatraLord,

    /// Lunar-mansion quarter, normally 1–4.
    int? pada,

    /// Provider-authored planetary state label.
    String? avastha,

    /// Whether the planet is vargottama, when reported.
    bool? isVargottama,
  }) = _VedicPartnerChartPlanetResponse;

  factory VedicPartnerChartPlanetResponse.fromJson(Map<String, dynamic> json) =>
      _$VedicPartnerChartPlanetResponseFromJson(json);
}

/// Shared transport fields for a Western planet.
@freezed
abstract class WesternPartnerChartPlanetResponse
    with _$WesternPartnerChartPlanetResponse {
  const factory WesternPartnerChartPlanetResponse({
    /// Planet name; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet,

    /// Zodiac sign occupied by the planet; unknown additive values map to
    /// `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,

    /// Provider-formatted position in degrees.
    String? degree,

    /// Retrograde (`R`) or direct (`D`) motion marker.
    PartnerChartPlanetMotion? motion,

    /// Provider-formatted orbital speed.
    String? speed,

    /// Provider-authored status label.
    String? status,

    /// Provider-authored status category.
    String? statusCategory,

    /// Whether the planet is combust.
    bool? isCombust,

    /// Combustion subtype, or null when not combust.
    String? combustType,

    /// Distance from the Sun in provider-defined units.
    double? sunDistance,

    /// Western lunar mansion name.
    String? lunarMansion,

    /// Lunar-mansion ruler; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? mansionLord,

    /// Lunar-mansion quarter, normally 1–4.
    int? mansionQuarter,

    /// Provider-authored maturity state label.
    String? maturityStage,

    /// Whether the engine considers this chart internally consistent.
    bool? isChartConsistent,
  }) = _WesternPartnerChartPlanetResponse;

  factory WesternPartnerChartPlanetResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$WesternPartnerChartPlanetResponseFromJson({
    ...json,
    'planet': _canonicalWesternNode(json['planet']),
    if (json.containsKey('mansionLord'))
      'mansionLord': _canonicalWesternNode(json['mansionLord']),
  });
}

/// Vedic ascendant transport object.
@freezed
abstract class VedicPartnerChartAscendantResponse
    with _$VedicPartnerChartAscendantResponse {
  const factory VedicPartnerChartAscendantResponse({
    /// Ascendant degree in provider format.
    String? degree,

    /// Ascendant zodiac sign; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,

    /// Ascendant lunar mansion.
    String? nakshatra,

    /// Lunar-mansion ruler; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? nakshatraLord,

    /// Lunar-mansion quarter, normally 1–4.
    int? pada,
  }) = _VedicPartnerChartAscendantResponse;

  factory VedicPartnerChartAscendantResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$VedicPartnerChartAscendantResponseFromJson(json);
}

/// Western ascendant transport object.
@freezed
abstract class WesternPartnerChartAscendantResponse
    with _$WesternPartnerChartAscendantResponse {
  const factory WesternPartnerChartAscendantResponse({
    /// Ascendant degree in provider format.
    String? degree,

    /// Ascendant zodiac sign; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,

    /// Ascendant lunar mansion.
    String? lunarMansion,

    /// Lunar-mansion ruler; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? mansionLord,

    /// Lunar-mansion quarter, normally 1–4.
    int? mansionQuarter,
  }) = _WesternPartnerChartAscendantResponse;

  factory WesternPartnerChartAscendantResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$WesternPartnerChartAscendantResponseFromJson(json);
}

/// Vedic house transport object.
@freezed
abstract class VedicPartnerChartHouseResponse
    with _$VedicPartnerChartHouseResponse {
  const factory VedicPartnerChartHouseResponse({
    /// House number, normally 1–12.
    int? house,

    /// Sanskrit house name.
    String? sanskrit,

    /// Provider-authored house meaning.
    String? meaning,

    /// Zodiac sign on the house; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,

    /// House lord; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? houseLord,

    /// Planets placed in this house.
    List<VedicPartnerChartPlanetResponse>? planets,

    /// Aspects affecting this house.
    List<PartnerChartAspectResponse>? aspectedBy,

    /// Provider's optional house-level ascendant label.
    String? ascendant,

    /// Optional house-level ascendant sign.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? ascendantSign,

    /// Optional house-level ascendant lunar mansion.
    String? ascendantNakshatra,

    /// Optional house-level mansion ruler; unknown values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? ascendantNakshatraLord,

    /// Optional house-level lunar-mansion quarter.
    int? ascendantPada,
  }) = _VedicPartnerChartHouseResponse;

  factory VedicPartnerChartHouseResponse.fromJson(Map<String, dynamic> json) =>
      _$VedicPartnerChartHouseResponseFromJson(json);
}

/// Western house transport object.
@freezed
abstract class WesternPartnerChartHouseResponse
    with _$WesternPartnerChartHouseResponse {
  const factory WesternPartnerChartHouseResponse({
    /// House number, normally 1–12.
    int? house,

    /// Provider-authored house meaning.
    String? meaning,

    /// Zodiac sign on the house; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,

    /// House lord; unknown additive values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? houseLord,

    /// Planets placed in this house.
    List<WesternPartnerChartPlanetResponse>? planets,

    /// Aspects affecting this house.
    List<PartnerChartAspectResponse>? aspectedBy,

    /// Provider's optional house-level ascendant label.
    String? ascendant,

    /// Optional house-level ascendant sign.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? ascendantSign,

    /// Optional house-level ascendant lunar mansion.
    String? ascendantMansion,

    /// Optional house-level mansion ruler; unknown values map to `unknown`.
    @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)
    AstrologyPlanet? ascendantMansionLord,

    /// Optional house-level lunar-mansion quarter.
    int? ascendantQuarter,
  }) = _WesternPartnerChartHouseResponse;

  factory WesternPartnerChartHouseResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$WesternPartnerChartHouseResponseFromJson(json);
}

/// A Vedic divisional-chart position.
@freezed
abstract class PartnerChartVargaPositionResponse
    with _$PartnerChartVargaPositionResponse {
  const factory PartnerChartVargaPositionResponse({
    /// Zodiac sign in the divisional chart; unknown values map to `unknown`.
    @JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,

    /// Zero-based or provider-defined sign index.
    int? signIndex,

    /// Optional house offset from the ascendant.
    int? houseFromLagna,
  }) = _PartnerChartVargaPositionResponse;

  factory PartnerChartVargaPositionResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$PartnerChartVargaPositionResponseFromJson(json);
}

/// Vedic dasha transport object.
@freezed
abstract class PartnerChartDashaResponse with _$PartnerChartDashaResponse {
  const factory PartnerChartDashaResponse({
    /// Vimshottari dasha data.
    PartnerChartVimshottariDashaResponse? vimshottariDasha,
  }) = _PartnerChartDashaResponse;

  factory PartnerChartDashaResponse.fromJson(Map<String, dynamic> json) =>
      _$PartnerChartDashaResponseFromJson(json);
}

/// Provider-defined Vimshottari dasha records.
@freezed
abstract class PartnerChartVimshottariDashaResponse
    with _$PartnerChartVimshottariDashaResponse {
  const factory PartnerChartVimshottariDashaResponse({
    /// Current dasha record, or null when the engine has no current value.
    Map<String, dynamic>? currentDasha,

    /// Ordered major-dasha records.
    List<Map<String, dynamic>>? mahadashas,
  }) = _PartnerChartVimshottariDashaResponse;

  factory PartnerChartVimshottariDashaResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$PartnerChartVimshottariDashaResponseFromJson(json);
}

/// Western planetary-period transport object.
@freezed
abstract class PartnerChartPeriodResponse with _$PartnerChartPeriodResponse {
  const factory PartnerChartPeriodResponse({
    /// Planetary period data.
    PartnerChartPlanetaryPeriodsResponse? planetaryPeriods,
  }) = _PartnerChartPeriodResponse;

  factory PartnerChartPeriodResponse.fromJson(Map<String, dynamic> json) =>
      _$PartnerChartPeriodResponseFromJson(json);
}

/// Provider-defined Western planetary-period records.
@freezed
abstract class PartnerChartPlanetaryPeriodsResponse
    with _$PartnerChartPlanetaryPeriodsResponse {
  const factory PartnerChartPlanetaryPeriodsResponse({
    /// Current planetary period, or null when unavailable.
    Map<String, dynamic>? currentPeriod,

    /// Ordered major-period records.
    List<Map<String, dynamic>>? majorPeriods,
  }) = _PartnerChartPlanetaryPeriodsResponse;

  factory PartnerChartPlanetaryPeriodsResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$PartnerChartPlanetaryPeriodsResponseFromJson(json);
}

extension PartnerChartResultResponseMapping on PartnerChartResultResponse {
  /// Maps this transport variant to the domain chart result.
  PartnerChartResult toEntity() => switch (this) {
    final VedicPartnerChartResultResponse value => VedicPartnerChartResult(
      isEnrichment: value.isEnrichment,
      birthInfo: value.birthInfo?.toEntity(),
      moonLongitude: value.moonLongitude,
      lifePeriods: vedicLifePeriodsFromJson(
        value.dasha?.vimshottariDasha?.mahadashas,
      ),
      ascendant: value.ascendant?.toEntity(),
      houses: value.houses
          ?.map((house) => house.toEntity())
          .toList(growable: false),
      dasha: value.dasha?.toEntity(),
      varga: _mapVarga(value.varga),
    ),
    final WesternPartnerChartResultResponse value => WesternPartnerChartResult(
      isEnrichment: value.isEnrichment,
      birthInfo: value.birthInfo?.toEntity(),
      moonLongitude: value.moonLongitude,
      lifePeriods: westernLifePeriodsFromJson({
        'majorPeriods': value.period?.planetaryPeriods?.majorPeriods,
      }),
      ascendant: value.ascendant?.toEntity(),
      houses: value.houses
          ?.map((house) => house.toEntity())
          .toList(growable: false),
      period: value.period?.toEntity(),
      harmonicCharts: _mapHarmonicCharts(value.harmonicCharts),
    ),
  };
}

extension PartnerChartBirthInfoResponseMapping
    on PartnerChartBirthInfoResponse {
  PartnerChartBirthInfo toEntity() => PartnerChartBirthInfo(
    date: date,
    time: time,
    place: place,
    latitude: latitude,
    longitude: longitude,
    timezone: timezone,
    gender: gender,
  );
}

extension PartnerChartAspectResponseMapping on PartnerChartAspectResponse {
  PartnerChartAspect toEntity() => PartnerChartAspect(
    planet: planet,
    houseCount: houseCount,
    strength: strength,
  );
}

extension VedicPartnerChartPlanetResponseMapping
    on VedicPartnerChartPlanetResponse {
  VedicPartnerChartPlanet toEntity() => VedicPartnerChartPlanet(
    planet: planet,
    sign: sign,
    degree: degree,
    motion: motion,
    speed: speed,
    status: status,
    statusCategory: statusCategory,
    isCombust: isCombust,
    combustType: combustType,
    sunDistance: sunDistance,
    sanskrit: sanskrit,
    nakshatra: nakshatra,
    nakshatraLord: nakshatraLord,
    pada: pada,
    avastha: avastha,
    isVargottama: isVargottama,
  );
}

extension WesternPartnerChartPlanetResponseMapping
    on WesternPartnerChartPlanetResponse {
  WesternPartnerChartPlanet toEntity() => WesternPartnerChartPlanet(
    planet: planet,
    sign: sign,
    degree: degree,
    motion: motion,
    speed: speed,
    status: status,
    statusCategory: statusCategory,
    isCombust: isCombust,
    combustType: combustType,
    sunDistance: sunDistance,
    lunarMansion: lunarMansion,
    mansionLord: mansionLord,
    mansionQuarter: mansionQuarter,
    maturityStage: maturityStage,
    isChartConsistent: isChartConsistent,
  );
}

extension VedicPartnerChartAscendantResponseMapping
    on VedicPartnerChartAscendantResponse {
  VedicPartnerChartAscendant toEntity() => VedicPartnerChartAscendant(
    degree: degree,
    sign: sign,
    nakshatra: nakshatra,
    nakshatraLord: nakshatraLord,
    pada: pada,
  );
}

extension WesternPartnerChartAscendantResponseMapping
    on WesternPartnerChartAscendantResponse {
  WesternPartnerChartAscendant toEntity() => WesternPartnerChartAscendant(
    degree: degree,
    sign: sign,
    lunarMansion: lunarMansion,
    mansionLord: mansionLord,
    mansionQuarter: mansionQuarter,
  );
}

extension VedicPartnerChartHouseResponseMapping
    on VedicPartnerChartHouseResponse {
  VedicPartnerChartHouse toEntity() => VedicPartnerChartHouse(
    house: house,
    sanskrit: sanskrit,
    meaning: meaning,
    sign: sign,
    houseLord: houseLord,
    planets: planets
        ?.map((planet) => planet.toEntity())
        .toList(growable: false),
    aspectedBy: aspectedBy
        ?.map((aspect) => aspect.toEntity())
        .toList(growable: false),
    ascendant: ascendant,
    ascendantSign: ascendantSign,
    ascendantNakshatra: ascendantNakshatra,
    ascendantNakshatraLord: ascendantNakshatraLord,
    ascendantPada: ascendantPada,
  );
}

extension WesternPartnerChartHouseResponseMapping
    on WesternPartnerChartHouseResponse {
  WesternPartnerChartHouse toEntity() => WesternPartnerChartHouse(
    house: house,
    meaning: meaning,
    sign: sign,
    houseLord: houseLord,
    planets: planets
        ?.map((planet) => planet.toEntity())
        .toList(growable: false),
    aspectedBy: aspectedBy
        ?.map((aspect) => aspect.toEntity())
        .toList(growable: false),
    ascendant: ascendant,
    ascendantSign: ascendantSign,
    ascendantMansion: ascendantMansion,
    ascendantMansionLord: ascendantMansionLord,
    ascendantQuarter: ascendantQuarter,
  );
}

extension PartnerChartVargaPositionResponseMapping
    on PartnerChartVargaPositionResponse {
  PartnerChartVargaPosition toEntity() => PartnerChartVargaPosition(
    sign: sign,
    signIndex: signIndex,
    houseFromLagna: houseFromLagna,
  );
}

extension PartnerChartDashaResponseMapping on PartnerChartDashaResponse {
  PartnerChartDasha toEntity() =>
      PartnerChartDasha(vimshottariDasha: vimshottariDasha?.toEntity());
}

extension PartnerChartVimshottariDashaResponseMapping
    on PartnerChartVimshottariDashaResponse {
  PartnerChartVimshottariDasha toEntity() => PartnerChartVimshottariDasha(
    currentDasha: _copyObjectMap(currentDasha),
    mahadashas: mahadashas?.map(_copyRequiredObjectMap).toList(growable: false),
  );
}

extension PartnerChartPeriodResponseMapping on PartnerChartPeriodResponse {
  PartnerChartPeriod toEntity() =>
      PartnerChartPeriod(planetaryPeriods: planetaryPeriods?.toEntity());
}

extension PartnerChartPlanetaryPeriodsResponseMapping
    on PartnerChartPlanetaryPeriodsResponse {
  PartnerChartPlanetaryPeriods toEntity() => PartnerChartPlanetaryPeriods(
    currentPeriod: _copyObjectMap(currentPeriod),
    majorPeriods: majorPeriods
        ?.map(_copyRequiredObjectMap)
        .toList(growable: false),
  );
}

Map<String, Map<String, PartnerChartVargaPosition>>? _mapVarga(
  Map<String, Map<String, PartnerChartVargaPositionResponse>>? value,
) => value?.map(
  (chartName, positions) => MapEntry(
    chartName,
    positions.map(
      (positionName, position) => MapEntry(positionName, position.toEntity()),
    ),
  ),
);

Map<String, Map<String, Map<String, Object?>>>? _mapHarmonicCharts(
  Map<String, Map<String, Map<String, dynamic>>>? value,
) => value?.map(
  (chartName, planets) => MapEntry(
    chartName,
    planets.map(
      (planetName, payload) =>
          MapEntry(planetName, _copyRequiredObjectMap(payload)),
    ),
  ),
);

Object? _canonicalWesternNode(Object? value) => switch (value) {
  'North Node' => 'Rahu',
  'South Node' => 'Ketu',
  _ => value,
};

Map<String, Object?>? _copyObjectMap(Map<String, dynamic>? value) =>
    value == null ? null : Map<String, Object?>.from(value);

Map<String, Object?> _copyRequiredObjectMap(Map<String, dynamic> value) =>
    Map<String, Object?>.from(value);
