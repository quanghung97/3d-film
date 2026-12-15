import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/data/core/failures/api_exception_failure_mapping.dart';
import 'package:astara/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:astara/data/interpretation/models/responses/interpretation_response.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';

/// Typed parser and Dio source for one Life Map interpretation SSE stream.
///
/// Responsibilities:
/// - Opens one authenticated SSE request.
/// - Parses SSE frames.
/// - Validates the event contract.
/// - Maps payloads into typed domain events.
/// - Cancels the HTTP request when the stream is disposed.
///
/// Retry, reconciliation, deduplication, and lifecycle policies belong to
/// the repository/BLoC layer, not this data source.
@injectable
final class InterpretationStreamDataSource {
  InterpretationStreamDataSource(@Named(DioScope.main) this._dio);

  final Dio _dio;

  /// Opens a cold SSE stream.
  ///
  /// Each subscription creates one HTTP request. Cancelling the subscription
  /// cancels only that request.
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
          receiveTimeout: const Duration(seconds: 60),
          headers: {Headers.acceptHeader: 'text/event-stream'},
        ),
      );

      final body = response.data;

      if (body == null) {
        throw const InterpretationStreamException('Missing stream body');
      }

      yield* _parse(body.stream)
          .map((event) {
            if (_isTerminal(event)) cancelToken.cancel();
            return event;
          })
          .handleError(
            (Object error, StackTrace stackTrace) =>
                _throwTransportFailure(error as DioException, stackTrace),
            test: (error) => error is DioException,
          );
    } on DioException catch (error, stackTrace) {
      _throwTransportFailure(error, stackTrace);
    } finally {
      if (!cancelToken.isCancelled) {
        cancelToken.cancel();
      }
    }
  }

  Never _throwTransportFailure(DioException error, StackTrace stackTrace) =>
      Error.throwWithStackTrace(
        ApiException.error(error, stackTrace).toAppFailure(),
        stackTrace,
      );

  Stream<InterpretationStreamEvent> _parse(Stream<Uint8List> bytes) async* {
    final buffer = StringBuffer();
    String? eventId;
    final dataLines = <String>[];

    try {
      await for (final chunk in utf8.decoder.bind(bytes)) {
        buffer.write(chunk);

        final content = buffer.toString();
        var consumedLength = 0;

        while (true) {
          final newlineIndex = content.indexOf('\n', consumedLength);

          if (newlineIndex < 0) {
            break;
          }

          var line = content.substring(consumedLength, newlineIndex);

          consumedLength = newlineIndex + 1;

          // Support both LF and CRLF.
          if (line.endsWith('\r')) {
            line = line.substring(0, line.length - 1);
          }

          // A blank line completes the current SSE event.
          if (line.isEmpty) {
            if (dataLines.isEmpty) {
              eventId = null;
              continue;
            }

            final event = _decodeEvent(eventId, dataLines);

            eventId = null;
            dataLines.clear();

            yield event;

            if (_isTerminal(event)) {
              return;
            }

            continue;
          }

          // Ignore SSE comments and heartbeats.
          if (line.startsWith(':')) {
            continue;
          }

          if (line.startsWith('id:')) {
            eventId = _fieldValue(line, 'id:');
            continue;
          }

          if (line.startsWith('data:')) {
            dataLines.add(_fieldValue(line, 'data:'));
          }
        }

        if (consumedLength > 0) {
          final remaining = content.substring(consumedLength);

          buffer
            ..clear()
            ..write(remaining);
        }
      }
    } on InterpretationStreamException {
      rethrow;
    } on FormatException {
      throw const InterpretationStreamException('Malformed SSE bytes');
    }

    if (buffer.isNotEmpty || eventId != null || dataLines.isNotEmpty) {
      throw const InterpretationStreamException('Incomplete SSE frame');
    }

    throw const InterpretationStreamException(
      'Stream ended before terminal event',
    );
  }

  InterpretationStreamEvent _decodeEvent(
    String? rawId,
    List<String> dataLines,
  ) {
    final sequence = int.tryParse(rawId ?? '');

    if (sequence == null || sequence < 0) {
      throw const InterpretationStreamException('Missing event id');
    }

    final json = _decodeJson(dataLines);
    final payloadSequence = json['sequence'];

    if (payloadSequence is! int || payloadSequence != sequence) {
      throw const InterpretationStreamException('Invalid event sequence');
    }

    return switch (json['kind']) {
      'text_delta' => _textDeltaEvent(json, sequence),
      'done' => _doneEvent(json, sequence),
      'error' => _errorEvent(json, sequence),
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
      final interpretation = InterpretationResponse.fromJson(
        payload,
      ).toEntity();

      return InterpretationDoneStreamEvent(
        sequence: sequence,
        interpretation: interpretation,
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
      final decoded = jsonDecode(dataLines.join('\n'));

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Converted into the typed stream exception below.
    }

    throw const InterpretationStreamException('Malformed event JSON');
  }

  bool _isTerminal(InterpretationStreamEvent event) {
    return event is InterpretationDoneStreamEvent ||
        event is InterpretationErrorStreamEvent;
  }

  String _fieldValue(String line, String field) {
    final value = line.substring(field.length);

    if (value.startsWith(' ')) {
      return value.substring(1);
    }

    return value;
  }
}
