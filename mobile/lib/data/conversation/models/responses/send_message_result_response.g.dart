// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_result_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SendMessageResultResponse _$SendMessageResultResponseFromJson(
  Map<String, dynamic> json,
) => _SendMessageResultResponse(
  conversationId: json['conversationId'] as String,
  userMessageId: json['userMessageId'] as String,
  assistantMessageId: json['assistantMessageId'] as String,
  generationStatus: $enumDecode(
    _$ConversationGenerationStatusEnumMap,
    json['generationStatus'],
  ),
  latestEventSequence: (json['latestEventSequence'] as num).toInt(),
);

Map<String, dynamic> _$SendMessageResultResponseToJson(
  _SendMessageResultResponse instance,
) => <String, dynamic>{
  'conversationId': instance.conversationId,
  'userMessageId': instance.userMessageId,
  'assistantMessageId': instance.assistantMessageId,
  'generationStatus':
      _$ConversationGenerationStatusEnumMap[instance.generationStatus]!,
  'latestEventSequence': instance.latestEventSequence,
};

const _$ConversationGenerationStatusEnumMap = {
  ConversationGenerationStatus.queued: 'queued',
  ConversationGenerationStatus.generating: 'generating',
  ConversationGenerationStatus.completed: 'completed',
  ConversationGenerationStatus.failed: 'failed',
};
