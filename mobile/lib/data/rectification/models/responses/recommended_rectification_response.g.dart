// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recommended_rectification_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecommendedRectificationResponse _$RecommendedRectificationResponseFromJson(
  Map<String, dynamic> json,
) => _RecommendedRectificationResponse(
  tier: $enumDecode(
    _$PaymentPlanEnumMap,
    json['tier'],
    unknownValue: PaymentPlan.free,
  ),
  quotaRemaining: (json['quotaRemaining'] as num).toInt(),
  quotaLimit: (json['quotaLimit'] as num).toInt(),
  hasAnySession: json['hasAnySession'] as bool,
  isWithinFreeSwapWindow: json['isWithinFreeSwapWindow'] as bool,
  proResetIn: json['proResetIn'] as String?,
  appliedSessionId: json['appliedSessionId'] as String?,
  freeSwapUntil: json['freeSwapUntil'] as String?,
  birthDate: json['birthDate'] as String?,
  proposedTimes:
      (json['proposedTimes'] as List<dynamic>?)
          ?.map((e) => ProposedTimeResponse.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProposedTimeResponse>[],
);

Map<String, dynamic> _$RecommendedRectificationResponseToJson(
  _RecommendedRectificationResponse instance,
) => <String, dynamic>{
  'tier': _$PaymentPlanEnumMap[instance.tier]!,
  'quotaRemaining': instance.quotaRemaining,
  'quotaLimit': instance.quotaLimit,
  'hasAnySession': instance.hasAnySession,
  'isWithinFreeSwapWindow': instance.isWithinFreeSwapWindow,
  'proResetIn': instance.proResetIn,
  'appliedSessionId': instance.appliedSessionId,
  'freeSwapUntil': instance.freeSwapUntil,
  'birthDate': instance.birthDate,
  'proposedTimes': instance.proposedTimes,
};

const _$PaymentPlanEnumMap = {PaymentPlan.free: 'free', PaymentPlan.pro: 'pro'};
