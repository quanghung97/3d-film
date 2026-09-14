import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

void main() {
  testWidgets(
    'allows onboarding-required users to reach onboarding and paywall only',
    (tester) async {
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      final context = await _buildContext(tester);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      authBloc.setState(const AuthState.onboardingRequired(_onboardingUser));

      expect(await _redirectFor(router, context, Routes.paywall), isNull);
      expect(await _redirectFor(router, context, Routes.onboarding), isNull);
      expect(
        await _redirectFor(router, context, Routes.home),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.login),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.splash),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.componentAudit),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.ahaMoment),
        Routes.onboarding,
      );
      expect(await _redirectFor(router, context, '/other'), Routes.onboarding);
    },
  );

  testWidgets('preserves redirects for all other auth states', (tester) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    for (final testCase in _redirectCases) {
      authBloc.setState(testCase.authState);

      expect(
        await _redirectFor(router, context, testCase.location),
        testCase.expectedRedirect,
        reason: '${testCase.authState} at ${testCase.location}',
      );
    }
  });
}

Future<BuildContext> _buildContext(WidgetTester tester) async {
  late BuildContext buildContext;

  await tester.pumpWidget(
    Builder(
      builder: (context) {
        buildContext = context;
        return const SizedBox.shrink();
      },
    ),
  );

  return buildContext;
}

Future<String?> _redirectFor(
  GoRouter router,
  BuildContext context,
  String location,
) async {
  return router.configuration.topRedirect(
    context,
    GoRouterState(
      router.configuration,
      uri: Uri.parse(location),
      matchedLocation: location,
      fullPath: location,
      pathParameters: const <String, String>{},
      pageKey: ValueKey<String>(location),
    ),
  );
}

const _redirectCases = <_RedirectCase>[
  _RedirectCase(AuthState.initial(), Routes.home, Routes.splash),
  _RedirectCase(AuthState.loading(), Routes.login, Routes.splash),
  _RedirectCase(AuthState.authenticated(_user), Routes.home, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.askPriest, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.paywall, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.componentAudit, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.onboarding, Routes.home),
  _RedirectCase(AuthState.unauthenticated(), Routes.onboarding, null),
  _RedirectCase(AuthState.unauthenticated(), Routes.login, null),
  _RedirectCase(AuthState.unauthenticated(), Routes.componentAudit, null),
  _RedirectCase(AuthState.unauthenticated(), Routes.home, Routes.login),
];

const _user = UserEntity(
  id: 'user-id',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
);

const _onboardingUser = UserEntity(
  id: 'onboarding-user-id',
  isNewUser: true,
  hasCompletedOnboarding: false,
  language: 'en',
);

final class _RedirectCase {
  const _RedirectCase(this.authState, this.location, this.expectedRedirect);

  final AuthState authState;
  final String location;
  final String? expectedRedirect;
}

final class _TestAuthBloc extends AuthBloc {
  _TestAuthBloc()
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_InMemorySecureStore()),
        _UnusedUserRepository(),
        _UnusedPaymentRepository(),
      );

  void setState(AuthState state) => emit(state);
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  }) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      throw UnimplementedError();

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
