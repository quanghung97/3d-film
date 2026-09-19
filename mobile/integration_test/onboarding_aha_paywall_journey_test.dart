import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/linked_provider_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/aha_moment_screen.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
  });

  tearDown(sl.reset);

  testWidgets(
    'free onboarding waits for Aha, opens Paywall, then reaches Home',
    (tester) async {
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(authBloc, router));
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pumpAndSettle();

      router.push(
        Routes.ahaMoment,
        extra: const AhaMomentRouteArgs(openPaywallAfterDelay: true),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AhaMomentKey.screen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1999));
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(PaywallKey.continueWithFreeButton), findsOneWidget);
      await tester.tap(find.byKey(PaywallKey.continueWithFreeButton));
      await tester.pumpAndSettle();

      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(find.byKey(AhaMomentKey.screen), findsNothing);
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
    },
  );

  testWidgets('Pro onboarding closes Aha to Home after the mandatory delay', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(authBloc, router));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    router.push(
      Routes.ahaMoment,
      extra: const AhaMomentRouteArgs(openPaywallAfterDelay: false),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1999));
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(AhaMomentKey.screen), findsNothing);
  });

  testWidgets('a completed authenticated startup goes to Home without Aha', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(authBloc, router));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(AhaMomentKey.screen), findsNothing);
    expect(router.routeInformationProvider.value.uri.path, Routes.home);
  });
}

Widget _routerHarness(AuthBloc authBloc, GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => BlocProvider<AuthBloc>.value(
    value: authBloc,
    child: MaterialApp.router(
      theme: AppTheme.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ),
);

const _user = UserEntity(
  id: 'journey-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
);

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

final class _TestPaywallBloc extends PaywallBloc {
  _TestPaywallBloc() : super(_TestIapService(), _UnusedPaymentRepository());
}

final class _TestIapService implements IIapService {
  @override
  Future<List<IapProduct>> queryProducts() async => [
    for (final productId in StoreProductId.values)
      IapProduct(
        productId: productId,
        title: productId.wireValue,
        priceDisplay: '\$0.00',
      ),
  ];

  @override
  Stream<IapPurchase> get purchaseUpdates => const Stream.empty();

  @override
  Future<void> buy(IapProduct product) async {}

  @override
  Future<void> changeSubscription(IapProduct product) async {}

  @override
  Future<List<IapPurchase>> restorePurchases() async => const [];

  @override
  Future<void> completePurchase(IapPurchase purchase) async {}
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
  Future<LinkedProviderEntity> linkProvider({
    required String provider,
    required String idToken,
    String? authorizationCode,
  }) => throw UnimplementedError();

  @override
  Future<void> unlinkProvider(String provider) => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
  }) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
  @override
  Future<void> deleteAccount() => throw UnimplementedError();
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
