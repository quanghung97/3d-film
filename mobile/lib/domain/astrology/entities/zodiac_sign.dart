import 'package:freezed_annotation/freezed_annotation.dart';

/// One of the twelve zodiac signs.
///
/// Wire values are the partner engine's English sign names, as they reach the
/// app through the backend's transit-news surface. Both astrology modes use
/// the same twelve signs, so this enum is mode-independent; only the displayed
/// name is localized.
///
/// [unknown] is a client-side fallback only — it has no wire value. DTO fields
/// pair it with `@JsonKey(unknownEnumValue: ZodiacSign.unknown)`.
enum ZodiacSign {
  @JsonValue('Aries')
  aries,

  @JsonValue('Taurus')
  taurus,

  @JsonValue('Gemini')
  gemini,

  @JsonValue('Cancer')
  cancer,

  @JsonValue('Leo')
  leo,

  @JsonValue('Virgo')
  virgo,

  @JsonValue('Libra')
  libra,

  @JsonValue('Scorpio')
  scorpio,

  @JsonValue('Sagittarius')
  sagittarius,

  @JsonValue('Capricorn')
  capricorn,

  @JsonValue('Aquarius')
  aquarius,

  @JsonValue('Pisces')
  pisces,

  @JsonValue('Purva Bhadrapada Nakshatra')
  purvaBhadrapadaNakshatra,

  /// A sign name this build does not recognise.
  unknown,
}
