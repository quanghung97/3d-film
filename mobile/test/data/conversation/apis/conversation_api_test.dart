import 'dart:convert';
import 'dart:typed_data';

import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/apis/conversation_api.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/conversation/models/requests/create_message_request.dart';
import 'package:lifelight/data/conversation/models/requests/mark_conversation_read_request.dart';
import 'package:lifelight/data/conversation/models/requests/report_message_request.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';

void main() {
  test('gets unread status without pagination or a user identifier', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': {'hasUnreadReply': true},
      },
    );
    final api = ConversationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getUnreadStatus();

    expect(response.data?.hasUnreadReply, isTrue);
    expect(adapter.request?.method, 'GET');
    expect(adapter.request?.path, '/conversations/unread-status');
    expect(adapter.request?.queryParameters, isEmpty);
  });

  test(
    'parses false unread status without treating it as missing data',
    () async {
      final adapter = _RecordingAdapter(
        responseBody: {
          'success': true,
          'message': 'OK',
          'data': {'hasUnreadReply': false},
        },
      );
      final api = ConversationApi(
        Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter,
      );

      expect((await api.getUnreadStatus()).data?.hasUnreadReply, isFalse);
    },
  );

  for (final data in <Map<String, dynamic>>[
    {},
    {'hasUnreadReply': null},
    {'hasUnreadReply': 'false'},
  ]) {
    test(
      'rejects malformed unread status $data through the API parser',
      () async {
        final adapter = _RecordingAdapter(
          responseBody: {'success': true, 'message': 'OK', 'data': data},
        );
        final api = ConversationApi(
          Dio(BaseOptions(baseUrl: 'https://api.example.test'))
            ..httpClientAdapter = adapter,
        );

        await expectLater(api.getUnreadStatus(), throwsA(isA<TypeError>()));
      },
    );
  }

  test('gets conversations with the cursor query parameters', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': [
          {
            'id': 'conversation-1',
            'title': 'Morning guidance',
            'latestMessagePreview': 'Focus on one clear next step.',
            'latestGenerationStatus': 'completed',
            'hasUnreadReply': false,
            'lastMessageAt': '2026-09-14T09:30:00.000Z',
            'createdAt': '2026-09-14T09:00:00.000Z',
          },
        ],
        'meta': {
          'limit': 10,
          'endCursor': 'cursor-next',
          'hasNextPage': true,
          'hasPrevPage': true,
        },
      },
    );
    final api = ConversationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getConversations(
      after: 'cursor-before',
      limit: 10,
    );

    expect(adapter.request?.method, 'GET');
    expect(adapter.request?.path, '/conversations');
    expect(adapter.request?.queryParameters, {
      'after': 'cursor-before',
      'limit': 10,
    });
    expect(response.data?.single.id, 'conversation-1');
    expect(response.meta?.endCursor, 'cursor-next');
  });

  test(
    'creates a conversation with the canonical path and request body',
    () async {
      final adapter = _RecordingAdapter(
        responseBody: {
          'success': true,
          'message': 'Accepted',
          'data': {
            'conversationId': 'conversation-1',
            'userMessageId': 'message-user-1',
            'assistantMessageId': 'message-assistant-1',
            'generationStatus': 'queued',
            'latestEventSequence': 1,
          },
        },
      );
      final api = ConversationApi(
        Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter,
      );
      final input = CreateConversationInput(
        clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
        message: 'What should I focus on next?',
        language: 'en',
        mode: AstrologyMode.vedic,
        readingVoice: ReadingVoiceEnum.warmFriend,
        readingLength: ReadingDepthEnum.deep,
        currentLatitude: 10.8231,
        currentLongitude: 106.6297,
      );

      final response = await api.createConversation(
        CreateConversationRequest.fromInput(input),
      );

      expect(adapter.request?.method, 'POST');
      expect(adapter.request?.path, '/conversations');
      expect(adapter.requestBody, {
        'clientMessageId': '550e8400-e29b-41d4-a716-446655440000',
        'message': 'What should I focus on next?',
        'language': 'en',
        'mode': 'vedic',
        'readingVoice': 'warm_friend',
        'readingLength': 'deep',
        'currentLatitude': 10.8231,
        'currentLongitude': 106.6297,
      });
      expect(response.data?.generationStatus.name, 'queued');
    },
  );

  test(
    'gets one Conversation detail with the canonical older cursor',
    () async {
      final adapter = _RecordingAdapter(
        responseBody: {'success': true, 'message': 'OK', 'data': _detailJson()},
      );
      final api = ConversationApi(
        Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter,
      );

      final response = await api.getConversation(
        'conversation-1',
        after: 'older-cursor',
        limit: 20,
      );

      expect(adapter.request?.method, 'GET');
      expect(adapter.request?.path, '/conversations/conversation-1');
      expect(adapter.request?.queryParameters, {
        'after': 'older-cursor',
        'limit': 20,
      });
      expect(response.data?.id, 'conversation-1');
    },
  );

  test('sends a follow-up with only the accepted two-field body', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'Accepted',
        'data': {
          'conversationId': 'conversation-1',
          'userMessageId': 'message-user-2',
          'assistantMessageId': 'message-assistant-2',
          'generationStatus': 'queued',
          'latestEventSequence': 1,
        },
      },
    );
    final api = ConversationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    await api.sendMessage(
      'conversation-1',
      const CreateMessageRequest(
        clientMessageId: '550e8400-e29b-41d4-a716-446655440001',
        message: 'Can you explain that further?',
      ),
    );

    expect(adapter.request?.path, '/conversations/conversation-1/messages');
    expect(adapter.requestBody, {
      'clientMessageId': '550e8400-e29b-41d4-a716-446655440001',
      'message': 'Can you explain that further?',
    });
  });

  test('uses canonical read and report paths', () async {
    final adapter = _RecordingAdapter(
      responseBody: {'success': true, 'message': 'OK'},
    );
    final api = ConversationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    await api.markConversationRead(
      'conversation-1',
      const MarkConversationReadRequest(assistantMessageId: 'assistant-1'),
    );
    expect(adapter.request?.method, 'POST');
    expect(adapter.request?.path, '/conversations/conversation-1/read');
    expect(adapter.requestBody, {'assistantMessageId': 'assistant-1'});

    await api.reportMessage(
      'assistant-message-1',
      const ReportMessageRequest(reason: 'Not useful'),
    );
    expect(adapter.request?.method, 'POST');
    expect(adapter.request?.path, '/messages/assistant-message-1/report');
    expect(adapter.requestBody, {'reason': 'Not useful'});
  });
}

Map<String, dynamic> _detailJson() => {
  'id': 'conversation-1',
  'title': 'A conversation',
  'settings': {
    'mode': 'western',
    'personaId': 'digital-soulmate',
    'language': 'en',
    'currentLatitude': null,
    'currentLongitude': null,
  },
  'messages': {
    'data': [],
    'meta': {
      'limit': 20,
      'startCursor': null,
      'endCursor': null,
      'hasNextPage': false,
      'hasPrevPage': false,
    },
  },
  'lastMessageAt': '2026-09-16T01:00:00.000Z',
  'lastReadAt': null,
  'createdAt': '2026-09-16T00:00:00.000Z',
};

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody});

  final Map<String, dynamic> responseBody;
  RequestOptions? request;
  Object? requestBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    if (requestStream != null) {
      final bytes = await requestStream.fold<BytesBuilder>(
        BytesBuilder(copy: false),
        (builder, chunk) => builder..add(chunk),
      );
      requestBody = jsonDecode(utf8.decode(bytes.takeBytes()));
    }
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
