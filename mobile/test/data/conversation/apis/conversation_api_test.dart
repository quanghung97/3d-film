import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/apis/conversation_api.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';

void main() {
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
        'currentLatitude': 10.8231,
        'currentLongitude': 106.6297,
      });
      expect(response.data?.generationStatus.name, 'queued');
    },
  );
}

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
