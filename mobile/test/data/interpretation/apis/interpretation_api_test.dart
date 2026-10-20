import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/interpretation/apis/interpretation_api.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('sends the backend interpretation query shape', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': {
          'domain': 'career',
          'timeScope': 'all_time',
          'scopeDate': '2026-09-22',
          'mode': 'vedic',
          'interpretationStyle': 'beginner_friendly',
          'interpretationLength': 'brief',
          'content': 'Career reading',
          'generatedAt': '2026-09-22T08:00:00.000Z',
        },
      },
    );
    final api = InterpretationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getInterpretation(
      InterpretationDeepDiveRequest.fromUser(
        InterpretationDomain.career,
        language: ConversationLanguage.en,
        userEntity: const UserEntity(
          readingVoice: ReadingVoiceEnum.beginnerFriendly,
          readingLength: ReadingDepthEnum.brief,
          id: '',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
        ),
      ),
    );

    expect(adapter.queryParameters, {
      'domain': 'career',
      'personaId': 'beginner-friendly',
      'language': 'en',
    });
    expect(response.data?.content, 'Career reading');
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody});

  final Object responseBody;
  Map<String, dynamic>? queryParameters;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    queryParameters = options.queryParameters.cast<String, dynamic>();
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
