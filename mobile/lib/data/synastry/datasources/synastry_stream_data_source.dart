import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';

/// Typed parser and Dio source for one replayable Synastry reading SSE stream.
///
/// Calls Dio directly rather than going through `SynastryApi`: Retrofit
/// deserializes a whole JSON body, which an open-ended event stream never
/// produces. Same approach as `ConversationStreamDataSource`.
@injectable
final class SynastryStreamDataSource {
  /// Creates a stream source over the injected authenticated Dio client.
  SynastryStreamDataSource(@Named(DioScope.main) this._dio);

  static const _maxSafeSequence = 9007199254740991;

  final Dio _dio;

  /// Opens one cold stream and cancels its HTTP request when disposed.
  Stream<SynastryStreamEvent> streamTurn(
    String turnId, {
    required int after,
  }) async* {
    if (after < 0 || after > _maxSafeSequence) {
      throw const SynastryStreamException('Invalid replay sequence');
    }

    final cancelToken = CancelToken();
    try {
      final response = await _dio.get<ResponseBody>(
        '/synastry/$turnId/events',
        queryParameters: {'after': after},
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            Headers.acceptHeader: 'text/event-stream',
            'Last-Event-ID': '$after',
          },
        ),
      );
      final body = response.data;
      if (body == null) {
        throw const SynastryStreamException('Missing stream body');
      }
      yield* _parse(body.stream, turnId);
    } finally {
      if (!cancelToken.isCancelled) cancelToken.cancel();
    }
  }

  Stream<SynastryStreamEvent> _parse(
    Stream<Uint8List> bytes,
    String turnId,
  ) async* {
    var buffer = '';
    String? eventId;
    final dataLines = <String>[];
    var terminalSeen = false;

    try {
      await for (final chunk in utf8.decoder.bind(bytes)) {
        buffer = (StringBuffer(buffer)..write(chunk)).toString();
        while (true) {
          final newlineIndex = buffer.indexOf('\n');
          if (newlineIndex < 0) break;
          var line = buffer.substring(0, newlineIndex);
          buffer = buffer.substring(newlineIndex + 1);
          if (line.endsWith('\r')) line = line.substring(0, line.length - 1);

          if (line.isEmpty) {
            if (dataLines.isEmpty) {
              eventId = null;
              continue;
            }
            if (terminalSeen) {
              throw const SynastryStreamException(
                'Event received after terminal event',
              );
            }
            final event = _decodeEvent(eventId, dataLines, turnId);
            eventId = null;
            dataLines.clear();
            terminalSeen =
                event is SynastryDoneStreamEvent ||
                event is SynastryErrorStreamEvent;
            yield event;
            continue;
          }

          // `:` opens a comment line — the server's keep-alive heartbeat.
          if (line.startsWith(':')) continue;
          if (line.startsWith('id:')) {
            eventId = _fieldValue(line, 'id:');
          } else if (line.startsWith('data:')) {
            dataLines.add(_fieldValue(line, 'data:'));
          }
        }
      }
    } on SynastryStreamException {
      rethrow;
    } on Object {
      throw const SynastryStreamException('Malformed SSE bytes');
    }

    if (buffer.isNotEmpty || eventId != null || dataLines.isNotEmpty) {
      throw const SynastryStreamException('Incomplete SSE frame');
    }
    if (!terminalSeen) {
      throw const SynastryStreamException('Stream ended before terminal event');
    }
  }

  SynastryStreamEvent _decodeEvent(
    String? rawId,
    List<String> dataLines,
    String turnId,
  ) {
    final id = _parseSequence(rawId);
    final decoded = _decodeJson(dataLines);
    final sequence = decoded['sequence'];
    if (sequence is! int ||
        sequence < 0 ||
        sequence > _maxSafeSequence ||
        sequence != id) {
      throw const SynastryStreamException('Invalid event sequence');
    }
    if (decoded['turnId'] != turnId) {
      throw const SynastryStreamException('Mismatched turn');
    }
    final kind = decoded['kind'];
    if (kind is! String) {
      throw const SynastryStreamException('Missing event kind');
    }

    return switch (kind) {
      'text_delta' => _textDeltaEvent(decoded, sequence, turnId),
      'done' => SynastryDoneStreamEvent(sequence: sequence, turnId: turnId),
      'error' => _errorEvent(decoded, sequence, turnId),
      _ => throw const SynastryStreamException('Unknown event kind'),
    };
  }

  SynastryTextDeltaStreamEvent _textDeltaEvent(
    Map<String, dynamic> json,
    int sequence,
    String turnId,
  ) {
    final content = json['content'];
    if (content is! String) {
      throw const SynastryStreamException('Invalid text delta');
    }
    return SynastryTextDeltaStreamEvent(
      sequence: sequence,
      turnId: turnId,
      content: content,
    );
  }

  SynastryErrorStreamEvent _errorEvent(
    Map<String, dynamic> json,
    int sequence,
    String turnId,
  ) {
    final code = json['code'];
    if (code is! String) {
      throw const SynastryStreamException('Invalid error event');
    }
    return SynastryErrorStreamEvent(
      sequence: sequence,
      turnId: turnId,
      code: code,
    );
  }

  Map<String, dynamic> _decodeJson(List<String> dataLines) {
    try {
      final payload = dataLines.join('\n');
      final value = jsonDecode(payload);
      if (value is Map<String, dynamic>) return value;
    } on FormatException {
      // Convert all framing/JSON failures into the typed stream error below.
    }
    throw const SynastryStreamException('Malformed event JSON');
  }

  int _parseSequence(String? rawId) {
    final sequence = rawId == null ? null : int.tryParse(rawId);
    if (sequence == null || sequence < 0 || sequence > _maxSafeSequence) {
      throw const SynastryStreamException('Missing event id');
    }
    return sequence;
  }

  String _fieldValue(String line, String field) {
    var value = line.substring(field.length);
    if (value.startsWith(' ')) value = value.substring(1);
    return value;
  }
}
