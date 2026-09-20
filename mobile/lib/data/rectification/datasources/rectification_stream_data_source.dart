import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/rectification/models/requests/rectify_turn_request.dart';
import 'package:lifelight/data/rectification/models/responses/proposed_time_response.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:uuid/uuid.dart';

/// Streams one rectification turn over `POST /rectification/sessions`
/// (`@SkipApiEnvelope`, SSE), the one endpoint the backend reuses for both
/// the first turn and every follow-up answer.
///
/// Forks `ConversationStreamDataSource`'s incremental UTF-8 SSE parse with
/// deliberate differences: no `id:`/`event:` lines (frames are bare
/// `data: {json}\n\n`), a 15s heartbeat comment (`: heartbeat\n\n`) instead
/// of `Last-Event-ID` replay, and **no terminal sentinel** — the stream
/// simply ends when the turn is done, so (unlike the Conversation source)
/// EOF is normal completion, not a transport failure.
///
/// `receiveTimeout` is coupled to the backend's 15s heartbeat interval: 60s
/// leaves margin for a couple of dropped beats. If the backend ever
/// lengthens the heartbeat interval, this timeout must move with it.
@injectable
final class RectificationStreamDataSource {
  RectificationStreamDataSource(@Named(DioScope.main) this._dio);

  static const _sessionHeader = 'x-rectification-session-id';

  final Dio _dio;

  /// Opens one cold stream for [request] and cancels its HTTP request when
  /// disposed. When [request] addresses an existing session (a follow-up
  /// answer), the response's [_sessionHeader] is asserted to match
  /// [request.sessionId] — the SSE `session_started` frame's `sessionId` is
  /// the *engine's* id and is never usable for this, hence dropped below.
  Stream<RectificationTurnEvent> streamTurn(RectifyTurnRequest request) async* {
    final cancelToken = CancelToken();
    try {
      final response = await _dio.post<ResponseBody>(
        '/rectification/sessions',
        data: request.toJson(),
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 60),
          // Mandatory: with `ResponseType.stream`, Dio's default validator
          // throws with an unread `ResponseBody` as `response.data`, so
          // `ApiException`'s error-body parsing sees a non-Map and drops
          // the backend error code. Since a null code still forces a
          // logout, an unvalidated 401 here could spuriously sign the user
          // out. Handling status ourselves keeps the real code (e.g.
          // `QUOTA-001`) intact.
          validateStatus: (_) => true,
          headers: {Headers.acceptHeader: 'text/event-stream'},
        ),
      );

      final body = response.data;
      if (body == null) {
        throw ApiException.customError(
          errorMessage: 'Missing rectification stream body',
        );
      }

      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        final envelope = await _decodeErrorEnvelope(body.stream);
        // `fromResponse` models the enveloped `success: false` path, which
        // carries no transport status — but `QUOTA-001` is returned both as
        // 429 (tier blocked outright) and 402 (allowance exhausted), and only
        // the status separates them, so it is carried over explicitly.
        throw ApiException.fromResponse(envelope).copyWith(errorCode: status);
      }

      final sessionId = response.headers.value(_sessionHeader);
      if (sessionId == null || sessionId.isEmpty) {
        throw ApiException.customError(
          errorMessage: 'Missing rectification session header',
        );
      }
      if (request.sessionId != null && sessionId != request.sessionId) {
        throw ApiException.customError(
          errorMessage: 'Rectification session id mismatch',
        );
      }
      yield RectificationSessionStartedTurnEvent(sessionId);

      yield* _parse(body.stream);
    } finally {
      if (!cancelToken.isCancelled) cancelToken.cancel();
    }
  }

  Future<ApiResponse<dynamic>> _decodeErrorEnvelope(
    Stream<Uint8List> bytes,
  ) async {
    final payload = await utf8.decoder.bind(bytes).join();
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return ApiResponse<dynamic>.fromJson(decoded, (value) => value);
      }
    } on FormatException {
      // Falls through to the generic envelope below.
    }
    return const ApiResponse<dynamic>(
      success: false,
      message: 'Rectification request failed',
    );
  }

  Stream<RectificationTurnEvent> _parse(Stream<Uint8List> bytes) async* {
    var buffer = '';
    final dataLines = <String>[];
    final resultsThisTurn = <ProposedTime>[];

    String? pendingMessageId;
    DateTime? pendingCreatedAt;
    final pendingContent = StringBuffer();
    var pendingFlushed = false;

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
            if (dataLines.isEmpty) continue;
            final frame = _decodeFrame(dataLines);
            dataLines.clear();

            switch (frame['kind']) {
              case 'text_delta':
                // Every SDK `ChatEvent` frame is `{kind, event: {...}}`
                // (`public-vedic-sdk`'s `types.d.ts`); the payload always
                // lives under the nested `event` key, never flattened onto
                // the frame itself.
                final textDeltaEvent = frame['event'];
                final content = textDeltaEvent is Map<String, dynamic>
                    ? textDeltaEvent['content']
                    : null;
                if (content is! String) {
                  throw ApiException.customError(
                    errorMessage: 'Invalid rectification text delta',
                  );
                }
                pendingMessageId ??= const Uuid().v4();
                pendingCreatedAt ??= DateTime.now();
                pendingContent.write(content);
                pendingFlushed = false;
                yield RectificationMessageTurnEvent(
                  RectificationMessage(
                    id: pendingMessageId,
                    content: pendingContent.toString(),
                    author: RectificationMessageAuthor.assistant,
                    createdAt: pendingCreatedAt,
                    isStreaming: true,
                  ),
                );
              case 'result':
                if (!pendingFlushed && pendingMessageId != null) {
                  yield RectificationMessageTurnEvent(
                    RectificationMessage(
                      id: pendingMessageId,
                      content: pendingContent.toString(),
                      author: RectificationMessageAuthor.assistant,
                      createdAt: pendingCreatedAt!,
                    ),
                  );
                  pendingFlushed = true;
                }
                final event = frame['event'];
                if (event is! Map<String, dynamic>) {
                  throw ApiException.customError(
                    errorMessage: 'Invalid rectification result frame',
                  );
                }
                final proposedTimeJson = {
                  ...event,
                  'id': frame['proposedTimeId'],
                };
                final proposedTime = ProposedTimeResponse.fromJson(
                  proposedTimeJson,
                ).toEntity();
                resultsThisTurn.add(proposedTime);
                yield RectificationProposedTimesTurnEvent(
                  List.unmodifiable(resultsThisTurn),
                );
              case 'error':
                // Backend `SYNTHETIC_INTERNAL_ERROR_EVENT`/
                // `SYNTHETIC_MODEL_UNAVAILABLE_EVENT`
                // (`rectification.constants.ts`) emit
                // `{kind:'error', event:{code, message}}`. `event.code` is
                // the SDK's own `ChatErrorCode` (`INTERNAL`/
                // `MODEL_UNAVAILABLE`) — intentionally dropped, never fed
                // into `ApiError.code`. The app error code we branch UI on
                // (`AI-001`/`SRV-001`, matching `AppErrorCodeConstants`) is
                // carried in `event.message` instead.
                final errorEvent = frame['event'];
                final appErrorCode = errorEvent is Map<String, dynamic>
                    ? errorEvent['message']
                    : null;
                throw ApiException.fromResponse(
                  ApiResponse<dynamic>(
                    success: false,
                    message: '',
                    error: ApiError(
                      code: appErrorCode is String ? appErrorCode : '',
                    ),
                  ),
                );
              case 'session_started':
              case 'status':
              case 'reasoning_delta':
                // Dropped: no union variant, no Figma surface — see the
                // class doc for why `session_started`'s id specifically
                // must never be used as ours.
                break;
              default:
                // Ignore unknown kinds so a backend adding a frame kind
                // does not break the app.
                break;
            }
            continue;
          }

          if (line.startsWith(':')) continue; // heartbeat/comment
          if (line.startsWith('data:')) {
            dataLines.add(_fieldValue(line));
          }
        }
      }
    } on ApiException {
      rethrow;
    } on Object {
      throw ApiException.customError(
        errorMessage: 'Malformed rectification SSE bytes',
      );
    }

    if (buffer.isNotEmpty || dataLines.isNotEmpty) {
      throw ApiException.customError(
        errorMessage: 'Incomplete rectification SSE frame',
      );
    }

    // No terminal sentinel exists for this stream — a clean EOF is normal
    // completion. Flush any still-open assistant message as final.
    if (!pendingFlushed && pendingMessageId != null) {
      yield RectificationMessageTurnEvent(
        RectificationMessage(
          id: pendingMessageId,
          content: pendingContent.toString(),
          author: RectificationMessageAuthor.assistant,
          createdAt: pendingCreatedAt!,
        ),
      );
    }
  }

  Map<String, dynamic> _decodeFrame(List<String> dataLines) {
    try {
      final decoded = jsonDecode(dataLines.join('\n'));
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Falls through to the generic error below.
    }
    throw ApiException.customError(
      errorMessage: 'Malformed rectification SSE frame JSON',
    );
  }

  String _fieldValue(String line) {
    var value = line.substring('data:'.length);
    if (value.startsWith(' ')) value = value.substring(1);
    return value;
  }
}
