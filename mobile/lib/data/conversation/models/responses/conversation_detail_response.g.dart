// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationDetailResponse _$ConversationDetailResponseFromJson(
  Map<String, dynamic> json,
) => _ConversationDetailResponse(
  id: json['id'] as String,
  title: json['title'] as String,
  settings: ConversationSettingsResponse.fromJson(
    json['settings'] as Map<String, dynamic>,
  ),
  messages: ConversationMessagePageResponse.fromJson(
    json['messages'] as Map<String, dynamic>,
  ),
  lastMessageAt: DateTime.parse(json['lastMessageAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  lastReadAt: json['lastReadAt'] == null
      ? null
      : DateTime.parse(json['lastReadAt'] as String),
  transit: json['transit'] == null
      ? null
      : ConversationTransitResponse.fromJson(
          json['transit'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ConversationDetailResponseToJson(
  _ConversationDetailResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'settings': instance.settings,
  'messages': instance.messages,
  'lastMessageAt': instance.lastMessageAt.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'lastReadAt': instance.lastReadAt?.toIso8601String(),
  'transit': instance.transit,
};
