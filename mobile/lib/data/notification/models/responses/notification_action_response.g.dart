// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_action_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationActionResponse _$NotificationActionResponseFromJson(
  Map<String, dynamic> json,
) => _NotificationActionResponse(
  version: (json['version'] as num).toInt(),
  type: $enumDecode(
    _$NotificationActionTypeEnumMap,
    json['type'],
    unknownValue: NotificationActionType.unknown,
  ),
  conversationId: json['conversationId'] as String?,
  turnId: json['turnId'] as String?,
  question: json['question'] as String?,
  transitSnapshot: json['transitSnapshot'] == null
      ? null
      : UpcomingTransitCardResponse.fromJson(
          json['transitSnapshot'] as Map<String, dynamic>,
        ),
  mode: $enumDecodeNullable(
    _$AstrologyModeEnumMap,
    json['mode'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
);

Map<String, dynamic> _$NotificationActionResponseToJson(
  _NotificationActionResponse instance,
) => <String, dynamic>{
  'version': instance.version,
  'type': _$NotificationActionTypeEnumMap[instance.type]!,
  'conversationId': instance.conversationId,
  'turnId': instance.turnId,
  'question': instance.question,
  'transitSnapshot': instance.transitSnapshot,
  'mode': _$AstrologyModeEnumMap[instance.mode],
};

const _$NotificationActionTypeEnumMap = {
  NotificationActionType.letters: 'letters',
  NotificationActionType.synastryLetters: 'synastry_letters',
  NotificationActionType.paywall: 'paywall',
  NotificationActionType.home: 'home',
  NotificationActionType.askPrefill: 'ask_prefill',
  NotificationActionType.transitDetail: 'transit_detail',
  NotificationActionType.calendar: 'calendar',
  NotificationActionType.unknown: 'unknown',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
