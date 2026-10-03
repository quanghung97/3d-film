// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationMessageResponse _$ConversationMessageResponseFromJson(
  Map<String, dynamic> json,
) => _ConversationMessageResponse(
  id: json['id'] as String,
  role: $enumDecode(_$ConversationMessageRoleEnumMap, json['role']),
  content: json['content'] as String,
  status: $enumDecode(_$ConversationMessageStatusEnumMap, json['status']),
  isComplete: json['isComplete'] as bool,
  createdAt: DateTime.parse(json['createdAt'] as String),
  latestEventSequence: (json['latestEventSequence'] as num).toInt(),
  failureCode: json['failureCode'] as String?,
  replyToMessageId: json['replyToMessageId'] as String?,
  clientMessageId: json['clientMessageId'] as String?,
  quote: json['quote'] as String?,
);

Map<String, dynamic> _$ConversationMessageResponseToJson(
  _ConversationMessageResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'role': _$ConversationMessageRoleEnumMap[instance.role]!,
  'content': instance.content,
  'status': _$ConversationMessageStatusEnumMap[instance.status]!,
  'isComplete': instance.isComplete,
  'createdAt': instance.createdAt.toIso8601String(),
  'latestEventSequence': instance.latestEventSequence,
  'failureCode': instance.failureCode,
  'replyToMessageId': instance.replyToMessageId,
  'clientMessageId': instance.clientMessageId,
  'quote': instance.quote,
};

const _$ConversationMessageRoleEnumMap = {
  ConversationMessageRole.user: 'user',
  ConversationMessageRole.assistant: 'assistant',
};

const _$ConversationMessageStatusEnumMap = {
  ConversationMessageStatus.queued: 'queued',
  ConversationMessageStatus.generating: 'generating',
  ConversationMessageStatus.completed: 'completed',
  ConversationMessageStatus.failed: 'failed',
};
