// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rectification_mutation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RectificationMutationResponse _$RectificationMutationResponseFromJson(
  Map<String, dynamic> json,
) => _RectificationMutationResponse(
  sessionId: json['sessionId'] as String,
  status: $enumDecode(_$RectificationStatusEnumMap, json['status']),
);

Map<String, dynamic> _$RectificationMutationResponseToJson(
  _RectificationMutationResponse instance,
) => <String, dynamic>{
  'sessionId': instance.sessionId,
  'status': _$RectificationStatusEnumMap[instance.status]!,
};

const _$RectificationStatusEnumMap = {
  RectificationStatus.collecting: 'collecting',
  RectificationStatus.processing: 'processing',
  RectificationStatus.proposed: 'proposed',
  RectificationStatus.applied: 'applied',
  RectificationStatus.abandoned: 'abandoned',
};
