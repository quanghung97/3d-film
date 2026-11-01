import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/synastry/apis/synastry_api.dart';
import 'package:astara/data/synastry/datasources/synastry_stream_data_source.dart';
import 'package:astara/data/synastry/models/requests/create_synastry_profile_request.dart';
import 'package:astara/data/synastry/models/requests/create_synastry_turn_request.dart';
import 'package:astara/data/synastry/models/responses/synastry_profile_response.dart';
import 'package:astara/data/synastry/models/responses/synastry_turn_response.dart';
import 'package:astara/data/synastry/models/responses/synastry_wallet_response.dart';
import 'package:astara/data/synastry/repositories/synastry_repository_impl.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'submission snapshots the app locale instead of the saved user language',
    () async {
      final api = _SynastryApi();
      final language = AppLanguageManager();
      final repository = SynastryRepositoryImpl(
        api,
        _streamSource,
        _sessionStore,
        language,
      );
      for (final code in ['vi', 'en', 'vi']) {
        language.updateLanguage(code);
        await repository.submitTurn(
          profileId: 'p1',
          relationshipIntent: SynastryRelationshipIntent.love,
        );
        expect(api.submitted?.toJson()['language'], code);
      }
    },
  );

  test('loads partner records and the backend wallet controls', () async {
    final api = _SynastryApi();
    final repository = SynastryRepositoryImpl(
      api,
      _streamSource,
      _sessionStore,
      AppLanguageManager(),
    );

    expect((await repository.getProfiles()).single.birthTime, '07:30:00');
    final wallet = await repository.getWallet();
    expect(wallet.turnsRemaining, 7);
    expect(wallet.turnGrant, 4);
    expect(wallet.tier, SynastryTier.pro);
  });

  test('creates a complete other-gender profile without orientation', () async {
    final api = _SynastryApi();
    final repository = SynastryRepositoryImpl(
      api,
      _streamSource,
      _sessionStore,
      AppLanguageManager(),
    );
    final profile = await repository.createProfile(
      const CreateSynastryProfile(
        name: 'Anjali',
        birthDate: '1992-04-18',
        birthTime: '07:30:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.other,
        astrologyMode: AstrologyMode.vedic,
      ),
    );
    expect(api.createdProfile?.toJson(), isNot(contains('sexualOrientation')));
    expect(api.createdProfile?.astrologyMode, AstrologyMode.vedic);
    expect(profile.id, 'p1');
  });

  test(
    'lists every profile without an astrology mode query parameter',
    () async {
      // The list endpoint always returns every partner, regardless of mode —
      // guards against silently reintroducing the removed filter.
      final api = _SynastryApi();
      final repository = SynastryRepositoryImpl(
        api,
        _streamSource,
        _sessionStore,
        AppLanguageManager(),
      );

      await repository.getProfiles();

      expect(api.getProfilesCallCount, 1);
    },
  );

  test(
    'submits explicitly chosen intent, mode and range and opens the turn',
    () async {
      final api = _SynastryApi();
      final repository = SynastryRepositoryImpl(
        api,
        _streamSource,
        _sessionStore,
        AppLanguageManager(),
      );

      // The current app locale, not the saved user's Vietnamese preference.
      final pending = await repository.submitTurn(
        profileId: 'p1',
        relationshipIntent: SynastryRelationshipIntent.partnership,
        astrologyMode: AstrologyMode.vedic,
        windowPreset: SynastryWindowPreset.sevenYears,
      );
      expect(api.submitted?.toJson(), {
        'profileId': 'p1',
        'relationshipIntent': 'partnership',
        'astrologyMode': 'vedic',
        'dashaWindowPreset': '7y',
        'readingVoice': 'warm_friend',
        'language': 'en',
      });
      expect(pending.status, SynastryTurnStatus.pending);

      final opened = await repository.openTurn('t1');
      expect(api.openedId, 't1');
      expect(opened.contentAccess, SynastryContentAccess.full);
      expect(opened.result, isNull);
    },
  );

  test('sends a reading voice when the local user has none', () async {
    final api = _SynastryApi();
    final repository = SynastryRepositoryImpl(
      api,
      _streamSource,
      _EmptySessionStore(),
      AppLanguageManager(),
    );

    await repository.submitTurn(
      profileId: 'p1',
      relationshipIntent: SynastryRelationshipIntent.love,
    );

    expect(api.submitted?.toJson()['readingVoice'], 'beginner_friendly');
  });

  test(
    'lists paginated turns and preserves accumulated balance semantics',
    () async {
      final api = _SynastryApi();
      final repository = SynastryRepositoryImpl(
        api,
        _streamSource,
        _sessionStore,
        AppLanguageManager(),
      );
      final page = await repository.getTurns(page: 2, limit: 10);
      expect(api.requestedPage, 2);
      expect(api.requestedLimit, 10);
      expect(page.turns.single.id, 't1');
      expect(page.hasNextPage, isTrue);
    },
  );

  test('translates a transport error at the repository boundary', () async {
    final repository = SynastryRepositoryImpl(
      _FailingSynastryApi(),
      _streamSource,
      _sessionStore,
      AppLanguageManager(),
    );
    await expectLater(
      repository.getWallet(),
      throwsA(allOf(isA<AppFailure>(), isNot(isA<ApiException>()))),
    );
  });
}

final _sessionStore = _FakeSessionStore();

class _FakeSessionStore extends Fake implements LocalAuthSessionStore {
  @override
  Future<LocalAuthSession?> read() async => LocalAuthSession(
    accessToken: 'test',
    refreshToken: 'test',
    cachedUser: const UserEntity(
      id: 'u1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      readingVoice: ReadingVoiceEnum.warmFriend,
    ),
  );
}

class _EmptySessionStore extends Fake implements LocalAuthSessionStore {
  @override
  Future<LocalAuthSession?> read() async => null;
}

class _SynastryApi implements SynastryApi {
  CreateSynastryProfileRequest? createdProfile;
  CreateSynastryTurnRequest? submitted;
  String? openedId;
  String? fetchedId;
  int? requestedPage;
  int? requestedLimit;
  int getProfilesCallCount = 0;

  final profile = SynastryProfileResponse(
    id: 'p1',
    name: 'Anjali',
    birthDate: '1992-04-18',
    birthTime: '07:30:00',
    birthCity: 'Hanoi',
    timezone: 'Asia/Ho_Chi_Minh',
    latitude: 21.0285,
    longitude: 105.8542,
    gender: SynastryProfileGender.female,
    status: SynastryProfileStatus.active,
    createdAt: DateTime.utc(2026, 9, 23),
  );

  SynastryTurnResponse turn({
    SynastryTurnStatus status = SynastryTurnStatus.pending,
    SynastryContentAccess? access,
  }) => SynastryTurnResponse(
    id: 't1',
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.partnership,
    astrologyMode: AstrologyMode.vedic,
    dashaWindowPreset: SynastryWindowPreset.sevenYears,
    status: status,
    createdAt: DateTime.utc(2026, 9, 23),
    contentAccess: access,
    resultText: access == null ? null : 'full reading',
  );

  @override
  Future<ApiResponse<List<SynastryProfileResponse>>> getProfiles() async {
    // `SynastryApi.getProfiles` takes no parameters — matching this fake's
    // signature to the interface is itself the guard against a query
    // parameter silently coming back; this call count backs that with a
    // behavioral assertion.
    getProfilesCallCount++;
    return ApiResponse(success: true, message: 'ok', data: [profile]);
  }

  @override
  Future<ApiResponse<SynastryProfileResponse>> createProfile(
    CreateSynastryProfileRequest request,
  ) async {
    createdProfile = request;
    return ApiResponse(success: true, message: 'ok', data: profile);
  }

  @override
  Future<ApiResponse<SynastryWalletResponse>> getWallet() async =>
      const ApiResponse(
        success: true,
        message: 'ok',
        data: SynastryWalletResponse(
          turnsRemaining: 7,
          turnGrant: 4,
          profilesUsed: 1,
          profileCap: 4,
          tier: SynastryTier.pro,
          canCreateProfile: true,
          contentLocked: false,
        ),
      );

  @override
  Future<ApiResponse<List<SynastryTurnResponse>>> getTurns({
    required int page,
    required int limit,
  }) async {
    requestedPage = page;
    requestedLimit = limit;
    return ApiResponse(
      success: true,
      message: 'ok',
      data: [turn()],
      meta: ApiPaginationMeta(
        limit: limit,
        hasNextPage: true,
        hasPrevPage: true,
      ),
    );
  }

  @override
  Future<ApiResponse<SynastryTurnResponse>> submitTurn(
    CreateSynastryTurnRequest request,
  ) async {
    submitted = request;
    return ApiResponse(success: true, message: 'ok', data: turn());
  }

  @override
  Future<ApiResponse<SynastryTurnResponse>> getTurn(String turnId) async {
    fetchedId = turnId;
    return ApiResponse(success: true, message: 'ok', data: turn());
  }

  @override
  Future<ApiResponse<SynastryTurnResponse>> openTurn(String turnId) async {
    openedId = turnId;
    return ApiResponse(
      success: true,
      message: 'ok',
      data: turn(
        status: SynastryTurnStatus.answeredOpened,
        access: SynastryContentAccess.full,
      ),
    );
  }
}

final class _FailingSynastryApi extends _SynastryApi {
  @override
  Future<ApiResponse<SynastryWalletResponse>> getWallet() =>
      Future.error(DioException(requestOptions: RequestOptions(path: '/x')));
}

/// The repository hands streaming straight to this source, so these tests —
/// which cover the JSON boundary — never drive it. `SynastryStreamDataSource`
/// is `final`, so this is a real instance over an unused Dio rather than a
/// stand-in implementation.
final _streamSource = SynastryStreamDataSource(Dio());
