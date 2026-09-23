import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/rectification/apis/rectification_api.dart';
import 'package:lifelight/data/rectification/datasources/rectification_stream_data_source.dart';
import 'package:lifelight/data/rectification/models/requests/select_proposed_time_request.dart';
import 'package:lifelight/data/rectification/models/responses/rectification_mutation_response.dart';
import 'package:lifelight/data/rectification/models/responses/recommended_rectification_response.dart';
import 'package:lifelight/data/rectification/models/responses/rectification_session_response.dart';
import 'package:lifelight/data/rectification/repositories/rectification_repository_impl.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';

void main() {
  group('RectificationRepositoryImpl', () {
    test(
      'apply POSTs then re-fetches the sessions list and returns the '
      'head, since the backend ack is a narrow ack, not a full session',
      () async {
        final api = _FakeApi();
        api.sessions = [_sessionJson(id: 'rect-session-1', status: 'applied')];
        final repository = RectificationRepositoryImpl(
          api,
          RectificationStreamDataSource(Dio()),
          LocalAuthSessionStore(_MemorySecureStore()),
        );

        final session = await repository.apply(
          sessionId: 'rect-session-1',
          proposedTimeId: 'proposal-1',
        );

        expect(api.applyCalls, [('rect-session-1', 'proposal-1')]);
        expect(session.id, 'rect-session-1');
        expect(session.status, RectificationStatus.applied);
      },
    );

    test('swap POSTs then re-fetches, mirroring apply', () async {
      final api = _FakeApi();
      api.sessions = [_sessionJson(id: 'rect-session-1', status: 'applied')];
      final repository = RectificationRepositoryImpl(
        api,
        RectificationStreamDataSource(Dio()),
        LocalAuthSessionStore(_MemorySecureStore()),
      );

      final session = await repository.swap(
        sessionId: 'rect-session-1',
        proposedTimeId: 'proposal-2',
      );

      expect(api.swapCalls, [('rect-session-1', 'proposal-2')]);
      expect(session.id, 'rect-session-1');
    });

    test('loadCurrentSession returns the head of a non-empty list', () async {
      final api = _FakeApi();
      api.sessions = [
        _sessionJson(id: 'rect-session-newest', status: 'collecting'),
        _sessionJson(id: 'rect-session-older', status: 'applied'),
      ];
      final repository = RectificationRepositoryImpl(
        api,
        RectificationStreamDataSource(Dio()),
        LocalAuthSessionStore(_MemorySecureStore()),
      );

      final session = await repository.loadCurrentSession();

      expect(session?.id, 'rect-session-newest');
    });

    test('loadCurrentSession returns null for an empty list', () async {
      final api = _FakeApi()..sessions = [];
      final repository = RectificationRepositoryImpl(
        api,
        RectificationStreamDataSource(Dio()),
        LocalAuthSessionStore(_MemorySecureStore()),
      );

      final session = await repository.loadCurrentSession();

      expect(session, isNull);
    });

    test('loadRecommendation maps the wire body onto the entity, including '
        'the YYYY-MM-DD reset date as device-local midnight', () async {
      final api = _FakeApi()
        ..recommended = {
          'tier': 'pro',
          'quotaRemaining': 0,
          'quotaLimit': 1,
          'hasAnySession': true,
          'isWithinFreeSwapWindow': true,
          'proResetIn': '2026-10-01',
          'appliedSessionId': 'rect-session-1',
          'freeSwapUntil': '2026-09-22',
          'proposedTimes': <Map<String, dynamic>>[],
        };
      final repository = RectificationRepositoryImpl(
        api,
        RectificationStreamDataSource(Dio()),
        LocalAuthSessionStore(_MemorySecureStore()),
      );

      final recommendation = await repository.loadRecommendation();

      expect(recommendation.plan, PaymentPlan.pro);
      expect(recommendation.quotaRemaining, 0);
      expect(recommendation.quotaLimit, 1);
      expect(recommendation.hasAnySession, isTrue);
      expect(recommendation.isWithinFreeSwapWindow, isTrue);
      expect(recommendation.appliedSessionId, 'rect-session-1');
      expect(recommendation.proResetIn, DateTime(2026, 10));
      expect(
        recommendation.freeSwapUntil,
        DateTime(2026, 9, 22, 23, 59, 59, 999),
      );
    });

    test('loadRecommendation keeps a null reset date null, so a plan that '
        'never refills is not rendered as a date', () async {
      final api = _FakeApi()
        ..recommended = {
          'tier': 'free',
          'quotaRemaining': 0,
          'quotaLimit': 0,
          'hasAnySession': true,
          'isWithinFreeSwapWindow': false,
          'proResetIn': null,
          'appliedSessionId': null,
          'freeSwapUntil': null,
          'proposedTimes': <Map<String, dynamic>>[],
        };
      final repository = RectificationRepositoryImpl(
        api,
        RectificationStreamDataSource(Dio()),
        LocalAuthSessionStore(_MemorySecureStore()),
      );

      final recommendation = await repository.loadRecommendation();

      expect(recommendation.plan, PaymentPlan.free);
      expect(recommendation.proResetIn, isNull);
      expect(recommendation.appliedSessionId, isNull);
    });

    test(
      'apply surfaces a repository failure through ApiException.error',
      () async {
        final api = _FakeApi()..applyShouldFail = true;
        final repository = RectificationRepositoryImpl(
          api,
          RectificationStreamDataSource(Dio()),
          LocalAuthSessionStore(_MemorySecureStore()),
        );

        await expectLater(
          repository.apply(sessionId: 'rect-session-1', proposedTimeId: 'p1'),
          throwsA(isA<ApiException>()),
        );
      },
    );

    test('startSession includes birth_latitude/birth_longitude only when '
        'both are cached, never a lone coordinate', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final sessionStore = LocalAuthSessionStore(_MemorySecureStore());
      await sessionStore.save(_authSession(latitude: 10.5, longitude: 106.6));
      final repository = RectificationRepositoryImpl(
        _FakeApi(),
        RectificationStreamDataSource(dio),
        sessionStore,
      );

      await repository
          .startSession(knownTime: '14:00')
          .toList()
          .catchError((_) => <RectificationTurnEvent>[]);

      expect(adapter.requestBody, {
        'knownTime': '14:00',
        'birth_latitude': 10.5,
        'birth_longitude': 106.6,
      });
    });

    test(
      'startSession omits both coordinates when only one is cached',
      () async {
        final adapter = _RecordingAdapter();
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter;
        final sessionStore = LocalAuthSessionStore(_MemorySecureStore());
        await sessionStore.save(_authSession(latitude: 10.5));
        final repository = RectificationRepositoryImpl(
          _FakeApi(),
          RectificationStreamDataSource(dio),
          sessionStore,
        );

        await repository
            .startSession(knownTime: '14:00')
            .toList()
            .catchError((_) => <RectificationTurnEvent>[]);

        expect(adapter.requestBody, {'knownTime': '14:00'});
      },
    );

    test('sendAnswer never sends coordinates on a follow-up turn', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final sessionStore = LocalAuthSessionStore(_MemorySecureStore());
      await sessionStore.save(_authSession(latitude: 10.5, longitude: 106.6));
      final repository = RectificationRepositoryImpl(
        _FakeApi(),
        RectificationStreamDataSource(dio),
        sessionStore,
      );

      await repository
          .sendAnswer(sessionId: 'rect-session-1', message: 'Mùa hè')
          .toList()
          .catchError((_) => <RectificationTurnEvent>[]);

      expect(adapter.requestBody, {
        'sessionId': 'rect-session-1',
        'message': 'Mùa hè',
      });
    });
  });
}

Map<String, dynamic> _sessionJson({
  required String id,
  required String status,
}) => {
  'id': id,
  'status': status,
  'isFirst': true,
  'timeRangeLimit': {'start': '10:00', 'end': '14:00'},
  'questionCount': 0,
  'proposedTimes': <Object?>[],
  'events': <Object?>[],
};

AuthSessionEntity _authSession({double? latitude, double? longitude}) {
  return AuthSessionEntity(
    accessToken: 'access-token',
    refreshToken: 'refresh-token',
    user: UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: false,
      language: 'vi',
      birthLatitude: latitude,
      birthLongitude: longitude,
    ),
    isNewUser: false,
    hasCompletedOnboarding: false,
    language: 'vi',
    entitlement: const EntitlementEntity(
      plan: PaymentPlan.free,
      preferredInterpretationStyle: ReadingVoiceEnum.beginnerFriendly,
      preferredInterpretationLength: ReadingDepthEnum.brief,
      ahaConsumed: false,
    ),
  );
}

final class _MemorySecureStore implements SecureStore {
  final Map<String, String> values = {};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

/// Records the request body sent by `RectificationStreamDataSource`,
/// responding with an immediately-ending (empty) SSE body — the repository
/// tests here only assert on the outgoing request, not the stream contents.
final class _RecordingAdapter implements HttpClientAdapter {
  Object? requestBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      final bytes = await requestStream.fold<BytesBuilder>(
        BytesBuilder(copy: false),
        (builder, chunk) => builder..add(chunk),
      );
      requestBody = jsonDecode(utf8.decode(bytes.takeBytes()));
    }
    return ResponseBody(
      const Stream.empty(),
      200,
      headers: {
        Headers.contentTypeHeader: ['text/event-stream'],
        'x-rectification-session-id': ['rect-session-1'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _FakeApi implements RectificationApi {
  List<Map<String, dynamic>> sessions = [];
  bool applyShouldFail = false;
  final List<(String, String)> applyCalls = [];
  final List<(String, String)> swapCalls = [];

  /// Raw `GET /rectification/recommended` body, decoded through the real
  /// response model so parsing and mapping are exercised, not stubbed.
  Map<String, dynamic> recommended = const {
    'tier': 'pro',
    'quotaRemaining': 1,
    'quotaLimit': 1,
    'hasAnySession': true,
    'isWithinFreeSwapWindow': false,
    'proResetIn': '2026-10-01',
    'appliedSessionId': null,
    'freeSwapUntil': null,
    'proposedTimes': <Map<String, dynamic>>[],
  };

  @override
  Future<ApiResponse<RecommendedRectificationResponse>>
  getRecommended() async => ApiResponse(
    success: true,
    message: 'OK',
    data: RecommendedRectificationResponse.fromJson(recommended),
  );

  @override
  Future<ApiResponse<List<RectificationSessionResponse>>> getSessions() async {
    return ApiResponse(
      success: true,
      message: 'OK',
      data: sessions.map(RectificationSessionResponse.fromJson).toList(),
    );
  }

  @override
  Future<ApiResponse<RectificationMutationResponse>> apply(
    String sessionId,
    SelectProposedTimeRequest request,
  ) async {
    if (applyShouldFail) {
      return const ApiResponse(
        success: false,
        message: 'Session is not Proposed',
        error: ApiError(code: 'RES-002'),
      );
    }
    applyCalls.add((sessionId, request.selectedTimeId));
    return ApiResponse(
      success: true,
      message: 'OK',
      data: RectificationMutationResponse(
        sessionId: sessionId,
        status: RectificationStatus.applied,
      ),
    );
  }

  @override
  Future<ApiResponse<RectificationMutationResponse>> swap(
    String sessionId,
    SelectProposedTimeRequest request,
  ) async {
    swapCalls.add((sessionId, request.selectedTimeId));
    return ApiResponse(
      success: true,
      message: 'OK',
      data: RectificationMutationResponse(
        sessionId: sessionId,
        status: RectificationStatus.applied,
      ),
    );
  }
}
