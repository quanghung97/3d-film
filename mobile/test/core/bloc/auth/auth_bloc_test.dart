import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/constants/app_error_code_constants.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/data/core/failures/api_exception_failure_mapping.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/core/network/token_interceptor.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/astrology/i_life_map_chart_cache.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:astara/domain/transit/i_upcoming_transit_cache.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';

import '../../../support/fake_upcoming_transit_cache.dart';
import '../../analytics/fake_analytics_service.dart';

const _expiredSnapshot = PaymentStateSnapshotEntity(
  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
  subscription: PaymentSubscriptionSnapshotEntity(
    provider: StorePaymentProvider.apple,
    currentProductId: StoreProductId.monthly,
    billingPeriod: StoreBillingPeriod.monthly,
    status: StoreSubscriptionStatus.expired,
    currentPeriodStart: '2026-01-01T00:00:00Z',
    currentPeriodEnd: '2026-02-01T00:00:00Z',
    autoRenewing: false,
  ),
);

void main() {
  test(
    'cold start reports expiry against the previously cached Pro plan',
    () async {
      final analytics = FakeAnalyticsService();
      final cached = UserEntity.empty().copyWith(
        id: 'owner',
        hasCompletedOnboarding: true,
        plan: PaymentPlan.pro,
      );
      final bloc = _bloc(
        store: _RestoredSessionStore(cached),
        userRepository: _StartupUserRepository(
          cached.copyWith(plan: PaymentPlan.free),
        ),
        paymentRepository: _PaymentRepository(snapshot: _expiredSnapshot),
        eventTracking: EventTrackingManager(analytics),
      );
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.startupRequested());
      await bloc.stream.firstWhere(
        (state) => state.paymentState == _expiredSnapshot,
      );
      expect(analytics.names, ['subscription_drop']);
    },
  );

  test('an already-Free account does not report an old expiry', () async {
    final analytics = FakeAnalyticsService();
    final bloc = _bloc(
      paymentRepository: _PaymentRepository(snapshot: _expiredSnapshot),
      eventTracking: EventTrackingManager(analytics),
    );
    addTearDown(bloc.close);
    bloc.add(
      AuthEvent.loginSucceeded(
        UserEntity.empty().copyWith(id: 'owner', hasCompletedOnboarding: true),
      ),
    );
    await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
    bloc.add(const AuthEvent.entitlementRefreshRequested());
    await bloc.stream.firstWhere(
      (state) => state.paymentState == _expiredSnapshot,
    );
    expect(analytics.names, isEmpty);
  });

  test('reports account deletion only after the server accepts it', () async {
    final analytics = FakeAnalyticsService();
    final deletion = _PendingDeleteAccountUserRepository();
    final bloc = _bloc(
      userRepository: deletion,
      eventTracking: EventTrackingManager(analytics),
    );
    addTearDown(bloc.close);
    bloc.add(
      AuthEvent.loginSucceeded(
        UserEntity.empty().copyWith(id: 'owner', hasCompletedOnboarding: true),
      ),
    );
    await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
    bloc.add(const AuthEvent.deleteAccount());
    await deletion.started.future;
    expect(analytics.names, isEmpty);
    deletion.completed.complete();
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);
    expect(analytics.names, ['account_delete']);
  });

  test(
    'reports a server-confirmed expiry once when Pro drops to Free',
    () async {
      final analytics = FakeAnalyticsService();
      const expired = _expiredSnapshot;
      final bloc = _bloc(
        eventTracking: EventTrackingManager(analytics),
        paymentRepository: _PaymentRepository(snapshot: expired),
      );
      addTearDown(bloc.close);
      bloc.add(
        AuthEvent.loginSucceeded(
          UserEntity.empty().copyWith(
            id: 'owner',
            hasCompletedOnboarding: true,
            plan: PaymentPlan.pro,
          ),
        ),
      );
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
      expect(analytics.names, isEmpty);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await bloc.stream.firstWhere((state) => state.paymentState == expired);
      bloc.add(const AuthEvent.entitlementSnapshotApplied(expired));
      await Future<void>.delayed(Duration.zero);
      expect(analytics.names, ['subscription_drop']);
      expect(analytics.events.single.parameters, {'previous_plan': 'pro'});
    },
  );

  test(
    'userUpdated persists cache scope before emitting the new mode',
    () async {
      final store = LocalAuthSessionStore(_MutableSecureStore({}));
      final user = UserEntity.empty().copyWith(
        id: 'scope-owner',
        language: 'en',
        mode: AstrologyMode.western,
        hasCompletedOnboarding: true,
      );
      await store.save(
        accessToken: 'access',
        refreshToken: 'refresh',
        user: user,
      );
      final bloc = _bloc(store: store);
      addTearDown(bloc.close);
      bloc.add(AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state.user?.id == user.id);
      bloc.add(
        AuthEvent.userUpdated(user: user.copyWith(mode: AstrologyMode.vedic)),
      );
      await bloc.stream.firstWhere(
        (state) => state.user?.astrologyMode == AstrologyMode.vedic,
      );
      expect(
        (await store.read())!.cachedUser.astrologyMode,
        AstrologyMode.vedic,
      );
    },
  );

  test('cold expired startup clears the restored cycle-cache owner', () async {
    const user = UserEntity(
      id: 'cold-cache-owner',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
    );
    final cycles = _TrackingLifeMapChartCache();
    final bloc = _bloc(
      store: _RestoredSessionStore(user),
      lifeMapChartCache: cycles,
      userRepository: _ExpiredSessionUserRepository(
        _unauthorized(AppErrorCodeConstants.invalidSession),
      ),
    );
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.startupRequested());
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);
    expect(cycles.clearedOwners, [user.id]);
  });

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
      final bloc = _bloc();

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthOnboardingRequired);

      expect(
        (bloc.state as AuthOnboardingRequired).isColdStartSession,
        isFalse,
      );
      await bloc.close();
    },
  );

  test(
    'routes a finished journal user back to onboarding on startup',
    () async {
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        name: 'Linh',
        accessMode: AccessMode.journal,
      );
      final bloc = _bloc(
        store: _RestoredSessionStore(user),
        userRepository: _StartupUserRepository(user),
      );

      bloc.add(const AuthEvent.startupRequested());
      await bloc.stream.firstWhere((state) => state is AuthOnboardingRequired);

      expect(bloc.state.user?.accessMode, AccessMode.journal);
      await Future<void>.delayed(Duration.zero);
      await bloc.close();
    },
  );

  test(
    'routes a finished Life Map user without a verified chart back to onboarding',
    () async {
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        accessMode: AccessMode.lifeMap,
        birthHour: 8,
        birthMinute: 30,
        hasVerifiedChart: false,
      );
      final bloc = _bloc();

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthOnboardingRequired);

      expect(bloc.state.user?.hasVerifiedChart, isFalse);
      await bloc.close();
    },
  );

  test(
    'keeps a Life Map user authenticated when the snapshot predates the chart status',
    () async {
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        accessMode: AccessMode.lifeMap,
        birthHour: 8,
        birthMinute: 30,
      );
      final bloc = _bloc();

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

      expect(bloc.state.user?.hasVerifiedChart, isNull);
      await bloc.close();
    },
  );

  test(
    'authenticates a finished journal user once the birth time is verified',
    () async {
      const journalUser = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
        accessMode: AccessMode.journal,
      );
      final verifiedUser = journalUser.copyWith(
        accessMode: AccessMode.lifeMap,
        birthHour: 6,
        birthMinute: 45,
      );
      final bloc = _bloc();

      bloc.add(const AuthEvent.loginSucceeded(journalUser));
      await bloc.stream.firstWhere((state) => state is AuthOnboardingRequired);
      bloc.add(AuthEvent.onboardingSnapshotUpdated(verifiedUser));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

      expect(bloc.state.user, verifiedUser);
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
      bloc.add(const AuthEvent.onboardingSessionSaved(user));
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

  test('userUpdated replaces the authenticated user without touching payment '
      'or logout/delete status', () async {
    final bloc = _bloc();
    const user = UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
      readingLength: ReadingDepthEnum.balanced,
    );
    const updatedUser = UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
      readingLength: ReadingDepthEnum.brief,
    );

    bloc.add(const AuthEvent.loginSucceeded(user));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const AuthEvent.userUpdated(user: updatedUser));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state, const AuthState.authenticated(updatedUser));
    expect(bloc.state.user?.readingLength, ReadingDepthEnum.brief);
    await bloc.close();
  });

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
        final resolvedUser = user.copyWith(plan: plan);

        final login = LoginBloc(
          _SocialAuthService(),
          _SessionAuthRepository(resolvedUser),
          const NoopAnalyticsService(),
        );
        login.add(
          const LoginEvent.socialRequested(
            provider: SocialAuthProvider.google,
            language: 'vi',
          ),
        );
        await login.stream.firstWhere((state) => state.user != null);
        expect(
          login.state.user!.plan == PaymentPlan.pro,
          plan == PaymentPlan.pro,
        );
        bloc.add(AuthEvent.loginSucceeded(login.state.user!));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(
          (bloc.state as AuthAuthenticated).user.plan == PaymentPlan.pro,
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
    'coalesces initial hydration but permits later explicit refresh',
    () async {
      final first = Completer<PaymentStateSnapshotEntity>();
      final second = Completer<PaymentStateSnapshotEntity>();
      final payments = _QueuedPaymentRepository([first.future, second.future]);
      final bloc = _bloc(paymentRepository: payments);
      addTearDown(bloc.close);
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );
      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);
      expect(payments._nextResponse, 1);
      first.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
          conversationQuota: ConversationQuotaEntity(
            remaining: 200,
            limit: 200,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.paymentState?.conversationQuota.remaining, 200);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);
      expect(payments._nextResponse, 2);
      second.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
          conversationQuota: ConversationQuotaEntity(
            remaining: 199,
            limit: 200,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.paymentState?.conversationQuota.remaining, 199);
    },
  );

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
      bloc.add(
        const AuthEvent.entitlementSnapshotApplied(
          PaymentStateSnapshotEntity(
            entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
          ),
        ),
      );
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
        ).toAppFailure(),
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

    // Carries the backend's reason like every other teardown, so it cannot
    // report a successful sign-out or split into a second redirect.
    expect(
      bloc.state,
      const AuthState.unauthenticated(
        reason: AppErrorCodeConstants.invalidSession,
      ),
    );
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
    // The reason drives the "signed out" toast, so it must survive logout.
    expect(
      bloc.state,
      const AuthState.unauthenticated(
        reason: AppErrorCodeConstants.logoutReason,
      ),
    );
    await bloc.close();
  });

  test(
    'does not emit a second logout when session expiry races with logout',
    () async {
      final logoutRepository = _PendingLogoutAuthRepository();
      final bloc = AuthBloc(
        logoutRepository,
        LocalAuthSessionStore(
          _MutableSecureStore({
            TokenInterceptor.accessTokenKey: 'access',
            TokenInterceptor.refreshTokenKey: 'refresh',
          }),
        ),
        _UnusedUserRepository(),
        _PaymentRepository(),
      );
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      final unauthenticated = <AuthState>[];
      final subscription = bloc.stream
          .where((state) => state is AuthUnauthenticated)
          .listen(unauthenticated.add);

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
      bloc.add(const AuthEvent.loggedOut());
      await logoutRepository.started.future;

      bloc.add(const AuthEvent.sessionExpired('AUTH-001'));
      logoutRepository.completed.complete();
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);
      await Future<void>.delayed(Duration.zero);

      expect(
        unauthenticated,
        hasLength(1),
        reason: 'one session teardown must produce one redirect to /login',
      );
      await subscription.cancel();
      await bloc.close();
    },
  );

  group('push device token lifecycle', () {
    const user = UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'vi',
    );
    test('registers the device once a session is adopted', () async {
      final push = _RecordingPushNotificationService();
      final bloc = _bloc(pushNotificationService: push);

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

      expect(push.registerCalls, 1);
      await bloc.close();
    });

    test('does not re-register on an entitlement refresh', () async {
      // _emitUserState re-emits `authenticated` on every refresh; registering
      // there unguarded would re-POST the token on each one.
      final push = _RecordingPushNotificationService();
      final bloc = _bloc(pushNotificationService: push);

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(push.registerCalls, 1);
      await bloc.close();
    });

    test('unregisters the device BEFORE the session is cleared', () async {
      // The DELETE authenticates with the very tokens logout drops, so an
      // unregister after the clear could only earn a 401.
      final secureStore = _MutableSecureStore({
        TokenInterceptor.accessTokenKey: 'access',
        TokenInterceptor.refreshTokenKey: 'refresh',
      });
      final push = _RecordingPushNotificationService(
        onUnregister: () => secureStore.values.isNotEmpty,
      );
      final bloc = AuthBloc(
        _LogoutAuthRepository(),
        LocalAuthSessionStore(secureStore),
        _UnusedUserRepository(),
        _PaymentRepository(),
        pushNotificationService: push,
      );

      bloc.add(const AuthEvent.loggedOut());
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(push.unregisterCalls, 1);
      expect(
        push.sessionWasLiveOnUnregister,
        isTrue,
        reason: 'unregister ran after the tokens were already cleared',
      );
      await bloc.close();
    });

    for (final pushFails in [false, true]) {
      for (final logoutFails in [false, true]) {
        test(
          'unregisters before logout with push failure=$pushFails and logout failure=$logoutFails',
          () async {
            final repository = _PendingLogoutAuthRepository();
            final push = _RecordingPushNotificationService(
              onUnregister: () {
                if (pushFails) throw StateError('push unavailable');
                return true;
              },
            );
            final storage = _MutableSecureStore({
              TokenInterceptor.accessTokenKey: 'access',
              TokenInterceptor.refreshTokenKey: 'refresh',
            });
            final bloc = AuthBloc(
              repository,
              LocalAuthSessionStore(storage),
              _UnusedUserRepository(),
              _PaymentRepository(),
              pushNotificationService: push,
            );
            addTearDown(bloc.close);
            bloc.add(const AuthEvent.loggedOut());
            await repository.started.future;
            expect(push.unregisterCalls, 1);
            if (logoutFails) {
              repository.completed.completeError(
                const AppFailure(AppFailureReason.network),
              );
            } else {
              repository.completed.complete();
            }
            await bloc.stream.firstWhere(
              (state) => state is AuthUnauthenticated,
            );
            expect(push.unregisterCalls, 1);
            expect(storage.values, isEmpty);
          },
        );
      }
    }

    test('logout still completes when unregistering fails', () async {
      // A push/backend fault must never strand the user signed in.
      final secureStore = _MutableSecureStore({
        TokenInterceptor.accessTokenKey: 'access',
      });
      final bloc = AuthBloc(
        _LogoutAuthRepository(),
        LocalAuthSessionStore(secureStore),
        _UnusedUserRepository(),
        _PaymentRepository(),
        pushNotificationService: _FailingPushNotificationService(),
      );

      bloc.add(const AuthEvent.loggedOut());
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(secureStore.values, isEmpty);
      await bloc.close();
    });

    test('re-registers after a sign-out then sign-in', () async {
      final push = _RecordingPushNotificationService();
      final bloc = _bloc(pushNotificationService: push);

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
      bloc.add(const AuthEvent.loggedOut());
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);
      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

      expect(push.registerCalls, 2);
      await bloc.close();
    });
  });

  test('logged out clears the native provider session', () async {
    // Without this the native SDK stays signed in, so the next tap silently
    // re-authenticates the same account and the user cannot switch accounts.
    final socialAuthService = _RecordingSocialAuthService();
    final bloc = AuthBloc(
      _LogoutAuthRepository(),
      LocalAuthSessionStore(_MutableSecureStore({})),
      _UnusedUserRepository(),
      _PaymentRepository(),
      socialAuthService: socialAuthService,
    );

    bloc.add(const AuthEvent.loggedOut());
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

    expect(socialAuthService.signOutCalls, 1);
    await bloc.close();
  });

  test('logged out still completes when the provider sign-out fails', () async {
    // Clearing the local session must never depend on a native SDK call
    // succeeding, or a provider fault would strand the user signed in.
    final secureStore = _MutableSecureStore({
      TokenInterceptor.accessTokenKey: 'access',
      TokenInterceptor.refreshTokenKey: 'refresh',
      'app.user': '{}',
    });
    final bloc = AuthBloc(
      _LogoutAuthRepository(),
      LocalAuthSessionStore(secureStore),
      _UnusedUserRepository(),
      _PaymentRepository(),
      socialAuthService: _FailingSignOutSocialAuthService(),
    );

    bloc.add(const AuthEvent.loggedOut());
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

    expect(secureStore.values, isEmpty);
    await bloc.close();
  });

  test(
    'logout still clears Home and Conversation when session deletion fails',
    () async {
      final conversations = _TrackingConversationCache();
      final transits = FakeUpcomingTransitCache();
      final cycles = _TrackingLifeMapChartCache();
      final bloc = _bloc(
        store: _FailingClearSessionStore(),
        conversationCache: conversations,
        upcomingTransitCache: transits,
        lifeMapChartCache: cycles,
      );
      const user = UserEntity(
        id: 'cleanup-owner',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );
      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state.user?.id == user.id);
      bloc.add(const AuthEvent.loggedOut());
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);
      expect(conversations.clearedOwners, ['cleanup-owner']);
      expect(transits.clearedOwners, ['cleanup-owner']);
      expect(cycles.clearedOwners, ['cleanup-owner']);
      await bloc.close();
    },
  );

  for (final ending in ['logout', 'expiration', 'deletion', 'account-switch']) {
    test('$ending clears the owner’s Life Cycles and Film caches', () async {
      final cache = _TrackingLifeMapChartCache();
      final film = _TrackingFilmPlaybackCache();
      final bloc = _bloc(
        userRepository: _DeleteAccountUserRepository(),
        lifeMapChartCache: cache,
        filmPlaybackCache: film,
      );
      addTearDown(bloc.close);
      const user = UserEntity(
        id: 'cycles-owner',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );
      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state.user?.id == user.id);
      switch (ending) {
        case 'logout':
          bloc.add(const AuthEvent.loggedOut());
        case 'expiration':
          bloc.add(const AuthEvent.sessionExpired(null));
        case 'deletion':
          bloc.add(const AuthEvent.deleteAccount());
        case 'account-switch':
          bloc.add(
            const AuthEvent.loginSucceeded(
              UserEntity(
                id: 'next-owner',
                isNewUser: false,
                hasCompletedOnboarding: true,
                language: 'en',
              ),
            ),
          );
      }
      await bloc.stream.firstWhere(
        (state) => ending == 'account-switch'
            ? state.user?.id == 'next-owner'
            : state is AuthUnauthenticated,
      );
      expect(cache.clearedOwners, ['cycles-owner']);
      expect(film.clearedOwners, ['cycles-owner']);
    });
  }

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

  test('logged out clears the current owner\'s upcoming transits', () async {
    final cache = FakeUpcomingTransitCache();
    final bloc = _bloc(upcomingTransitCache: cache);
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
    'account switch clears the previous owner\'s upcoming transits only',
    () async {
      final cache = FakeUpcomingTransitCache();
      final bloc = _bloc(upcomingTransitCache: cache);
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
          error: const AppFailure(AppFailureReason.network),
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
          requestId: 1,
          snapshot: proSnapshot,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.entitlementRefreshRequested());
      await Future<void>.delayed(Duration.zero);

      final state = bloc.state as AuthAuthenticated;
      expect(state.user.plan == PaymentPlan.pro, isTrue);
      expect(state.entitlementRefreshError, isA<AppFailure>());
      await bloc.close();
    },
  );

  group('delete account', () {
    test(
      'keeps the session and owner caches until remote deletion completes',
      () async {
        final deletion = _PendingDeleteAccountUserRepository();
        final store = LocalAuthSessionStore(_MutableSecureStore({}));
        final cache = _TrackingConversationCache();
        final transitCache = FakeUpcomingTransitCache();
        const user = UserEntity(
          id: 'owner-to-delete',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
        );
        await store.save(
          accessToken: 'access',
          refreshToken: 'refresh',
          user: user,
        );
        final bloc = _bloc(
          store: store,
          userRepository: deletion,
          conversationCache: cache,
          upcomingTransitCache: transitCache,
        );
        bloc.add(const AuthEvent.loginSucceeded(user));
        await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
        bloc.add(const AuthEvent.deleteAccount());
        await deletion.started.future;

        expect(bloc.state, isA<AuthAuthenticated>());
        expect(bloc.state.deleteAccountStatus, AppBlocStatus.loading);
        expect((await store.read())?.cachedUser.id, user.id);
        expect(cache.clearedOwners, isEmpty);
        expect(transitCache.clearedOwners, isEmpty);

        final loggedOut = bloc.stream.firstWhere(
          (state) => state is AuthUnauthenticated,
        );
        deletion.completed.complete();
        await loggedOut;
        expect(await store.read(), isNull);
        expect(cache.clearedOwners, [user.id]);
        expect(transitCache.clearedOwners, [user.id]);
        await bloc.close();
      },
    );

    test(
      'lets the server remove push tokens during account deletion',
      () async {
        final events = <String>[];
        final push = _RecordingPushNotificationService();
        final userRepository = _DeleteAccountUserRepository(
          onDelete: () => events.add('delete'),
        );
        final bloc = _bloc(
          userRepository: userRepository,
          pushNotificationService: push,
        );
        const user = UserEntity(
          id: 'user-1',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
        );

        bloc.add(const AuthEvent.loginSucceeded(user));
        await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
        bloc.add(const AuthEvent.deleteAccount());
        await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

        expect(events, ['delete']);
        expect(push.unregisterCalls, 0);
        expect(push.nativeTokenDeletions, 1);
        await bloc.close();
      },
    );

    test('successful account deletion clears the owner\'s cached conversations '
        'and upcoming transits', () async {
      final cache = _TrackingConversationCache();
      final transitCache = FakeUpcomingTransitCache();
      final bloc = _bloc(
        userRepository: _DeleteAccountUserRepository(),
        conversationCache: cache,
        upcomingTransitCache: transitCache,
      );
      const user = UserEntity(
        id: 'owner-to-delete',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
      bloc.add(const AuthEvent.deleteAccount());
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(cache.clearedOwners, ['owner-to-delete']);
      expect(transitCache.clearedOwners, ['owner-to-delete']);
      await bloc.close();
    });

    test(
      'ignores a late session-expired event after a successful deletion',
      () async {
        final deletion = _PendingDeleteAccountUserRepository();
        final bloc = _bloc(userRepository: deletion);
        const user = UserEntity(
          id: 'user-1',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
        );
        final unauthenticatedStates = <AuthState>[];
        final subscription = bloc.stream
            .where((state) => state is AuthUnauthenticated)
            .listen(unauthenticatedStates.add);

        bloc.add(const AuthEvent.loginSucceeded(user));
        await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
        bloc.add(const AuthEvent.deleteAccount());
        await deletion.started.future;

        bloc.add(
          const AuthEvent.sessionExpired(AppErrorCodeConstants.invalidSession),
        );
        bloc.add(const AuthEvent.deleteAccount());
        deletion.completed.complete();
        await bloc.stream.firstWhere(
          (state) =>
              state is AuthUnauthenticated &&
              state.reason == AppErrorCodeConstants.deleteAccountReason,
        );
        await Future<void>.delayed(Duration.zero);

        expect(unauthenticatedStates, hasLength(1));
        expect(deletion.deleteCalls, 1);
        expect(
          unauthenticatedStates.single,
          const AuthState.unauthenticated(
            reason: AppErrorCodeConstants.deleteAccountReason,
          ),
        );
        await subscription.cancel();
        await bloc.close();
      },
    );

    test(
      'always calls the remote delete endpoint, even without a local token session',
      () async {
        final userRepository = _DeleteAccountUserRepository();
        final bloc = _bloc(
          store: LocalAuthSessionStore(_InMemorySecureStore()),
          userRepository: userRepository,
        );

        bloc.add(const AuthEvent.deleteAccount());
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(userRepository.deleteCalls, 1);
        await bloc.close();
      },
    );

    test('keeps the session and reports failure instead of wiping data when '
        'the delete call fails without a local token session', () async {
      final secureStore = _MutableSecureStore({});
      final userRepository = _DeleteAccountUserRepository(
        error: const AppFailure(AppFailureReason.accessDenied),
      );
      final bloc = AuthBloc(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(secureStore),
        userRepository,
        _PaymentRepository(),
      );

      bloc.add(const AuthEvent.deleteAccount());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(userRepository.deleteCalls, 1);
      expect(bloc.state, isNot(isA<AuthUnauthenticated>()));
      await bloc.close();
    });

    test('resolves the loading status instead of leaving it stuck when a '
        'non-AppFailure is thrown', () async {
      final userRepository = _ThrowingUserRepository(
        Exception('socket closed'),
      );
      final bloc = _bloc(userRepository: userRepository);
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthEvent.deleteAccount());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isNot(isA<AuthUnauthenticated>()));
      expect(bloc.state.deleteAccountStatus, isNot(AppBlocStatus.loading));
      expect(bloc.state.deleteAccountStatus, AppBlocStatus.failure);
      await bloc.close();
    });

    test('clears a previous attempt\'s error so a later untyped failure is not '
        'explained by a stale message', () async {
      // The UI renders `deleteAccountError` whenever the status is failure,
      // falling back to a generic message when it is null. A leftover error
      // from a PREVIOUS attempt would therefore be shown as the reason for
      // an unrelated socket/timeout failure — specific, and wrong.
      //
      // What protects against that is the `loading` emit at the top of the
      // handler: Freezed's generated copyWith uses a sentinel default, so
      // passing an explicit null genuinely clears the field. This test pins
      // that behaviour, because the hand-written extension copyWith in
      // auth_state.dart uses `??` semantics that could NOT clear it — if the
      // generated one were ever shadowed by that extension, this goes red.
      final userRepository = _SwitchableUserRepository(
        const AppFailure(AppFailureReason.accessDenied),
      );
      final bloc = _bloc(userRepository: userRepository);
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );

      bloc.add(const AuthEvent.loginSucceeded(user));
      await Future<void>.delayed(Duration.zero);

      // First attempt fails with a typed AppFailure.
      bloc.add(const AuthEvent.deleteAccount());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.deleteAccountError, isNotNull);

      // Second attempt fails with an untyped transport error.
      userRepository.error = Exception('socket closed');
      bloc.add(const AuthEvent.deleteAccount());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.deleteAccountStatus, AppBlocStatus.failure);
      expect(bloc.state.deleteAccountError, isNull);
      expect(bloc.state, isNot(isA<AuthUnauthenticated>()));
      await bloc.close();
    });
  });

  group('isRefreshingEntitlement', () {
    test(
      'is set while a refresh is in flight and cleared when it lands',
      () async {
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
      },
    );

    test('clears the flag when the refresh fails', () async {
      final bloc = _bloc(
        paymentRepository: _PaymentRepository(
          error: const AppFailure(AppFailureReason.network),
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

  group('expired session', () {
    test('reports the backend code, not a successful sign-out', () async {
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

      bloc.add(const AuthEvent.sessionExpired('AUTH-001'));
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(
        bloc.state,
        const AuthState.unauthenticated(
          reason: AppErrorCodeConstants.invalidSession,
        ),
      );
      expect(secureStore.values, isEmpty);
      expect(
        logoutRepository.logoutCalls,
        0,
        reason: 'the session is already dead; calling it earns another 401',
      );
      await bloc.close();
    });

    test('falls back to the expired reason for a bare 401', () async {
      final bloc = _bloc();

      bloc.add(const AuthEvent.sessionExpired(null));
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(
        bloc.state,
        const AuthState.unauthenticated(
          reason: AppErrorCodeConstants.sessionExpiredReason,
        ),
      );
      await bloc.close();
    });

    test('startup reports the same reason the interceptor would', () async {
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      final bloc = _bloc(
        store: _RestoredSessionStore(user),
        userRepository: _ExpiredSessionUserRepository(
          _unauthorized(AppErrorCodeConstants.invalidSession),
        ),
      );

      bloc.add(const AuthEvent.startupRequested());
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(
        bloc.state,
        const AuthState.unauthenticated(
          reason: AppErrorCodeConstants.invalidSession,
        ),
      );
      await bloc.close();
    });

    test('emits once when both teardown paths fire for one session', () async {
      // The real sequence behind the bug: /user/me 401s during startup while
      // the interceptor independently tears the same dead session down. Two
      // different reasons meant two states, so the redirect ran twice.
      const user = UserEntity(
        id: 'user-1',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'vi',
      );
      final bloc = _bloc(
        store: _RestoredSessionStore(user),
        userRepository: _ExpiredSessionUserRepository(
          _unauthorized(AppErrorCodeConstants.invalidSession),
        ),
      );
      final unauthenticated = <AuthState>[];
      final subscription = bloc.stream
          .where((state) => state is AuthUnauthenticated)
          .listen(unauthenticated.add);

      bloc.add(const AuthEvent.startupRequested());
      bloc.add(
        const AuthEvent.sessionExpired(AppErrorCodeConstants.invalidSession),
      );
      await Future<void>.delayed(Duration.zero);

      expect(
        unauthenticated,
        hasLength(1),
        reason: 'one dead session must redirect to /login exactly once',
      );
      await subscription.cancel();
      await bloc.close();
    });

    test(
      'keeps the success confirmation for a user-initiated logout',
      () async {
        final bloc = AuthBloc(
          _LogoutAuthRepository(),
          LocalAuthSessionStore(_MutableSecureStore({})),
          _UnusedUserRepository(),
          _PaymentRepository(),
        );

        bloc.add(const AuthEvent.loggedOut());
        await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

        expect(
          bloc.state,
          const AuthState.unauthenticated(
            reason: AppErrorCodeConstants.logoutReason,
          ),
        );
        await bloc.close();
      },
    );

    test('stays silent when onboarding resets its own session', () async {
      final bloc = AuthBloc(
        _LogoutAuthRepository(),
        LocalAuthSessionStore(_MutableSecureStore({})),
        _UnusedUserRepository(),
        _PaymentRepository(),
      );

      bloc.add(
        const AuthEvent.loggedOut(
          reason: AppErrorCodeConstants.onboardingResetReason,
        ),
      );
      await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

      expect(
        bloc.state,
        const AuthState.unauthenticated(
          reason: AppErrorCodeConstants.onboardingResetReason,
        ),
      );
      await bloc.close();
    });
  });
}

/// The typed failure the data layer produces for a 401 envelope carrying
/// [code], as the backend actually returns it. Built through the real mapper
/// so the bloc is exercised against the same value production emits.
AppFailure _unauthorized(String code) => ApiException.error(
  DioException(
    requestOptions: RequestOptions(path: '/user/me'),
    response: Response<Map<String, dynamic>>(
      requestOptions: RequestOptions(path: '/user/me'),
      statusCode: 401,
      data: {
        'message': 'Session expired',
        'error': {'code': code},
      },
    ),
    type: DioExceptionType.badResponse,
  ),
).toAppFailure();

final class _ExpiredSessionUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  _ExpiredSessionUserRepository(this.error);

  final AppFailure error;

  @override
  Future<UserEntity> fetchMe() async => throw error;

  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

AuthBloc _bloc({
  LocalAuthSessionStore? store,
  IPaymentRepository? paymentRepository,
  IUserRepository? userRepository,
  IConversationCache? conversationCache,
  IUpcomingTransitCache? upcomingTransitCache,
  ILifeMapChartCache? lifeMapChartCache,
  IFilmPlaybackCache? filmPlaybackCache,
  PushNotificationService? pushNotificationService,
  EventTrackingManager? eventTracking,
}) => AuthBloc(
  _UnusedAuthRepository(),
  store ?? LocalAuthSessionStore(_InMemorySecureStore()),
  userRepository ?? _UnusedUserRepository(),
  paymentRepository ?? _PaymentRepository(),
  conversationCache: conversationCache,
  upcomingTransitCache: upcomingTransitCache,
  lifeMapChartCache: lifeMapChartCache,
  filmPlaybackCache: filmPlaybackCache,
  pushNotificationService: pushNotificationService,
  eventTracking: eventTracking,
);

/// Counts the token calls AuthBloc makes, and (via [onUnregister]) lets a test
/// observe whether the session was still live at unregister time.
final class _RecordingPushNotificationService
    implements PushNotificationService {
  _RecordingPushNotificationService({this.onUnregister});

  final bool Function()? onUnregister;

  int registerCalls = 0;
  int unregisterCalls = 0;
  int nativeTokenDeletions = 0;
  bool? sessionWasLiveOnUnregister;

  @override
  Future<void> registerCurrentToken() async {
    registerCalls++;
  }

  @override
  Future<void> deleteCurrentToken() async {
    nativeTokenDeletions++;
  }

  @override
  Future<void> unregisterCurrentToken() async {
    unregisterCalls++;
    sessionWasLiveOnUnregister = onUnregister?.call();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _FailingPushNotificationService implements PushNotificationService {
  @override
  Future<void> registerCurrentToken() =>
      Future<void>.error(StateError('push backend down'));

  @override
  Future<void> unregisterCurrentToken() =>
      Future<void>.error(StateError('push backend down'));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _TrackingFilmPlaybackCache implements IFilmPlaybackCache {
  final clearedOwners = <String>[];

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    clearedOwners.add(ownerUserId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _TrackingLifeMapChartCache implements ILifeMapChartCache {
  final clearedOwners = <String>[];

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    clearedOwners.add(ownerUserId);
  }
}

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
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _DeleteAccountUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  _DeleteAccountUserRepository({this.error, this.onDelete});

  final AppFailure? error;
  final void Function()? onDelete;
  int deleteCalls = 0;

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
    onDelete?.call();
    if (error != null) throw error!;
  }
}

final class _PendingDeleteAccountUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  final started = Completer<void>();
  final completed = Completer<void>();
  int deleteCalls = 0;

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
    started.complete();
    await completed.future;
  }
}

final class _ThrowingUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  _ThrowingUserRepository(this.error);

  final Object error;

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async => throw error;
}

/// Throws a different error on each attempt, so a second failure can be shown
/// not to inherit the first one's message.
final class _SwitchableUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  _SwitchableUserRepository(this.error);

  Object error;

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async => throw error;
}

final class _StartupUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  _StartupUserRepository(this.user);

  final UserEntity user;

  @override
  Future<UserEntity> fetchMe() async => user;

  @override
  Future<void> deleteAccount() async => throw UnimplementedError();
}

final class _FailingClearSessionStore extends LocalAuthSessionStore {
  _FailingClearSessionStore() : super(_InMemorySecureStore());

  @override
  Future<void> clear() async => throw StateError('storage unavailable');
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
  final AppFailure? error;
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
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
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
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}

final class _TrackingLocalAuthSessionStore extends LocalAuthSessionStore {
  _TrackingLocalAuthSessionStore() : super(_InMemorySecureStore());

  final updatedUsers = <UserEntity>[];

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
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();
}

final class _PendingLogoutAuthRepository implements IAuthRepository {
  final started = Completer<void>();
  final completed = Completer<void>();

  @override
  Future<void> logout() async {
    started.complete();
    await completed.future;
  }

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();
}

final class _FailingLogoutAuthRepository implements IAuthRepository {
  @override
  Future<void> logout() =>
      Future<void>.error(const AppFailure(AppFailureReason.network));

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();
}

final class _SocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) async =>
      const SocialSignInResult(idToken: 'id-token');

  @override
  Future<void> signOut() async {}
}

final class _RecordingSocialAuthService implements ISocialAuthService {
  int signOutCalls = 0;

  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

final class _FailingSignOutSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => Future<void>.error(StateError('sign-out failed'));
}

final class _SessionAuthRepository implements IAuthRepository {
  _SessionAuthRepository(this.user);
  final UserEntity user;
  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) async => user;
  @override
  Future<void> logout() async {}
}
