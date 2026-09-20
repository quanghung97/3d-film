import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/datasources/conversation_stream_data_source.dart';
import 'package:lifelight/domain/conversation/entities/conversation_stream_event.dart';

void main() {
  test(
    'parses fragmented UTF-8, comments, multiline data, and terminal done',
    () async {
      final adapter = _StreamAdapter(
        Stream.fromIterable([
          Uint8List.fromList(
            utf8.encode(
              ': heartbeat\r\n\r\nid: 1\r\ndata: {"sequence":1,"kind":"text_delta","assistantMessageId":"assistant-1","content":"caf',
            ),
          ),
          Uint8List.fromList([0xC3]),
          Uint8List.fromList([0xA9]),
          Uint8List.fromList(utf8.encode('"}\r\n\r\n')),
          Uint8List.fromList(
            utf8.encode(
              'id: 2\r\ndata: {"sequence":2,"kind":"done","assistantMessageId":"assistant-1","completedAt":"2026-09-16T01:00:00Z"}\r\n\r\n',
            ),
          ),
        ]),
      );
      final source = ConversationStreamDataSource(_dio(adapter));

      final events = await source
          .streamMessage('assistant-1', after: 0)
          .toList();

      expect(events, hasLength(2));
      expect(
        (events.first as ConversationTextDeltaStreamEvent).content,
        'café',
      );
      expect(events.last, isA<ConversationDoneStreamEvent>());
      expect(adapter.request?.queryParameters, {'after': 0});
      expect(adapter.request?.headers['Accept'], 'text/event-stream');
      expect(adapter.request?.headers['Last-Event-ID'], '0');
    },
  );

  test('supports multiline data fields', () async {
    final adapter = _StreamAdapter(
      Stream.value(
        Uint8List.fromList(
          utf8.encode(
            'id: 1\ndata: {"sequence":1,"kind":"done",\n'
            'data: "assistantMessageId":"assistant-1",\n'
            'data: "completedAt":"2026-09-16T01:00:00Z"}\n\n',
          ),
        ),
      ),
    );

    final events = await ConversationStreamDataSource(
      _dio(adapter),
    ).streamMessage('assistant-1', after: 0).toList();

    expect(events, [isA<ConversationDoneStreamEvent>()]);
  });

  test('supports multiple LF-framed events in one chunk', () async {
    final adapter = _StreamAdapter(
      Stream.value(
        Uint8List.fromList(
          utf8.encode(
            'id: 1\ndata: {"sequence":1,"kind":"status","assistantMessageId":"assistant-1","status":"queued"}\n\n'
            'id: 2\ndata: {"sequence":2,"kind":"error","assistantMessageId":"assistant-1","code":"AI-001","partial":true,"refunded":true}\n\n',
          ),
        ),
      ),
    );

    final events = await ConversationStreamDataSource(
      _dio(adapter),
    ).streamMessage('assistant-1', after: 0).toList();

    expect(events, [
      isA<ConversationStatusStreamEvent>(),
      isA<ConversationErrorStreamEvent>(),
    ]);
  });

  test('returns a typed error for mismatched ids and malformed JSON', () async {
    for (final payload in [
      'id: 2\ndata: {"sequence":1,"kind":"done","assistantMessageId":"assistant-1","completedAt":"2026-09-16T01:00:00Z"}\n\n',
      'id: 1\ndata: {not-json}\n\n',
    ]) {
      final source = ConversationStreamDataSource(
        _dio(
          _StreamAdapter(
            Stream.value(Uint8List.fromList(utf8.encode(payload))),
          ),
        ),
      );

      await expectLater(
        source.streamMessage('assistant-1', after: 0).toList(),
        throwsA(isA<ConversationStreamException>()),
      );
    }
  });

  test('treats EOF without done or error as transport failure', () async {
    final source = ConversationStreamDataSource(
      _dio(
        _StreamAdapter(
          Stream.value(
            Uint8List.fromList(
              utf8.encode(
                'id: 1\ndata: {"sequence":1,"kind":"text_delta","assistantMessageId":"assistant-1","content":"partial"}\n\n',
              ),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      source.streamMessage('assistant-1', after: 0).toList(),
      throwsA(isA<ConversationStreamException>()),
    );
  });

  test('cancelling the consumer cancels the underlying byte stream', () async {
    final controller = StreamController<Uint8List>();
    var cancelled = false;
    controller.onCancel = () {
      cancelled = true;
    };
    final source = ConversationStreamDataSource(
      _dio(_StreamAdapter(controller.stream)),
    );

    final subscription = source
        .streamMessage('assistant-1', after: 0)
        .listen((_) {});
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    await controller.close();

    expect(cancelled, isTrue);
  });
}

Dio _dio(_StreamAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;

final class _StreamAdapter implements HttpClientAdapter {
  _StreamAdapter(this.bytes);

  final Stream<Uint8List> bytes;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody(
      bytes,
      200,
      headers: {
        Headers.contentTypeHeader: ['text/event-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
