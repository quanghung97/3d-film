import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/astrology/models/responses/partner_chart_result_response.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';

part 'life_map_chart_response.freezed.dart';
part 'life_map_chart_response.g.dart';

/// Response wrapper for the chart detail requested by the Life Map sheet.
@Freezed(fromJson: true, toJson: false)
abstract class LifeMapChartResponse with _$LifeMapChartResponse {
  const factory LifeMapChartResponse({
    /// Null when the account has no persisted chart result yet.
    PartnerChartResultResponse? chartResult,
  }) = _LifeMapChartResponse;

  factory LifeMapChartResponse.fromJson(Map<String, dynamic> json) =>
      _$LifeMapChartResponseFromJson(json);
}

extension LifeMapChartResponseMapping on LifeMapChartResponse {
  PartnerChartResult? toEntity() => chartResult?.toEntity();
}
