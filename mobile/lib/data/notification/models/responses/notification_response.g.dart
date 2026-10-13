// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationResponse _$NotificationResponseFromJson(
  Map<String, dynamic> json,
) => _NotificationResponse(
  id: json['id'] as String,
  type: $enumDecode(
    _$NotificationTypeEnumMap,
    json['type'],
    unknownValue: NotificationType.unknown,
  ),
  title: json['title'] as String,
  body: json['body'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  data: json['data'] as Map<String, dynamic>?,
  readAt: json['read_at'] == null
      ? null
      : DateTime.parse(json['read_at'] as String),
  sentAt: json['sent_at'] == null
      ? null
      : DateTime.parse(json['sent_at'] as String),
);

Map<String, dynamic> _$NotificationResponseToJson(
  _NotificationResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': _$NotificationTypeEnumMap[instance.type]!,
  'title': instance.title,
  'body': instance.body,
  'created_at': instance.createdAt.toIso8601String(),
  'data': instance.data,
  'read_at': instance.readAt?.toIso8601String(),
  'sent_at': instance.sentAt?.toIso8601String(),
};

const _$NotificationTypeEnumMap = {
  NotificationType.inspirational: 'inspirational',
  NotificationType.practiceReminder: 'practice_reminder',
  NotificationType.askAnswered: 'ask-answered',
  NotificationType.askFailed: 'ask-failed',
  NotificationType.ahaMomentReady: 'aha-moment-ready',
  NotificationType.synastryAnswered: 'synastry-answered',
  NotificationType.synastryFailed: 'synastry-failed',
  NotificationType.proUpsell: 'pro-upsell',
  NotificationType.vedicTip: 'vedic-tip',
  NotificationType.careerUpdate: 'career-update',
  NotificationType.dashaUpcoming: 'dasha-upcoming',
  NotificationType.upcomingEvent: 'upcoming-event',
  NotificationType.unknown: 'unknown',
};
