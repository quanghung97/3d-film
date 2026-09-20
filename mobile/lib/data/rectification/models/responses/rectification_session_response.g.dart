// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rectification_session_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RectificationSessionResponse _$RectificationSessionResponseFromJson(
  Map<String, dynamic> json,
) => _RectificationSessionResponse(
  id: json['id'] as String,
  status: $enumDecode(_$RectificationStatusEnumMap, json['status']),
  isFirst: json['isFirst'] as bool,
  timeRangeLimit: TimeWindowResponse.fromJson(
    json['timeRangeLimit'] as Map<String, dynamic>,
  ),
  questionCount: (json['questionCount'] as num).toInt(),
  proposedTimes:
      (json['proposedTimes'] as List<dynamic>?)
          ?.map((e) => ProposedTimeResponse.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProposedTimeResponse>[],
  events:
      (json['events'] as List<dynamic>?)
          ?.map(
            (e) =>
                RectificationEventResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <RectificationEventResponse>[],
  searchWindow: json['searchWindow'] == null
      ? null
      : TimeWindowResponse.fromJson(
          json['searchWindow'] as Map<String, dynamic>,
        ),
  selectedTimeId: json['selectedTimeId'] as String?,
  firstAppliedAt: json['firstAppliedAt'] == null
      ? null
      : DateTime.parse(json['firstAppliedAt'] as String),
  freeSwapUntil: json['freeSwapUntil'] as String?,
);

Map<String, dynamic> _$RectificationSessionResponseToJson(
  _RectificationSessionResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': _$RectificationStatusEnumMap[instance.status]!,
  'isFirst': instance.isFirst,
  'timeRangeLimit': instance.timeRangeLimit,
  'questionCount': instance.questionCount,
  'proposedTimes': instance.proposedTimes,
  'events': instance.events,
  'searchWindow': instance.searchWindow,
  'selectedTimeId': instance.selectedTimeId,
  'firstAppliedAt': instance.firstAppliedAt?.toIso8601String(),
  'freeSwapUntil': instance.freeSwapUntil,
};

const _$RectificationStatusEnumMap = {
  RectificationStatus.collecting: 'collecting',
  RectificationStatus.processing: 'processing',
  RectificationStatus.proposed: 'proposed',
  RectificationStatus.applied: 'applied',
  RectificationStatus.abandoned: 'abandoned',
};
