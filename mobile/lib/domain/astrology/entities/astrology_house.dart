import 'package:json_annotation/json_annotation.dart';

/// One of the twelve houses of a chart, identified by its 1-based number.
@JsonEnum(valueField: 'number')
enum AstrologyHouse {
  @JsonValue(1)
  first(1),

  @JsonValue(2)
  second(2),

  @JsonValue(3)
  third(3),

  @JsonValue(4)
  fourth(4),

  @JsonValue(5)
  fifth(5),

  @JsonValue(6)
  sixth(6),

  @JsonValue(7)
  seventh(7),

  @JsonValue(8)
  eighth(8),

  @JsonValue(9)
  ninth(9),

  @JsonValue(10)
  tenth(10),

  @JsonValue(11)
  eleventh(11),

  @JsonValue(12)
  twelfth(12),

  /// A house number this build does not know; it has no number.
  unknown(null);

  const AstrologyHouse(this.number);

  /// 1-based house number, or null for [unknown].
  final int? number;

  /// Maps a house number to its house, or [unknown] when out of range or null.
  static AstrologyHouse fromNumber(int? number) {
    for (final house in values) {
      if (house.number != null && house.number == number) return house;
    }
    return unknown;
  }
}
