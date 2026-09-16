import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/conversation_stream_event.dart';

/// Typed parser and Dio source for one replayable Conversation SSE stream.
@injectable
final class ConversationStreamDataSource {
  /// Creates a stream source over the injected authenticated Dio client.
  ConversationStreamDataSource(@Named(DioScope.main) this._dio);

  static const _maxSafeSequence = 9007199254740991;

  final Dio _dio;

  /// Opens one cold stream and cancels its HTTP request when disposed.
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) async* {
    if (after < 0 || after > _maxSafeSequence) {
      throw const ConversationStreamException('Invalid replay sequence');
    }

    final cancelToken = CancelToken();
    try {
      final response = await _dio.get<ResponseBody>(
        '/messages/$assistantMessageId/events',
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
        throw const ConversationStreamException('Missing stream body');
      }
      yield* _parse(body.stream, assistantMessageId);
    } finally {
      if (!cancelToken.isCancelled) cancelToken.cancel();
    }
  }

  Stream<ConversationStreamEvent> _parse(
    Stream<Uint8List> bytes,
    String assistantMessageId,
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
              throw const ConversationStreamException(
                'Event received after terminal event',
              );
            }
            final event = _decodeEvent(eventId, dataLines, assistantMessageId);
            eventId = null;
            dataLines.clear();
            terminalSeen =
                event is ConversationDoneStreamEvent ||
                event is ConversationErrorStreamEvent;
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
    } on ConversationStreamException {
      rethrow;
    } on Object {
      throw const ConversationStreamException('Malformed SSE bytes');
    }

    if (buffer.isNotEmpty || eventId != null || dataLines.isNotEmpty) {
      throw const ConversationStreamException('Incomplete SSE frame');
    }
    if (!terminalSeen) {
      throw const ConversationStreamException(
        'Stream ended before terminal event',
      );
    }
  }

  ConversationStreamEvent _decodeEvent(
    String? rawId,
    List<String> dataLines,
    String assistantMessageId,
  ) {
    final id = _parseSequence(rawId);
    final decoded = _decodeJson(dataLines);
    final sequence = decoded['sequence'];
    if (sequence is! int ||
        sequence < 0 ||
        sequence > _maxSafeSequence ||
        sequence != id) {
      throw const ConversationStreamException('Invalid event sequence');
    }
    if (decoded['assistantMessageId'] != assistantMessageId) {
      throw const ConversationStreamException('Mismatched assistant message');
    }
    final kind = decoded['kind'];
    if (kind is! String) {
      throw const ConversationStreamException('Missing event kind');
    }

    return switch (kind) {
      'status' => _statusEvent(decoded, sequence, assistantMessageId),
      'text_delta' => _textDeltaEvent(decoded, sequence, assistantMessageId),
      'done' => _doneEvent(decoded, sequence, assistantMessageId),
      'error' => _errorEvent(decoded, sequence, assistantMessageId),
      _ => throw const ConversationStreamException('Unknown event kind'),
    };
  }

  ConversationStatusStreamEvent _statusEvent(
    Map<String, dynamic> json,
    int sequence,
    String assistantMessageId,
  ) {
    final status = switch (json['status']) {
      'queued' => ConversationMessageStatus.queued,
      'generating' => ConversationMessageStatus.generating,
      _ => throw const ConversationStreamException('Invalid status event'),
    };
    return ConversationStatusStreamEvent(
      sequence: sequence,
      assistantMessageId: assistantMessageId,
      status: status,
    );
  }

  ConversationTextDeltaStreamEvent _textDeltaEvent(
    Map<String, dynamic> json,
    int sequence,
    String assistantMessageId,
  ) {
    final content = json['content'];
    if (content is! String) {
      throw const ConversationStreamException('Invalid text delta');
    }
    return ConversationTextDeltaStreamEvent(
      sequence: sequence,
      assistantMessageId: assistantMessageId,
      content: content,
    );
  }

  ConversationDoneStreamEvent _doneEvent(
    Map<String, dynamic> json,
    int sequence,
    String assistantMessageId,
  ) {
    final completedAt = json['completedAt'];
    if (completedAt is! String) {
      throw const ConversationStreamException('Invalid done event');
    }
    try {
      return ConversationDoneStreamEvent(
        sequence: sequence,
        assistantMessageId: assistantMessageId,
        completedAt: DateTime.parse(completedAt).toUtc(),
      );
    } on FormatException {
      throw const ConversationStreamException('Invalid done timestamp');
    }
  }

  ConversationErrorStreamEvent _errorEvent(
    Map<String, dynamic> json,
    int sequence,
    String assistantMessageId,
  ) {
    final code = json['code'];
    final partial = json['partial'];
    final refunded = json['refunded'];
    if (code is! String || partial is! bool || refunded is! bool) {
      throw const ConversationStreamException('Invalid error event');
    }
    return ConversationErrorStreamEvent(
      sequence: sequence,
      assistantMessageId: assistantMessageId,
      code: code,
      partial: partial,
      refunded: refunded,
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
    throw const ConversationStreamException('Malformed event JSON');
  }

  int _parseSequence(String? rawId) {
    final sequence = rawId == null ? null : int.tryParse(rawId);
    if (sequence == null || sequence < 0 || sequence > _maxSafeSequence) {
      throw const ConversationStreamException('Missing event id');
    }
    return sequence;
  }

  String _fieldValue(String line, String field) {
    var value = line.substring(field.length);
    if (value.startsWith(' ')) value = value.substring(1);
    return value;
  }
}

/// Typed parser/transport failure that instructs the BLoC to reconcile.
final class ConversationStreamException implements Exception {
  /// Creates a privacy-safe stream failure without raw frame content.
  const ConversationStreamException(this.reason);

  /// Stable diagnostic category, never message content or raw SSE data.
  final String reason;

  @override
  String toString() => 'ConversationStreamException: $reason';
}
