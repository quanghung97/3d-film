import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/data/auth/auth_session_coordinator.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/data/auth/models/responses/auth_session_response.dart';
import 'package:astara/data/auth/models/responses/auth_user_response.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/onboarding/apis/onboarding_api.dart';
import 'package:astara/data/onboarding/models/requests/birth_time_completion_request.dart';
import 'package:astara/data/onboarding/models/requests/onboarding_checkpoint_request.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/data/onboarding/repositories/onboarding_repository_impl.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';

void main() {
  test(
    'maps an intermediate checkpoint envelope to a canonical user',
    () async {
      final api = _RecordingOnboardingApi();
      final repository = _repository(api);

      final result = await repository.submit(
        _submission(OnboardingCheckpoint.profile),
      );

      expect(api.intermediateRequest?.toJson(), {
        'checkpoint': 'profile',
        'name': 'Linh',
        'gender': 'female',
      });
      expect(
        result.when(
          intermediate: (user) => user.id,
          finalSession: (_, _) => null,
        ),
        'user-1',
      );
    },
  );

  test('keeps intermediate success when its cache update fails', () async {
    final api = _RecordingOnboardingApi();
    final store = _MemorySecureStore()
      ..writeError = StateError('secure storage');
    final repository = OnboardingRepositoryImpl(
      api,
      AuthSessionCoordinator(LocalAuthSessionStore(store)),
    );

    final result = await repository.submit(
      _submission(OnboardingCheckpoint.profile),
    );

    expect(
      result.when(
        intermediate: (user) => user.id,
        finalSession: (_, _) => null,
      ),
      'user-1',
    );
  });

  test('maps consent to the raw final auth session response', () async {
    final api = _RecordingOnboardingApi();
    final repository = _repository(api);

    final result = await repository.submit(
      _submission(OnboardingCheckpoint.consent),
    );

    expect(api.consentRequest?.toJson(), {
      'checkpoint': 'consent',
      'name': 'Linh',
      'gender': 'female',
      'birth_date': '1996-07-17',
      'birth_city': 'Hanoi',
      'timezone': 'Asia/Ho_Chi_Minh',
      'birth_latitude': 21.0285,
      'birth_longitude': 105.8542,
      'birth_time_knowledge': 'known',
      'birth_time': '16:00:00',
      'selected_interest': 'career',
      'reading_voice': 'beginner_friendly',
      'reading_length': 'brief',
      'tos_accepted': true,
      'finance_disclaimer_shown': true,
    });
    expect(api.consentRequest?.toJson(), isNot(contains('sexual_orientation')));
    expect(
      result.when(
        intermediate: (_) => null,
        finalSession: (user, _) => user.id,
      ),
      'user-1',
    );
  });

  test('preserves consent signatures in the final result', () async {
    final api = _RecordingOnboardingApi()
      ..consentSignatures = [
        {
          'id': 'sig-1',
          'kind': 'sun',
          'evidence': {},
          'insight': '## Title\n- long',
          'question': 'Why?',
        },
      ];
    final repository = _repository(api);

    final result = await repository.submit(
      _submission(OnboardingCheckpoint.consent),
    );

    expect(
      result.when(
        intermediate: (_) => null,
        finalSession: (_, signatures) => signatures,
      ),
      const [
        OnboardingSignature(
          id: 'sig-1',
          insight: '## Title\n- long',
          question: 'Why?',
        ),
      ],
    );
  });

  test('contains API failures as a typed AppFailure', () async {
    final api = _RecordingOnboardingApi()..error = StateError('offline');
    final repository = _repository(api);

    await expectLater(
      repository.submit(_submission(OnboardingCheckpoint.birthDate)),
      throwsA(allOf(isA<AppFailure>(), isNot(isA<ApiException>()))),
    );
  });

  test(
    'does not return final consent success when persistence fails',
    () async {
      final api = _RecordingOnboardingApi();
      final store = _MemorySecureStore()
        ..writeError = StateError('secure storage');
      final repository = OnboardingRepositoryImpl(
        api,
        AuthSessionCoordinator(LocalAuthSessionStore(store)),
      );

      await expectLater(
        repository.submit(_submission(OnboardingCheckpoint.consent)),
        throwsA(isA<AppFailure>()),
      );
    },
  );

  test(
    'translates an unsuccessful intermediate envelope to a typed failure',
    () async {
      final api = _RecordingOnboardingApi()
        ..intermediateResponse = const ApiResponse(
          success: false,
          message: 'The checkpoint is invalid',
          error: ApiError(code: 'VAL-001'),
        );
      final repository = _repository(api);

      await expectLater(
        repository.submit(_submission(OnboardingCheckpoint.birthDate)),
        throwsA(
          // The backend's own sentence does not survive the boundary; the
          // reason does, and presentation localizes from that.
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            AppFailureReason.validationFailed,
          ),
        ),
      );
    },
  );

  test(
    'verifies a finished birth time with the complete place group',
    () async {
      final api = _RecordingOnboardingApi();
      final repository = _repository(api);

      final user = await repository.completeBirthTime(
        const BirthTimeCompletion(
          birthTime: '16:00:00',
          birthCity: 'Hanoi',
          timezone: 'Asia/Ho_Chi_Minh',
          birthLatitude: 21.0285,
          birthLongitude: 105.8542,
        ),
      );

      expect(api.birthTimeRequest?.toJson(), {
        'birth_time': '16:00:00',
        'birth_city': 'Hanoi',
        'timezone': 'Asia/Ho_Chi_Minh',
        'birth_latitude': 21.0285,
        'birth_longitude': 105.8542,
      });
      expect(user.id, 'user-1');
    },
  );

  test(
    'omits an incomplete place group from a birth-time completion',
    () async {
      final api = _RecordingOnboardingApi();
      final repository = _repository(api);

      await repository.completeBirthTime(
        const BirthTimeCompletion(birthTime: '06:45:00', birthCity: 'Hanoi'),
      );

      expect(api.birthTimeRequest?.toJson(), {'birth_time': '06:45:00'});
    },
  );

  test(
    'translates a rejected birth-time completion to a typed failure',
    () async {
      final api = _RecordingOnboardingApi()
        ..intermediateResponse = const ApiResponse(
          success: false,
          message: 'Already verified',
          error: ApiError(code: 'RES-002'),
        );
      final repository = _repository(api);

      await expectLater(
        repository.completeBirthTime(
          const BirthTimeCompletion(birthTime: '06:45:00'),
        ),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            AppFailureReason.invalidResourceState,
          ),
        ),
      );
    },
  );

  test(
    'rejects a successful intermediate envelope without canonical user data',
    () async {
      final api = _RecordingOnboardingApi()
        ..intermediateResponse = const ApiResponse(
          success: true,
          message: 'Onboarding checkpoint saved',
        );
      final repository = _repository(api);

      await expectLater(
        repository.submit(_submission(OnboardingCheckpoint.birthDate)),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            AppFailureReason.unknown,
          ),
        ),
      );
    },
  );
}

OnboardingRepositoryImpl _repository(OnboardingApi api) =>
    OnboardingRepositoryImpl(
      api,
      AuthSessionCoordinator(LocalAuthSessionStore(_MemorySecureStore())),
    );

OnboardingCheckpointSubmission _submission(OnboardingCheckpoint checkpoint) {
  return OnboardingCheckpointSubmission(
    checkpoint: checkpoint,
    name: 'Linh',
    gender: Gender.female,
    birthDate: DateTime(1996, 7, 17),
    birthCity: 'Hanoi',
    timezone: 'Asia/Ho_Chi_Minh',
    birthLatitude: 21.0285,
    birthLongitude: 105.8542,
    birthTimeKnowledge: BirthTimeKnowledge.known,
    birthTime: '16:00:00',
    selectedInterest: InterpretationDomain.career,
    readingVoice: ReadingVoiceEnum.beginnerFriendly,
    readingLength: ReadingDepthEnum.brief,
    tosAccepted: true,
    financeDisclaimerShown: true,
  );
}

final class _RecordingOnboardingApi implements OnboardingApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  OnboardingCheckpointRequest? intermediateRequest;
  OnboardingCheckpointRequest? consentRequest;
  ApiResponse<AuthUserResponse>? intermediateResponse;
  Object? error;
  List<Map<String, dynamic>>? consentSignatures;

  @override
  Future<ApiResponse<AuthUserResponse>> submitIntermediate(
    OnboardingCheckpointRequest request,
  ) async {
    intermediateRequest = request;
    if (error != null) throw error!;
    return intermediateResponse ??
        ApiResponse(
          success: true,
          message: 'Onboarding checkpoint saved',
          data: AuthUserResponse.fromJson(_userJson()),
        );
  }

  BirthTimeCompletionRequest? birthTimeRequest;

  @override
  Future<ApiResponse<AuthUserResponse>> completeBirthTime(
    BirthTimeCompletionRequest request,
  ) async {
    birthTimeRequest = request;
    if (error != null) throw error!;
    return intermediateResponse ??
        ApiResponse(
          success: true,
          message: 'Birth time verified',
          data: AuthUserResponse.fromJson(_userJson()),
        );
  }

  @override
  Future<ApiResponse<AuthSessionResponse>> submitConsent(
    OnboardingCheckpointRequest request,
  ) async {
    consentRequest = request;
    if (error != null) throw error!;
    return ApiResponse(
      success: true,
      message: 'Onboarding completed',
      data: AuthSessionResponse.fromJson({
        'access_token': 'final-access-token',
        'refresh_token': 'final-refresh-token',
        'token_type': 'Bearer',
        'expires_in': 3600,
        'user': _userJson(),
        'entitlement': _entitlementJson(),
        if (consentSignatures != null) 'signatures': consentSignatures,
      }),
    );
  }
}

Map<String, dynamic> _userJson() => {
  'user_id': 'user-1',
  'is_new_user': false,
  'has_completed_onboarding': false,
  'language': 'vi',
  'email': 'linh@example.com',
  'name': 'Linh',
  'avatar_url': null,
  'access_mode': null,
  'gender': 'female',
  'is_pro': false,
  'consent_accepted': false,
};

Map<String, dynamic> _entitlementJson() => {
  'plan': 'free',
  'preferred_interpretation_style': 'beginner_friendly',
  'preferred_interpretation_length': 'brief',
  'aha_consumed': false,
};

final class _MemorySecureStore implements SecureStore {
  final values = <String, String>{};
  Object? writeError;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    final error = writeError;
    if (error != null) throw error;
    values[key] = value;
  }
}
