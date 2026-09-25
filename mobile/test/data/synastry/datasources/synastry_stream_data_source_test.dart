import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/synastry/datasources/synastry_stream_data_source.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';

void main() {
  group('SynastryStreamDataSource.streamTurn', () {
    test('parses id/data frames into typed events', () async {
      final source = SynastryStreamDataSource(
        _dio(
          _StreamAdapter(
            bytes: _sse([
              'id: 1\ndata: {"sequence":1,"kind":"text_delta","turnId":"t1","content":"Hello "}',
              'id: 2\ndata: {"sequence":2,"kind":"text_delta","turnId":"t1","content":"world"}',
              'id: 3\ndata: {"sequence":3,"kind":"done","turnId":"t1"}',
            ]),
          ),
        ),
      );

      final events = await source.streamTurn('t1', after: 0).toList();

      expect(events, hasLength(3));
      expect(
        events
            .whereType<SynastryTextDeltaStreamEvent>()
            .map((e) => e.content)
            .join(),
        'Hello world',
      );
      expect(events.last, isA<SynastryDoneStreamEvent>());
    });

    test('ignores heartbeat comment lines', () async {
      final source = SynastryStreamDataSource(
        _dio(
          _StreamAdapter(
            bytes: Stream.value(
              Uint8List.fromList(
                utf8.encode(
                  ': heartbeat\n\n'
                  'id: 1\ndata: {"sequence":1,"kind":"done","turnId":"t1"}\n\n',
                ),
              ),
            ),
          ),
        ),
      );

      final events = await source.streamTurn('t1', after: 0).toList();

      expect(events.single, isA<SynastryDoneStreamEvent>());
    });

    test('sends the resume cursor as both query and Last-Event-ID', () async {
      final adapter = _StreamAdapter(
        bytes: _sse(['id: 8\ndata: {"sequence":8,"kind":"done","turnId":"t1"}']),
      );
      final source = SynastryStreamDataSource(_dio(adapter));

      await source.streamTurn('t1', after: 7).toList();

      expect(adapter.request?.path, '/synastry/t1/events');
      expect(adapter.request?.queryParameters['after'], 7);
      expect(adapter.request?.headers['Last-Event-ID'], '7');
    });

    test('rejects a frame whose turn is not the one requested', () async {
      final source = SynastryStreamDataSource(
        _dio(
          _StreamAdapter(
            bytes: _sse([
              'id: 1\ndata: {"sequence":1,"kind":"text_delta","turnId":"other","content":"x"}',
            ]),
          ),
        ),
      );

      await expectLater(
        source.streamTurn('t1', after: 0).toList(),
        throwsA(isA<SynastryStreamException>()),
      );
    });

    test('rejects a frame whose id and payload sequence disagree', () async {
      final source = SynastryStreamDataSource(
        _dio(
          _StreamAdapter(
            bytes: _sse([
              'id: 1\ndata: {"sequence":9,"kind":"text_delta","turnId":"t1","content":"x"}',
            ]),
          ),
        ),
      );

      await expectLater(
        source.streamTurn('t1', after: 0).toList(),
        throwsA(isA<SynastryStreamException>()),
      );
    });

    test('rejects a stream that ends without a terminal frame', () async {
      final source = SynastryStreamDataSource(
        _dio(
          _StreamAdapter(
            bytes: _sse([
              'id: 1\ndata: {"sequence":1,"kind":"text_delta","turnId":"t1","content":"cut"}',
            ]),
          ),
        ),
      );

      await expectLater(
        source.streamTurn('t1', after: 0).toList(),
        throwsA(isA<SynastryStreamException>()),
      );
    });

    test('surfaces a terminal error frame with its code', () async {
      final source = SynastryStreamDataSource(
        _dio(
          _StreamAdapter(
            bytes: _sse([
              'id: 1\ndata: {"sequence":1,"kind":"error","turnId":"t1","code":"AI-001"}',
            ]),
          ),
        ),
      );

      final events = await source.streamTurn('t1', after: 0).toList();

      expect(
        (events.single as SynastryErrorStreamEvent).code,
        'AI-001',
      );
    });

    test('rejects a negative resume cursor before any request', () async {
      final adapter = _StreamAdapter(bytes: const Stream.empty());
      final source = SynastryStreamDataSource(_dio(adapter));

      await expectLater(
        source.streamTurn('t1', after: -1).toList(),
        throwsA(isA<SynastryStreamException>()),
      );
      expect(adapter.request, isNull);
    });
  });
}

/// Frames joined with the blank line that terminates each SSE event.
Stream<Uint8List> _sse(List<String> frames) => Stream.value(
  Uint8List.fromList(utf8.encode('${frames.join('\n\n')}\n\n')),
);

Dio _dio(_StreamAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;

final class _StreamAdapter implements HttpClientAdapter {
  _StreamAdapter({required this.bytes});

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
