import 'package:freezed_annotation/freezed_annotation.dart';

part 'personalized_calendar_transit_response.freezed.dart';
part 'personalized_calendar_transit_response.g.dart';

/// One Core Vedic planet fact in a Personalized Calendar day's `transits` list.
@freezed
abstract class PersonalizedCalendarTransitResponse
    with _$PersonalizedCalendarTransitResponse {
  const factory PersonalizedCalendarTransitResponse({
    /// Planet name under `planet`, including Western node aliases when used.
    String? planet,

    /// English zodiac sign under `sign`; null when the source omits it.
    String? sign,

    /// Formatted degrees within `sign` under `degree`, not absolute longitude.
    String? degree,

    /// Vedic mansion under `nakshatra`; empty in Western mode.
    String? nakshatra,

    /// Vedic mansion lord under `nakshatraLord`; empty in Western mode.
    String? nakshatraLord,

    /// Western mansion under `lunarMansion`; empty in Vedic mode.
    String? lunarMansion,

    /// Western mansion lord under `mansionLord`; empty in Vedic mode.
    String? mansionLord,

    /// Whole-sign house from natal Lagna under `houseFromLagna`.
    int? houseFromLagna,

    /// Source terminology for the house under `houseType`.
    String? houseType,

    /// Whether the planet is retrograde at the daily snapshot under `retrograde`.
    bool? retrograde,
  }) = _PersonalizedCalendarTransitResponse;

  factory PersonalizedCalendarTransitResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$PersonalizedCalendarTransitResponseFromJson(json);
}
