import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:astara/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/conversation/entities/conversation_language.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('parses text deltas and terminal interpretation frames', () async {
    final adapter = _StreamAdapter(
      Stream.fromIterable([
        Uint8List.fromList(
          utf8.encode(
            ': connected\n\n'
            'id: 1\ndata: {"sequence":1,"kind":"text_delta","content":"first"}\n\n',
          ),
        ),
        Uint8List.fromList(
          utf8.encode(
            'id: 2\ndata: {"sequence":2,"kind":"done","interpretation":{'
            '"domain":"summary","timeScope":"all_time","scopeDate":"2026-09-22",'
            '"mode":"western","interpretationStyle":"beginner_friendly",'
            '"interpretationLength":"brief","content":"first","generatedAt":"2026-09-22T08:00:00Z"}}\n\n',
          ),
        ),
      ]),
    );
    final source = InterpretationStreamDataSource(_dio(adapter));

    final events = await source.streamInterpretation(_request()).toList();

    expect(events, hasLength(2));
    expect(
      (events.first as InterpretationTextDeltaStreamEvent).content,
      'first',
    );
    expect(events.last, isA<InterpretationDoneStreamEvent>());
    expect(adapter.request?.queryParameters, {
      'domain': 'summary',
      'personaId': 'digital-soulmate',
      'mode': 'western',
      'language': 'vi',
    });
    expect(adapter.request?.headers['Accept'], 'text/event-stream');
  });

  test(
    'uses a timeout with margin over the backend heartbeat interval',
    () async {
      final adapter = _StreamAdapter(
        Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'id: 1\ndata: {"sequence":1,"kind":"error","code":"AI-001"}\n\n',
            ),
          ),
        ),
      );

      await InterpretationStreamDataSource(
        _dio(adapter),
      ).streamInterpretation(_request()).toList();

      expect(adapter.request?.receiveTimeout, const Duration(seconds: 60));
    },
  );

  test(
    'classifies byte-stream transport failures separately from malformed UTF-8',
    () async {
      final source = InterpretationStreamDataSource(
        _dio(
          _StreamAdapter(
            Stream<Uint8List>.error(
              DioException(
                requestOptions: RequestOptions(path: '/interpretations/stream'),
                type: DioExceptionType.receiveTimeout,
              ),
            ),
          ),
        ),
      );

      await expectLater(
        source.streamInterpretation(_request()).toList(),
        throwsA(
          isA<AppFailure>().having(
            (error) => error.reason,
            'reason',
            AppFailureReason.timeout,
          ),
        ),
      );
    },
  );

  test('treats EOF without a terminal event as a typed stream failure', () async {
    final source = InterpretationStreamDataSource(
      _dio(
        _StreamAdapter(
          Stream.value(
            Uint8List.fromList(
              utf8.encode(
                'id: 1\ndata: {"sequence":1,"kind":"text_delta","content":"partial"}\n\n',
              ),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      source.streamInterpretation(_request()).toList(),
      throwsA(isA<InterpretationStreamException>()),
    );
  });

  test('cancelling the consumer cancels the underlying byte stream', () async {
    final controller = StreamController<Uint8List>();
    var cancelled = false;
    controller.onCancel = () {
      cancelled = true;
    };
    final source = InterpretationStreamDataSource(
      _dio(_StreamAdapter(controller.stream)),
    );

    final subscription = source.streamInterpretation(_request()).listen((_) {});
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    await controller.close();

    expect(cancelled, isTrue);
  });
}

InterpretationDeepDiveRequest _request() =>
    InterpretationDeepDiveRequest.fromUser(
      InterpretationDomain.summary,
      language: ConversationLanguage.vi,
      userEntity: const UserEntity(
        mode: AstrologyMode.western,
        id: '',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      ),
    );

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
