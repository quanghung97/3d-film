import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';

part 'pratyantardasha_request.freezed.dart';
part 'pratyantardasha_request.g.dart';

@freezed
abstract class PratyantardashaRequest with _$PratyantardashaRequest {
  const factory PratyantardashaRequest({
    /// Ruler of the containing Antardasha; canonical Rahu/Ketu are accepted in either mode.
    required AstrologyPlanet antarPlanet,

    /// Inclusive parent start, copied from the chart as YYYY-MM-DD.
    required String antarStartDate,

    /// Exclusive parent end, copied from the chart as YYYY-MM-DD.
    required String antarEndDate,

    /// Explicit output vocabulary; never rely on the endpoint's Vedic default.
    required AstrologyMode mode,

    /// Active app content language (`en` or `vi`), overriding the saved account language.
    required String language,
  }) = _PratyantardashaRequest;

  factory PratyantardashaRequest.fromJson(Map<String, dynamic> json) =>
      _$PratyantardashaRequestFromJson(json);
}
