import 'package:freezed_annotation/freezed_annotation.dart';

/// Display-level Western equivalent of a Parashara Drishti aspect.
///
/// **Not a longitude-based Western aspect.** The backend derives this from the
/// partner's whole-sign `aspectHouse`
/// (`backend/src/modules/home/enums/western-equivalent-aspect-type.enum.ts`);
/// every timing on the same row stays Drishti-derived. It exists so Western
/// mode has familiar wording for the same astronomical fact — which is also why
/// the Western card says "Peak at" rather than "Exact at".
///
/// Unlike [AstrologyPlanet] and [ZodiacSign], `UNKNOWN` here **is** an official
/// backend wire value, so it carries a [JsonValue] rather than relying on an
/// `unknownEnumValue` fallback.
enum WesternEquivalentAspectType {
  @JsonValue('CONJUNCTION')
  conjunction,

  @JsonValue('SEXTILE')
  sextile,

  @JsonValue('SQUARE')
  square,

  @JsonValue('TRINE')
  trine,

  @JsonValue('OPPOSITION')
  opposition,

  /// 8th-house Drishti (210°), labelled from the 150° quincunx family — the
  /// nearest real Western aspect. Mars casts this routinely.
  @JsonValue('QUINCUNX')
  quincunx,

  /// The backend could not map the Drishti house to a Western equivalent.
  @JsonValue('UNKNOWN')
  unknown,
}
