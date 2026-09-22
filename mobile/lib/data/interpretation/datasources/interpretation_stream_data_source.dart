import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/data/interpretation/models/responses/interpretation_response.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';

/// Typed parser and Dio source for one life-map interpretation SSE stream.
@injectable
final class InterpretationStreamDataSource {
  /// Creates a stream source over the injected authenticated Dio client.
  InterpretationStreamDataSource(@Named(DioScope.main) this._dio);

  final Dio _dio;

  /// Opens one cold stream and cancels its HTTP request when disposed.
  Stream<InterpretationStreamEvent> streamInterpretation(
    InterpretationDeepDiveRequest request,
  ) async* {
    final cancelToken = CancelToken();
    try {
      final response = await _dio.get<ResponseBody>(
        '/interpretations/stream',
        queryParameters: request.toJson(),
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: {Headers.acceptHeader: 'text/event-stream'},
        ),
      );
      final body = response.data;
      if (body == null) {
        throw const InterpretationStreamException('Missing stream body');
      }
      yield* _parse(body.stream);
    } finally {
      if (!cancelToken.isCancelled) cancelToken.cancel();
    }
  }

  Stream<InterpretationStreamEvent> _parse(Stream<Uint8List> bytes) async* {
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
              throw const InterpretationStreamException(
                'Event received after terminal event',
              );
            }
            final event = _decodeEvent(eventId, dataLines);
            eventId = null;
            dataLines.clear();
            terminalSeen =
                event is InterpretationDoneStreamEvent ||
                event is InterpretationErrorStreamEvent;
            yield event;
            continue;
          }

          if (line.startsWith(':')) continue;
          if (line.startsWith('id:')) {
            eventId = _fieldValue(line, 'id:');
          } else if (line.startsWith('data:')) {
            dataLines.add(_fieldValue(line, 'data:'));
          }
        }
      }
    } on InterpretationStreamException {
      rethrow;
    } on Object {
      throw const InterpretationStreamException('Malformed SSE bytes');
    }

    if (buffer.isNotEmpty || eventId != null || dataLines.isNotEmpty) {
      throw const InterpretationStreamException('Incomplete SSE frame');
    }
    if (!terminalSeen) {
      throw const InterpretationStreamException(
        'Stream ended before terminal event',
      );
    }
  }

  InterpretationStreamEvent _decodeEvent(
    String? rawId,
    List<String> dataLines,
  ) {
    final sequence = int.tryParse(rawId ?? '');
    if (sequence == null || sequence < 0) {
      throw const InterpretationStreamException('Missing event id');
    }
    final decoded = _decodeJson(dataLines);
    if (decoded['sequence'] != sequence) {
      throw const InterpretationStreamException('Invalid event sequence');
    }

    return switch (decoded['kind']) {
      'text_delta' => _textDeltaEvent(decoded, sequence),
      'done' => _doneEvent(decoded, sequence),
      'error' => _errorEvent(decoded, sequence),
      _ => throw const InterpretationStreamException('Unknown event kind'),
    };
  }

  InterpretationTextDeltaStreamEvent _textDeltaEvent(
    Map<String, dynamic> json,
    int sequence,
  ) {
    final content = json['content'];
    if (content is! String) {
      throw const InterpretationStreamException('Invalid text delta');
    }
    return InterpretationTextDeltaStreamEvent(
      sequence: sequence,
      content: content,
    );
  }

  InterpretationDoneStreamEvent _doneEvent(
    Map<String, dynamic> json,
    int sequence,
  ) {
    final payload = json['interpretation'];
    if (payload is! Map<String, dynamic>) {
      throw const InterpretationStreamException('Invalid done event');
    }
    try {
      return InterpretationDoneStreamEvent(
        sequence: sequence,
        interpretation: InterpretationResponse.fromJson(payload).toEntity(),
      );
    } on Object {
      throw const InterpretationStreamException('Invalid interpretation');
    }
  }

  InterpretationErrorStreamEvent _errorEvent(
    Map<String, dynamic> json,
    int sequence,
  ) {
    final code = json['code'];
    if (code is! String || code.isEmpty) {
      throw const InterpretationStreamException('Invalid error event');
    }
    return InterpretationErrorStreamEvent(sequence: sequence, code: code);
  }

  Map<String, dynamic> _decodeJson(List<String> dataLines) {
    try {
      final value = jsonDecode(dataLines.join('\n'));
      if (value is Map<String, dynamic>) return value;
    } on FormatException {
      // Convert all framing/JSON failures into the typed stream error below.
    }
    throw const InterpretationStreamException('Malformed event JSON');
  }

  String _fieldValue(String line, String field) {
    final value = line.substring(field.length);
    return value.startsWith(' ') ? value.substring(1) : value;
  }
}
