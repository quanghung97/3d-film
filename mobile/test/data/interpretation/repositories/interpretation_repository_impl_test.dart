import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/data/interpretation/apis/interpretation_api.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/data/interpretation/models/responses/interpretation_response.dart';
import 'package:lifelight/data/interpretation/repositories/interpretation_repository_impl.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test(
    'builds a day request and maps the response to the domain entity',
    () async {
      final api = _FakeInterpretationApi();
      final streamDataSource = InterpretationStreamDataSource(Dio());
      final repository = InterpretationRepositoryImpl.withClock(
        api,
        streamDataSource,
        () => DateTime(2026, 9, 22),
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
        'scope': 'day',
        'date': '2026-09-22',
        'personaId': 'beginner-friendly',
      });
      expect(interpretation.domain, InterpretationDomain.health);
      expect(interpretation.content, 'Health reading');
      expect(interpretation.scopeDate, DateTime(2026, 9, 22));
    },
  );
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
        'timeScope': 'day',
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
