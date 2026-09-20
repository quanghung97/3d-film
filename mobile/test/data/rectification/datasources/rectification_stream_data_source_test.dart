import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/rectification/datasources/rectification_stream_data_source.dart';
import 'package:lifelight/data/rectification/models/requests/rectify_turn_request.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';

void main() {
  group('RectificationStreamDataSource.streamTurn', () {
    test('yields the session-started event from the response header before '
        'any frame', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"text_delta","event":{"content":"Chào"}}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      expect(events.first, isA<RectificationSessionStartedTurnEvent>());
      expect(
        (events.first as RectificationSessionStartedTurnEvent).sessionId,
        'rect-session-1',
      );
    });

    test('throws when the session header is missing', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(utf8.encode('data: {"kind":"status"}\n\n')),
        ),
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      await expectLater(
        source.streamTurn(const RectifyTurnRequest(knownTime: '14:00')).toList(),
        throwsA(isA<ApiException>()),
      );
    });

    test('on a follow-up turn, throws if the response header session id '
        'does not match the requested sessionId', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(utf8.encode('data: {"kind":"status"}\n\n')),
        ),
        headers: {
          'x-rectification-session-id': ['a-different-session'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      await expectLater(
        source
            .streamTurn(
              const RectifyTurnRequest(
                sessionId: 'rect-session-1',
                message: 'Mùa hè',
              ),
            )
            .toList(),
        throwsA(isA<ApiException>()),
      );
    });

    test('reassembles UTF-8 split mid-multibyte character across chunks', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.fromIterable([
          Uint8List.fromList(
            utf8.encode('data: {"kind":"text_delta","event":{"content":"caf'),
          ),
          Uint8List.fromList([0xC3]),
          Uint8List.fromList([0xA9]),
          Uint8List.fromList(utf8.encode('"}}\n\n')),
        ]),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      final message = events
          .whereType<RectificationMessageTurnEvent>()
          .first
          .message;
      expect(message.content, 'café');
    });

    test('heartbeat comment lines produce no events', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              ': heartbeat\n\n'
              'data: {"kind":"text_delta","event":{"content":"Chào"}}\n\n'
              ': heartbeat\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      // Just the session-started event plus one streaming message, plus the
      // final flush — no event for either heartbeat comment.
      expect(
        events.whereType<RectificationMessageTurnEvent>().length,
        2,
      );
    });

    test('a stream that ends with no terminal frame completes normally '
        '(regression guard: rectification has no terminal sentinel, unlike '
        'ConversationStreamDataSource)', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"text_delta","event":{"content":"Chào"}}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      // Must not throw.
      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      expect(events, isNotEmpty);
    });

    test('flushes the accumulated message once as isStreaming:false when '
        'the stream ends without a result frame', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"text_delta","event":{"content":"Chào"}}\n\n'
              'data: {"kind":"text_delta","event":{"content":" bạn"}}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      final messageEvents = events.whereType<RectificationMessageTurnEvent>();
      expect(messageEvents.length, 3); // 2 partials + 1 final flush
      expect(messageEvents.last.message.isStreaming, isFalse);
      expect(messageEvents.last.message.content, 'Chào bạn');
      // All share the same locally generated id (stable across the turn).
      expect(
        messageEvents.map((e) => e.message.id).toSet(),
        hasLength(1),
      );
    });

    test('a result frame yields the cumulative candidate list across two '
        'result frames, not just the latest one', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"result","proposedTimeId":"proposal-1",'
              '"event":{"finalTime":"14:23:00","ascSign":"Simha","confidenceTier":"Very High","rationale":"r1"}}\n\n'
              'data: {"kind":"result","proposedTimeId":"proposal-2",'
              '"event":{"finalTime":"15:07:00","ascSign":"Simha","confidenceTier":"High","rationale":"r2"}}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      final resultEvents = events
          .whereType<RectificationProposedTimesTurnEvent>()
          .toList();
      expect(resultEvents, hasLength(2));
      expect(resultEvents.first.proposedTimes, hasLength(1));
      expect(resultEvents.last.proposedTimes, hasLength(2));
      expect(
        resultEvents.last.proposedTimes.map((p) => p.id),
        ['proposal-1', 'proposal-2'],
      );
    });

    test('session_started, status, and reasoning_delta frames produce zero '
        'events (dropped, no domain surface)', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"session_started","sessionId":"engine-session-9"}\n\n'
              'data: {"kind":"status","status":"thinking"}\n\n'
              'data: {"kind":"reasoning_delta","content":"internal reasoning"}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      // Only the session-started (header-derived) event, nothing else.
      expect(events, hasLength(1));
      expect(events.single, isA<RectificationSessionStartedTurnEvent>());
    });

    test('an unknown frame kind is ignored, not thrown', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"future_kind","payload":"whatever"}\n\n'
              'data: {"kind":"text_delta","event":{"content":"Chào"}}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final events = await source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .toList();

      expect(events.whereType<RectificationMessageTurnEvent>(), isNotEmpty);
    });

    test('malformed frame JSON throws', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(utf8.encode('data: {not-json}\n\n')),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      await expectLater(
        source.streamTurn(const RectifyTurnRequest(knownTime: '14:00')).toList(),
        throwsA(isA<ApiException>()),
      );
    });

    test('an AI-001 error frame throws an ApiException with '
        'isAiUnavailable true, an SRV-001 frame with it false', () async {
      // Real backend shape (`rectification.constants.ts`
      // `SYNTHETIC_MODEL_UNAVAILABLE_EVENT`/`SYNTHETIC_INTERNAL_ERROR_EVENT`,
      // matching the SDK's `ChatEvent` union): the payload is nested under
      // `event`, exactly like `result`/`session_started`, and the app error
      // code we care about is carried in `event.message`
      // (`"AI-001"`/`"SRV-001"`) — `event.code` is the SDK's own
      // `ChatErrorCode` (`MODEL_UNAVAILABLE`/`INTERNAL`), a different value
      // we intentionally drop (see the parser).
      final aiAdapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"error","event":{"code":"MODEL_UNAVAILABLE","message":"AI-001"}}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final aiSource = RectificationStreamDataSource(_dio(aiAdapter));
      ApiException? aiError;
      try {
        await aiSource
            .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
            .toList();
      } on ApiException catch (e) {
        aiError = e;
      }
      expect(aiError?.isAiUnavailable, isTrue);

      final srvAdapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'data: {"kind":"error","event":{"code":"INTERNAL","message":"SRV-001"}}\n\n',
            ),
          ),
        ),
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final srvSource = RectificationStreamDataSource(_dio(srvAdapter));
      ApiException? srvError;
      try {
        await srvSource
            .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
            .toList();
      } on ApiException catch (e) {
        srvError = e;
      }
      expect(srvError?.isAiUnavailable, isFalse);
    });

    test('a 429 QUOTA-001 enveloped JSON failure before any SSE byte throws '
        'an ApiException preserving the code — the case that fails without '
        'validateStatus', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              jsonEncode({
                'success': false,
                'message': 'Monthly quota exceeded',
                'error': {'code': 'QUOTA-001'},
              }),
            ),
          ),
        ),
        statusCode: 429,
        contentType: 'application/json',
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      ApiException? error;
      try {
        await source
            .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
            .toList();
      } on ApiException catch (e) {
        error = e;
      }
      expect(error?.code, 'QUOTA-001');
    });

    test('a 402 QUOTA-001 failure preserves the HTTP status in errorCode — '
        'the same code is 429 for a blocked Free tier and 402 only once a '
        'paid tier has exhausted its monthly allowance, so the UI can only '
        'tell the two apart through the status', () async {
      final adapter = _StreamAdapter(
        bytes: Stream.value(
          Uint8List.fromList(
            utf8.encode(
              jsonEncode({
                'success': false,
                'message': 'Monthly quota exceeded',
                'error': {'code': 'QUOTA-001'},
              }),
            ),
          ),
        ),
        statusCode: 402,
        contentType: 'application/json',
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      ApiException? error;
      try {
        await source
            .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
            .toList();
      } on ApiException catch (e) {
        error = e;
      }
      expect(error?.code, 'QUOTA-001');
      expect(error?.errorCode, 402);
    });

    test('cancelling the consumer cancels the underlying byte stream', () async {
      final controller = StreamController<Uint8List>();
      var cancelled = false;
      controller.onCancel = () => cancelled = true;
      final adapter = _StreamAdapter(
        bytes: controller.stream,
        headers: {
          'x-rectification-session-id': ['rect-session-1'],
        },
      );
      final source = RectificationStreamDataSource(_dio(adapter));

      final subscription = source
          .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
          .listen((_) {});
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();
      await controller.close();

      expect(cancelled, isTrue);
    });
  });
}

Dio _dio(_StreamAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;

/// [_StreamAdapter] extended (per the plan) to carry an arbitrary status
/// code and response headers, so pre-stream failures (429/400) and the
/// `X-Rectification-Session-Id` header can both be exercised.
final class _StreamAdapter implements HttpClientAdapter {
  _StreamAdapter({
    required this.bytes,
    this.statusCode = 200,
    this.contentType = 'text/event-stream',
    this.headers = const {},
  });

  final Stream<Uint8List> bytes;
  final int statusCode;
  final String contentType;
  final Map<String, List<String>> headers;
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
      statusCode,
      headers: {
        Headers.contentTypeHeader: [contentType],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
