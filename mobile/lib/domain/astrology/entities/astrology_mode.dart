import 'package:json_annotation/json_annotation.dart';

/// Astrology calculation system shared by readings, transits and Synastry.
///
/// The mode is business data; individual screens can still choose the same
/// visual layout for both systems.
enum AstrologyMode {
  @JsonValue('western')
  western,

  @JsonValue('vedic')
  vedic,
}
