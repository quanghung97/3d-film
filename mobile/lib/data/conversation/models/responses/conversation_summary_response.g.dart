// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationSummaryResponse _$ConversationSummaryResponseFromJson(
  Map<String, dynamic> json,
) => _ConversationSummaryResponse(
  id: json['id'] as String,
  title: json['title'] as String,
  latestMessagePreview: json['latestMessagePreview'] as String,
  latestGenerationStatus: $enumDecode(
    _$ConversationGenerationStatusEnumMap,
    json['latestGenerationStatus'],
  ),
  hasUnreadReply: json['hasUnreadReply'] as bool,
  lastMessageAt: DateTime.parse(json['lastMessageAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ConversationSummaryResponseToJson(
  _ConversationSummaryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'latestMessagePreview': instance.latestMessagePreview,
  'latestGenerationStatus':
      _$ConversationGenerationStatusEnumMap[instance.latestGenerationStatus]!,
  'hasUnreadReply': instance.hasUnreadReply,
  'lastMessageAt': instance.lastMessageAt.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$ConversationGenerationStatusEnumMap = {
  ConversationGenerationStatus.queued: 'queued',
  ConversationGenerationStatus.generating: 'generating',
  ConversationGenerationStatus.completed: 'completed',
  ConversationGenerationStatus.failed: 'failed',
};
