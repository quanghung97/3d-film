import 'package:freezed_annotation/freezed_annotation.dart';

/// A celestial body the astrology feeds can report on.
///
/// Wire values are the partner engine's Title_Case spellings, as they reach
/// the app through the backend's transit-news surface
/// (`backend/src/modules/home/dto/transit-aspect.dto.ts`).
///
/// Covers both the seven classical grahas and the two lunar nodes ([rahu],
/// [ketu]) a Vedic engine emits routinely, plus the three modern planets a
/// Western reading expects.
///
/// [unknown] is a client-side fallback only — it has no wire value. DTO fields
/// pair it with `@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)` so a body
/// added upstream costs one undescribed row rather than failing the whole feed.
enum AstrologyPlanet {
  @JsonValue('Sun')
  sun,

  @JsonValue('Moon')
  moon,

  @JsonValue('Mercury')
  mercury,

  @JsonValue('Venus')
  venus,

  @JsonValue('Mars')
  mars,

  @JsonValue('Jupiter')
  jupiter,

  @JsonValue('Saturn')
  saturn,

  @JsonValue('Rahu')
  rahu,

  @JsonValue('Ketu')
  ketu,

  @JsonValue('Uranus')
  uranus,

  @JsonValue('Neptune')
  neptune,

  @JsonValue('Pluto')
  pluto,

  /// A body this build has no name for.
  unknown,
}

extension AstrologyPlanetWireX on AstrologyPlanet {
  /// Canonical partner-engine spelling for stable UI keys and logs.
  String get wireValue => switch (this) {
    AstrologyPlanet.sun => 'Sun',
    AstrologyPlanet.moon => 'Moon',
    AstrologyPlanet.mercury => 'Mercury',
    AstrologyPlanet.venus => 'Venus',
    AstrologyPlanet.mars => 'Mars',
    AstrologyPlanet.jupiter => 'Jupiter',
    AstrologyPlanet.saturn => 'Saturn',
    AstrologyPlanet.rahu => 'Rahu',
    AstrologyPlanet.ketu => 'Ketu',
    AstrologyPlanet.uranus => 'Uranus',
    AstrologyPlanet.neptune => 'Neptune',
    AstrologyPlanet.pluto => 'Pluto',
    AstrologyPlanet.unknown => 'unknown',
  };
}
