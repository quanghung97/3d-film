import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/data/interpretation/apis/interpretation_api.dart';
import 'package:astara/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:astara/data/interpretation/models/responses/interpretation_response.dart';
import 'package:astara/data/interpretation/repositories/interpretation_repository_impl.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'builds an unscoped request and maps the response to the domain entity',
    () async {
      final api = _FakeInterpretationApi();
      final streamDataSource = InterpretationStreamDataSource(Dio());
      final repository = InterpretationRepositoryImpl(
        api,
        streamDataSource,
        AppLanguageManager()..updateLanguage('en'),
      );

      final interpretation = await repository.getDeepDive(
        domain: InterpretationDomain.health,
        user: const UserEntity(
          readingVoice: ReadingVoiceEnum.beginnerFriendly,
          readingLength: ReadingDepthEnum.brief,
          id: '',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: '',
        ),
      );

      expect(api.requests, hasLength(1));
      expect(api.requests.single.toJson(), {
        'domain': 'health',
        'personaId': 'beginner-friendly',
        'language': 'en',
      });
      expect(interpretation.domain, InterpretationDomain.health);
      expect(interpretation.content, 'Health reading');
      expect(interpretation.scopeDate, DateTime(2026, 9, 22));
    },
  );

  for (final streaming in [false, true]) {
    for (final savedLanguage in ['en', 'vi']) {
      test(
        '${streaming ? 'SSE' : 'REST'} follows EN → VI → EN with saved $savedLanguage account language',
        () async {
          final adapter = _LanguageRecordingAdapter();
          final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
            ..httpClientAdapter = adapter;
          addTearDown(() => dio.close(force: true));
          final languageManager = AppLanguageManager()..updateLanguage('en');
          final repository = InterpretationRepositoryImpl(
            InterpretationApi(dio),
            InterpretationStreamDataSource(dio),
            languageManager,
          );
          final user = UserEntity(
            id: 'reader',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: savedLanguage,
            mode: AstrologyMode.western,
            readingVoice: ReadingVoiceEnum.beginnerFriendly,
          );
          final contents = <String>[];

          for (final language in ['en', 'vi', 'en']) {
            languageManager.updateLanguage(language);
            if (streaming) {
              final events = await repository
                  .streamDeepDive(
                    domain: InterpretationDomain.health,
                    user: user,
                  )
                  .toList();
              contents.add(
                (events.single as InterpretationDoneStreamEvent)
                    .interpretation
                    .content,
              );
            } else {
              final interpretation = await repository.getDeepDive(
                domain: InterpretationDomain.health,
                user: user,
              );
              contents.add(interpretation.content);
            }
          }

          expect(
            adapter.requests.map((request) => request.queryParameters).toList(),
            [
              for (final language in ['en', 'vi', 'en'])
                {
                  'domain': 'health',
                  'personaId': 'beginner-friendly',
                  'mode': 'western',
                  'language': language,
                },
            ],
          );
          expect(adapter.requests.map((request) => request.path), [
            for (var index = 0; index < 3; index++)
              streaming ? '/interpretations/stream' : '/interpretations',
          ]);
          expect(contents, [
            'Health reading',
            'Bài đọc sức khỏe',
            'Health reading',
          ]);
          expect(user.language, savedLanguage);
        },
      );
    }
  }
}

final class _LanguageRecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final interpretation = {
      'domain': 'health',
      'timeScope': 'all_time',
      'scopeDate': '2026-09-22',
      'mode': 'western',
      'interpretationStyle': 'beginner_friendly',
      'interpretationLength': 'brief',
      'content': options.queryParameters['language'] == 'vi'
          ? 'Bài đọc sức khỏe'
          : 'Health reading',
      'generatedAt': '2026-09-22T08:00:00.000Z',
    };
    if (options.path.endsWith('/stream')) {
      final event = {
        'sequence': 1,
        'kind': 'done',
        'interpretation': interpretation,
      };
      return ResponseBody.fromString(
        'id: 1\ndata: ${jsonEncode(event)}\n\n',
        200,
        headers: {
          Headers.contentTypeHeader: ['text/event-stream'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'message': 'OK', 'data': interpretation}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _FakeInterpretationApi implements InterpretationApi {
  final requests = <InterpretationDeepDiveRequest>[];

  @override
  Future<ApiResponse<InterpretationResponse>> getInterpretation(
    InterpretationDeepDiveRequest request,
  ) async {
    requests.add(request);
    return ApiResponse<InterpretationResponse>(
      success: true,
      message: 'OK',
      data: InterpretationResponse.fromJson({
        'domain': 'health',
        'timeScope': 'all_time',
        'scopeDate': '2026-09-22',
        'mode': 'vedic',
        'interpretationStyle': 'beginner_friendly',
        'interpretationLength': 'brief',
        'content': 'Health reading',
        'generatedAt': '2026-09-22T08:00:00.000Z',
      }),
    );
  }
}
