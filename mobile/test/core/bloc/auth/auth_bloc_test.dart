import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

void main() {
  test(
    'keeps AuthOnboardingRequired when an intermediate snapshot arrives',
    () async {
      final bloc = _bloc();
      const updatedUser = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: false,
        language: 'vi',
        name: 'Linh',
      );

      bloc.add(const AuthEvent.onboardingSnapshotUpdated(updatedUser));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, const AuthState.onboardingRequired(updatedUser));
      await bloc.close();
    },
  );

  test(
    'marks an incomplete restored session as a cold-start session',
    () async {
      const user = UserEntity(
        id: 'user-1',
        isNewUser: true,
        hasCompletedOnboarding: false,
        language: 'vi',
      );
      final bloc = _bloc(
        store: _RestoredSessionStore(user),
        userRepository: _StartupUserRepository(user),
      );

      bloc.add(const AuthEvent.startupRequested());
      await bloc.stream.firstWhere((state) => state is AuthOnboardingRequired);

      expect((bloc.state as AuthOnboardingRequired).isColdStartSession, isTrue);
      await Future<void>.delayed(Duration.zero);
      await bloc.close();
    },
  );

  test(
    'does not mark an incomplete session adopted after login as cold start',
    () async {
      const user = UserEntity(
        id: 'user-1',
        isNewUser: true,
        hasCompletedOnboarding: false,
        language: 'vi',
      );
      const session = AuthSessionEntity(
        accessToken: 'access',
        refreshToken: 'refresh',
        user: user,
        isNewUser: true,
        hasCompletedOnboarding: false,
        language: 'vi',
        entitlement: EntitlementEntity(
          plan: PaymentPlan.free,
          preferredInterpretationStyle: ReadingVoiceEnum.digitalSoulmate,
          preferredInterpretationLength: ReadingDepthEnum.brief,
          ahaConsumed: false,
        ),
      );
      final bloc = _bloc();

      bloc.add(const AuthEvent.sessionAdopted(session));
      await bloc.stream.firstWhere((state) => state is AuthOnboardingRequired);

      expect(
        (bloc.state as AuthOnboardingRequired).isColdStartSession,
        isFalse,
      );
      await bloc.close();
    },
  );

  test(
    'authenticates only from the already-saved completed onboarding session',
    () async {
      final bloc = _bloc();
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      const session = AuthSessionEntity(
        accessToken: 'access',
        refreshToken: 'refresh',
        user: user,
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        entitlement: EntitlementEntity(
          plan: PaymentPlan.free,
          preferredInterpretationStyle: ReadingVoiceEnum.digitalSoulmate,
          preferredInterpretationLength: ReadingDepthEnum.brief,
          ahaConsumed: false,
        ),
      );

      bloc.add(const AuthEvent.onboardingSessionSaved(session));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, const AuthState.authenticated(user));
      await bloc.close();
    },
  );

  test(
    'updates the cached authenticated user only from a payment snapshot',
    () async {
      final store = _TrackingLocalAuthSessionStore();
      final bloc = _bloc(
        store: store,
        paymentRepository: _PaymentRepository(
          snapshot: const PaymentStateSnapshotEntity(
            entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
          ),
        ),
      );
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(
        (bloc.state as AuthAuthenticated).user.plan == PaymentPlan.pro,
        isTrue,
      );
      expect(store.updatedUsers.single.plan == PaymentPlan.pro, isTrue);
      await bloc.close();
    },
  );

  test(
    'applies a verified paywall snapshot without making another payment request',
    () async {
      final store = _TrackingLocalAuthSessionStore();
      final payments = _PaymentRepository();
      final bloc = _bloc(store: store, paymentRepository: payments);
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      const snapshot = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.entitlementSnapshotApplied(snapshot));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.user?.plan, PaymentPlan.pro);
      expect(store.updatedUsers.single.plan, PaymentPlan.pro);
      expect(payments.calls, 0);
      await bloc.close();
    },
  );

  for (final plan in PaymentPlan.values) {
    test(
      'uses $plan from login through session adoption without a payment request',
      () async {
        final payments = _PaymentRepository();
        final store = _TrackingLocalAuthSessionStore();
        final bloc = _bloc(store: store, paymentRepository: payments);
        final user = UserEntity(
          id: 'user-1',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
          plan: plan == PaymentPlan.pro ? PaymentPlan.free : PaymentPlan.pro,
        );
        final session = AuthSessionEntity(
          accessToken: 'access',
          refreshToken: 'refresh',
          user: user,
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
          entitlement: EntitlementEntity(
            plan: plan,
            preferredInterpretationStyle:
                ReadingVoiceEnum.digitalSoulmate,
            preferredInterpretationLength: ReadingDepthEnum.brief,
            ahaConsumed: false,
          ),
        );

        final login = LoginBloc(
          _SocialAuthService(),
          _SessionAuthRepository(session),
          store,
        );
        login.add(
          const LoginEvent.socialRequested(provider: 'google', language: 'vi'),
        );
        await login.stream.firstWhere((state) => state.session != null);
        expect(
          login.state.session!.user.plan == PaymentPlan.pro,
          plan == PaymentPlan.pro,
        );
        expect(
          store.savedSession!.user.plan == PaymentPlan.pro,
          plan == PaymentPlan.pro,
        );
        bloc.add(AuthEvent.sessionAdopted(login.state.session!));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(
          (bloc.state as AuthAuthenticated).user.plan == PaymentPlan.pro,
          plan == PaymentPlan.pro,
        );
        expect(
          store.updatedUsers.single.plan == PaymentPlan.pro,
          plan == PaymentPlan.pro,
        );
        expect(payments.calls, 0);
        bloc.add(
          AuthEvent.entitlementSnapshotReceived(
            userId: user.id,
            requestId: 0,
            snapshot: const PaymentStateSnapshotEntity(
              entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          bloc.state.user!.plan == PaymentPlan.pro,
          plan == PaymentPlan.pro,
        );

        bloc.add(const AuthEvent.entitlementRefreshRequested());
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.user!.plan == PaymentPlan.pro, isFalse);
        expect(payments.calls, 1);
        await login.close();
        await bloc.close();
      },
    );
  }

  test(
    'ignores a stale entitlement response after a newer request applies',
    () async {
      final firstResponse = Completer<PaymentStateSnapshotEntity>();
      final secondResponse = Completer<PaymentStateSnapshotEntity>();
      final bloc = _bloc(
        paymentRepository: _QueuedPaymentRepository([
          firstResponse.future,
          secondResponse.future,
        ]),
      );
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);

      secondResponse.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      firstResponse.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(
        (bloc.state as AuthAuthenticated).user.plan == PaymentPlan.pro,
        isTrue,
      );
      await bloc.close();
    },
  );

  test('clears auth when the payment refresh is unauthorized', () async {
    final bloc = _bloc(
      paymentRepository: _PaymentRepository(
        error: ApiException.error(
          DioException(
            requestOptions: RequestOptions(path: '/payments/entitlement'),
            response: Response<void>(
              requestOptions: RequestOptions(path: '/payments/entitlement'),
              statusCode: 401,
              // ignore: void_checks
              data: <String, dynamic>{
                'error': 'Session expired',
                'code': 'AUTH-001',
              },
            ),
            type: DioExceptionType.badResponse,
          ),
        ),
      ),
    );
    const user = UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
    );

    bloc.add(const AuthEvent.loginSucceeded(user));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const AuthEvent.entitlementRefreshRequested());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state, const AuthState.unauthenticated());
    await bloc.close();
  });

  test('logged out clears the local tokens and cached user', () async {
    final secureStore = _MutableSecureStore({
      TokenInterceptor.accessTokenKey: 'access',
      TokenInterceptor.refreshTokenKey: 'refresh',
      'app.user': '{}',
    });
    final logoutRepository = _LogoutAuthRepository();
    final bloc = AuthBloc(
      logoutRepository,
      LocalAuthSessionStore(secureStore),
      _UnusedUserRepository(),
      _PaymentRepository(),
    );

    bloc.add(const AuthEvent.loggedOut());
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

    expect(logoutRepository.logoutCalls, 1);
    expect(secureStore.values, isEmpty);
    expect(bloc.state, const AuthState.unauthenticated());
    await bloc.close();
  });

  test('logged out clears the current owner conversation cache', () async {
    final cache = _TrackingConversationCache();
    final bloc = _bloc(conversationCache: cache);
    const user = UserEntity(
      id: 'owner-to-clear',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
    );

    bloc.add(const AuthEvent.loginSucceeded(user));
    await bloc.stream.firstWhere((state) => state.user?.id == user.id);
    bloc.add(const AuthEvent.loggedOut());
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

    expect(cache.clearedOwners, ['owner-to-clear']);
    await bloc.close();
  });

  test(
    'account switch clears the previous owner but same-owner login retains it',
    () async {
      final cache = _TrackingConversationCache();
      final bloc = _bloc(conversationCache: cache);
      const firstUser = UserEntity(
        id: 'first-owner',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );
      const secondUser = UserEntity(
        id: 'second-owner',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );

      bloc.add(const AuthEvent.loginSucceeded(firstUser));
      await bloc.stream.firstWhere((state) => state.user?.id == firstUser.id);
      bloc.add(const AuthEvent.loginSucceeded(secondUser));
      await bloc.stream.firstWhere((state) => state.user?.id == secondUser.id);
      bloc.add(const AuthEvent.loginSucceeded(secondUser));
      await Future<void>.delayed(Duration.zero);

      expect(cache.clearedOwners, ['first-owner']);
      await bloc.close();
    },
  );

  test('logged out clears local session when remote logout fails', () async {
    final secureStore = _MutableSecureStore({
      TokenInterceptor.accessTokenKey: 'access',
      TokenInterceptor.refreshTokenKey: 'refresh',
      'app.user': '{}',
    });
    final bloc = AuthBloc(
      _FailingLogoutAuthRepository(),
      LocalAuthSessionStore(secureStore),
      _UnusedUserRepository(),
      _PaymentRepository(),
    );

    bloc.add(const AuthEvent.loggedOut());
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

    expect(secureStore.values, isEmpty);
    await bloc.close();
  });

  test(
    'does not call remote logout after the token pair is already cleared',
    () async {
      final logoutRepository = _LogoutAuthRepository();
      final bloc = AuthBloc(
        logoutRepository,
        LocalAuthSessionStore(_InMemorySecureStore()),
        _UnusedUserRepository(),
        _PaymentRepository(),
      );

      bloc.add(const AuthEvent.loggedOut());
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(logoutRepository.logoutCalls, 0);
      await bloc.close();
    },
  );

  test(
    'keeps the previous verified entitlement and exposes a failed refresh',
    () async {
      final bloc = _bloc(
        paymentRepository: _PaymentRepository(
          error: ApiException.customError(errorMessage: 'offline'),
        ),
      );
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      const proSnapshot = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        AuthEvent.entitlementSnapshotReceived(
          userId: user.id,
          requestId: 0,
          snapshot: proSnapshot,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);

      final state = bloc.state as AuthAuthenticated;
      expect(state.user.plan == PaymentPlan.pro, isTrue);
      expect(state.entitlementRefreshError, isA<ApiException>());
      await bloc.close();
    },
  );

  group('isRefreshingEntitlement', () {
    test('is set while a refresh is in flight and cleared when it lands', () async {
      final pending = Completer<PaymentStateSnapshotEntity>();
      final bloc = _bloc(
        paymentRepository: _QueuedPaymentRepository([pending.future]),
      );
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.isRefreshingEntitlement,
        isFalse,
        reason: 'no refresh has been requested yet',
      );

      // The refresh stays pending until this test completes it, so the
      // in-flight window is observable rather than a timing race.
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.isRefreshingEntitlement,
        isTrue,
        reason: 'the send action must stay disabled until the quota lands',
      );

      pending.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isRefreshingEntitlement, isFalse);
      await bloc.close();
    });

    test('clears the flag when the refresh fails', () async {
      final bloc = _bloc(
        paymentRepository: _PaymentRepository(
          error: ApiException.error(Exception('offline')),
        ),
      );
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(
        bloc.state.isRefreshingEntitlement,
        isFalse,
        reason: 'a failed refresh must not leave send disabled forever',
      );
      await bloc.close();
    });
  });
}

AuthBloc _bloc({
  LocalAuthSessionStore? store,
  IPaymentRepository? paymentRepository,
  IUserRepository? userRepository,
  IConversationCache? conversationCache,
}) => AuthBloc(
  _UnusedAuthRepository(),
  store ?? LocalAuthSessionStore(_InMemorySecureStore()),
  userRepository ?? _UnusedUserRepository(),
  paymentRepository ?? _PaymentRepository(),
  conversationCache: conversationCache,
);

final class _TrackingConversationCache implements IConversationCache {
  final clearedOwners = <String>[];

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    clearedOwners.add(ownerUserId);
  }

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => null;

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => const [];

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}

  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  }) => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _StartupUserRepository implements IUserRepository {
  _StartupUserRepository(this.user);

  final UserEntity user;

  @override
  Future<UserEntity> fetchMe() async => user;

  @override
  Future<void> deleteAccount() async => throw UnimplementedError();
}

final class _RestoredSessionStore extends LocalAuthSessionStore {
  _RestoredSessionStore(this.user) : super(_InMemorySecureStore());

  final UserEntity user;

  @override
  Future<LocalAuthSession> read() async => LocalAuthSession(
    accessToken: 'access',
    refreshToken: 'refresh',
    cachedUser: user,
  );
}

final class _PaymentRepository implements IPaymentRepository {
  _PaymentRepository({this.snapshot, this.error});

  final PaymentStateSnapshotEntity? snapshot;
  final ApiException? error;
  int calls = 0;

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async {
    calls++;
    if (error != null) throw error!;
    return snapshot ??
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
        );
  }

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}

final class _QueuedPaymentRepository implements IPaymentRepository {
  _QueuedPaymentRepository(this._responses);

  final List<Future<PaymentStateSnapshotEntity>> _responses;
  var _nextResponse = 0;

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      _responses[_nextResponse++];

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}

final class _TrackingLocalAuthSessionStore extends LocalAuthSessionStore {
  _TrackingLocalAuthSessionStore() : super(_InMemorySecureStore());

  final updatedUsers = <UserEntity>[];
  AuthSessionEntity? savedSession;

  @override
  Future<void> save(AuthSessionEntity session) async {
    savedSession = session;
  }

  @override
  Future<void> updateCachedUser(UserEntity user) async {
    updatedUsers.add(user);
  }
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _MutableSecureStore implements SecureStore {
  _MutableSecureStore(Map<String, String> values) : values = Map.of(values);

  final Map<String, String> values;

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

final class _LogoutAuthRepository implements IAuthRepository {
  int logoutCalls = 0;

  @override
  Future<void> logout() async {
    logoutCalls++;
  }

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  }) => throw UnimplementedError();
}

final class _FailingLogoutAuthRepository implements IAuthRepository {
  @override
  Future<void> logout() => Future<void>.error(
    ApiException.customError(errorMessage: 'logout failed'),
  );

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  }) => throw UnimplementedError();
}

final class _SocialAuthService implements ISocialAuthService {
  @override
  Future<String> getIdToken(String provider) async => 'id-token';
}

final class _SessionAuthRepository implements IAuthRepository {
  _SessionAuthRepository(this.session);
  final AuthSessionEntity session;
  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  }) async => session;
  @override
  Future<void> logout() async {}
}
