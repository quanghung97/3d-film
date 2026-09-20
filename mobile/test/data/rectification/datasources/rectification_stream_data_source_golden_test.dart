import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/rectification/datasources/rectification_stream_data_source.dart';
import 'package:lifelight/data/rectification/models/requests/rectify_turn_request.dart';
import 'package:lifelight/domain/rectification/entities/rectification_confidence_tier.dart'
    show RectificationConfidenceTierWire;
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';

import '../../../support/rectification_wire_golden.dart';

/// Parses frames sourced ONLY from `contracts/rectification/wire-golden.json`
/// (see `rectification_wire_golden.dart`) — nobody in this file hand-types a
/// backend wire shape. If the backend renames a key or re-nests a payload,
/// its e2e spec regenerates the golden and THIS test fails, instead of a
/// hand-authored fixture quietly encoding the same wrong assumption the
/// production code has.
void main() {
  final golden = loadRectificationWireGolden();

  test('a text_delta frame from the golden fixture surfaces its '
      'event.content as the message content', () async {
    final frame = golden['textDeltaFrame'] as Map<String, dynamic>;
    final adapter = _StreamAdapter(
      bytes: Stream.value(
        Uint8List.fromList(utf8.encode(sseFrame(frame))),
      ),
      headers: {
        'x-rectification-session-id': ['rect-session-1'],
      },
    );
    final source = RectificationStreamDataSource(_dio(adapter));

    final events = await source
        .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
        .toList();

    final messageEvent = events.whereType<RectificationMessageTurnEvent>().last;
    expect(
      messageEvent.message.content,
      (frame['event'] as Map<String, dynamic>)['content'],
    );
  });

  test('a result frame from the golden fixture surfaces a ProposedTime with '
      'the frame\'s sibling proposedTimeId as its id and the nested '
      'event.confidenceScore', () async {
    final frame = golden['resultFrame'] as Map<String, dynamic>;
    final event = frame['event'] as Map<String, dynamic>;
    final adapter = _StreamAdapter(
      bytes: Stream.value(
        Uint8List.fromList(utf8.encode(sseFrame(frame))),
      ),
      headers: {
        'x-rectification-session-id': ['rect-session-1'],
      },
    );
    final source = RectificationStreamDataSource(_dio(adapter));

    final events = await source
        .streamTurn(const RectifyTurnRequest(knownTime: '14:00'))
        .toList();

    final proposedTimesEvent =
        events.whereType<RectificationProposedTimesTurnEvent>().last;
    final proposedTime = proposedTimesEvent.proposedTimes.single;

    expect(proposedTime.id, frame['proposedTimeId']);
    expect(proposedTime.finalTime, event['finalTime']);
    expect(proposedTime.ascSign, event['ascSign']);
    expect(proposedTime.rationale, event['rationale']);
    expect(proposedTime.confidenceScore, event['confidenceScore']);
    expect(proposedTime.confidenceTier.wireValue, event['confidenceTier']);
  });

  test('an error frame from the golden fixture throws an ApiException whose '
      'code is event.message (the app error code), not event.code (the '
      'SDK\'s own ChatErrorCode)', () async {
    final frame = golden['errorFrame'] as Map<String, dynamic>;
    final event = frame['event'] as Map<String, dynamic>;
    final adapter = _StreamAdapter(
      bytes: Stream.value(
        Uint8List.fromList(utf8.encode(sseFrame(frame))),
      ),
      headers: {
        'x-rectification-session-id': ['rect-session-1'],
      },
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

    expect(error, isNotNull);
    expect(error?.code, event['message']);
    expect(error?.code, isNot(event['code']));
  });
}

Dio _dio(_StreamAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = adapter;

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

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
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
