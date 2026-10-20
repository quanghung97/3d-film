import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';

part 'life_map_chart_request.freezed.dart';
part 'life_map_chart_request.g.dart';

@freezed
abstract class LifeMapChartRequest with _$LifeMapChartRequest {
  const factory LifeMapChartRequest({
    /// Active app content language (`en` or `vi`), overriding the saved account language.
    required String language,

    /// Saved chart vocabulary (`vedic` or `western`); must match the persisted chart.
    required AstrologyMode mode,
  }) = _LifeMapChartRequest;

  factory LifeMapChartRequest.fromJson(Map<String, dynamic> json) =>
      _$LifeMapChartRequestFromJson(json);
}
