import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

part 'life_map_basic_info_response.freezed.dart';
part 'life_map_basic_info_response.g.dart';

/// The sign catalog uses numeric IDs instead of chart-name wire values.
class BasicInfoSignIdConverter implements JsonConverter<ZodiacSign, Object?> {
  const BasicInfoSignIdConverter();

  static const _signs = <int, ZodiacSign>{
    1: ZodiacSign.aries,
    2: ZodiacSign.taurus,
    3: ZodiacSign.gemini,
    4: ZodiacSign.cancer,
    5: ZodiacSign.leo,
    6: ZodiacSign.virgo,
    7: ZodiacSign.libra,
    8: ZodiacSign.scorpio,
    9: ZodiacSign.sagittarius,
    10: ZodiacSign.capricorn,
    11: ZodiacSign.aquarius,
    12: ZodiacSign.pisces,
  };

  @override
  ZodiacSign fromJson(Object? json) => _signs[json] ?? ZodiacSign.unknown;

  @override
  Object? toJson(ZodiacSign object) {
    for (final entry in _signs.entries) {
      if (entry.value == object) return entry.key;
    }
    return null;
  }
}

/// `data` of GET /vedic/basic-info/signs.
@freezed
abstract class LifeMapSignInfoResponse with _$LifeMapSignInfoResponse {
  const factory LifeMapSignInfoResponse({
    /// Calculation system of the returned explanation.
    required AstrologyMode mode,

    /// Actual server-selected language, normally `vi` or `en`.
    required String language,

    /// Sign descriptions addressed by stable numeric IDs 1–12.
    required List<LifeMapSignInfoItem> items,
  }) = _LifeMapSignInfoResponse;

  factory LifeMapSignInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$LifeMapSignInfoResponseFromJson(json);
}

@freezed
abstract class LifeMapSignInfoItem with _$LifeMapSignInfoItem {
  const factory LifeMapSignInfoItem({
    /// Numeric Aries=1 through Pisces=12; unknown values map to `unknown`.
    @BasicInfoSignIdConverter() required ZodiacSign id,

    /// Localized catalog name, not a chart placement.
    required String name,

    /// Complete server-authored sign overview prose.
    required String meaning,
  }) = _LifeMapSignInfoItem;

  factory LifeMapSignInfoItem.fromJson(Map<String, dynamic> json) =>
      _$LifeMapSignInfoItemFromJson(json);
}

extension LifeMapSignInfoResponseMapping on LifeMapSignInfoResponse {
  LifeMapBasicInfoCatalog<ZodiacSign> toEntity() => LifeMapBasicInfoCatalog(
    mode: mode,
    language: language,
    items: [
      for (final item in items)
        if (item.id != ZodiacSign.unknown)
          LifeMapBasicInfo(id: item.id, name: item.name, meaning: item.meaning),
    ],
  );
}

/// Decodes the catalog's lower-case planet id (`sun`..`ketu`).
///
/// Unrecognised ids become [AstrologyPlanet.unknown] and are dropped by
/// mapping.
class BasicInfoPlanetIdConverter
    implements JsonConverter<AstrologyPlanet, Object?> {
  const BasicInfoPlanetIdConverter();

  static const _planets = [
    AstrologyPlanet.sun,
    AstrologyPlanet.moon,
    AstrologyPlanet.mars,
    AstrologyPlanet.mercury,
    AstrologyPlanet.jupiter,
    AstrologyPlanet.venus,
    AstrologyPlanet.saturn,
    AstrologyPlanet.rahu,
    AstrologyPlanet.ketu,
  ];

  @override
  AstrologyPlanet fromJson(Object? json) {
    for (final planet in _planets) {
      if (planet.wireValue.toLowerCase() == json) return planet;
    }
    return AstrologyPlanet.unknown;
  }

  @override
  Object? toJson(AstrologyPlanet object) => object.wireValue.toLowerCase();
}

/// `data` of GET /vedic/basic-info/houses.
@freezed
abstract class LifeMapHouseInfoResponse with _$LifeMapHouseInfoResponse {
  const factory LifeMapHouseInfoResponse({
    /// Astrology system the texts describe.
    required AstrologyMode mode,

    /// Language code the backend served (`en` or `vi`).
    required String language,

    /// One entry per house.
    required List<LifeMapHouseInfoItem> items,
  }) = _LifeMapHouseInfoResponse;

  factory LifeMapHouseInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$LifeMapHouseInfoResponseFromJson(json);
}

/// One house entry.
@freezed
abstract class LifeMapHouseInfoItem with _$LifeMapHouseInfoItem {
  const factory LifeMapHouseInfoItem({
    /// House number 1..12; other values decode to [AstrologyHouse.unknown].
    @JsonKey(unknownEnumValue: AstrologyHouse.unknown)
    required AstrologyHouse id,

    /// Localized display name.
    required String name,

    /// Localized explanatory prose.
    required String meaning,
  }) = _LifeMapHouseInfoItem;

  factory LifeMapHouseInfoItem.fromJson(Map<String, dynamic> json) =>
      _$LifeMapHouseInfoItemFromJson(json);
}

/// `data` of GET /vedic/basic-info/planets.
@freezed
abstract class LifeMapPlanetInfoResponse with _$LifeMapPlanetInfoResponse {
  const factory LifeMapPlanetInfoResponse({
    /// Astrology system the texts describe.
    required AstrologyMode mode,

    /// Language code the backend served (`en` or `vi`).
    required String language,

    /// One entry per planet.
    required List<LifeMapPlanetInfoItem> items,
  }) = _LifeMapPlanetInfoResponse;

  factory LifeMapPlanetInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$LifeMapPlanetInfoResponseFromJson(json);
}

/// One planet entry.
@freezed
abstract class LifeMapPlanetInfoItem with _$LifeMapPlanetInfoItem {
  const factory LifeMapPlanetInfoItem({
    /// Lower-case planet id such as `sun` or `rahu`.
    @BasicInfoPlanetIdConverter() required AstrologyPlanet id,

    /// Localized display name.
    required String name,

    /// Localized explanatory prose.
    required String meaning,
  }) = _LifeMapPlanetInfoItem;

  factory LifeMapPlanetInfoItem.fromJson(Map<String, dynamic> json) =>
      _$LifeMapPlanetInfoItemFromJson(json);
}

extension LifeMapHouseInfoResponseMapping on LifeMapHouseInfoResponse {
  LifeMapBasicInfoCatalog<AstrologyHouse> toEntity() => LifeMapBasicInfoCatalog(
    mode: mode,
    language: language,
    items: [
      for (final item in items)
        if (item.id != AstrologyHouse.unknown)
          LifeMapBasicInfo(id: item.id, name: item.name, meaning: item.meaning),
    ],
  );
}

extension LifeMapPlanetInfoResponseMapping on LifeMapPlanetInfoResponse {
  LifeMapBasicInfoCatalog<AstrologyPlanet> toEntity() =>
      LifeMapBasicInfoCatalog(
        mode: mode,
        language: language,
        items: [
          for (final item in items)
            if (item.id != AstrologyPlanet.unknown)
              LifeMapBasicInfo(
                id: item.id,
                name: item.name,
                meaning: item.meaning,
              ),
        ],
      );
}
