// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ask_turn_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AskTurnResponse _$AskTurnResponseFromJson(Map<String, dynamic> json) =>
    _AskTurnResponse(
      id: json['id'] as String,
      sessionId: json['sessionId'] as String,
      question: json['question'] as String,
      status: $enumDecode(_$AskTurnStatusEnumMap, json['status']),
      mode: $enumDecode(_$AskModeEnumMap, json['mode']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      answer: json['answer'] as String?,
      answerPreview: json['answerPreview'] as String?,
      envelopeOpenedAt: json['envelopeOpenedAt'] == null
          ? null
          : DateTime.parse(json['envelopeOpenedAt'] as String),
      answeredAt: json['answeredAt'] == null
          ? null
          : DateTime.parse(json['answeredAt'] as String),
    );

Map<String, dynamic> _$AskTurnResponseToJson(_AskTurnResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sessionId': instance.sessionId,
      'question': instance.question,
      'status': _$AskTurnStatusEnumMap[instance.status]!,
      'mode': _$AskModeEnumMap[instance.mode]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'answer': instance.answer,
      'answerPreview': instance.answerPreview,
      'envelopeOpenedAt': instance.envelopeOpenedAt?.toIso8601String(),
      'answeredAt': instance.answeredAt?.toIso8601String(),
    };

const _$AskTurnStatusEnumMap = {
  AskTurnStatus.pending: 'pending',
  AskTurnStatus.answered: 'answered',
  AskTurnStatus.failed: 'failed',
  AskTurnStatus.refunded: 'refunded',
};

const _$AskModeEnumMap = {AskMode.vedic: 'vedic', AskMode.western: 'western'};
