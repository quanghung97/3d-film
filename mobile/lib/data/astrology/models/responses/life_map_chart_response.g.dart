// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'life_map_chart_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LifeMapChartResponse _$LifeMapChartResponseFromJson(
  Map<String, dynamic> json,
) => _LifeMapChartResponse(
  chartResult: json['chartResult'] == null
      ? null
      : PartnerChartResultResponse.fromJson(
          json['chartResult'] as Map<String, dynamic>,
        ),
);
