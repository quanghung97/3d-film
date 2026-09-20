import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/aha_moment_screen.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('a Pro onboarding Aha moment returns to Home after two seconds', (
    tester,
  ) async {
    _registerNotificationBadgeCubit();
    addTearDown(() => sl.unregister<NotificationBadgeCubit>());

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.screen), findsOneWidget);

    router.push(
      Routes.ahaMoment,
      extra: const AhaMomentRouteArgs(openPaywallAfterDelay: false),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1999));
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(find.byKey(AhaMomentKey.screen), findsNothing);
    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, Routes.home);
  });

  testWidgets(
    'a free onboarding Aha moment opens Paywall after two seconds and Continue Free reaches Home',
    (tester) async {
      await sl.reset();
      sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
      _registerNotificationBadgeCubit();
      addTearDown(sl.reset);

      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(router, authBloc));
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pumpAndSettle();

      router.push(
        Routes.ahaMoment,
        extra: const AhaMomentRouteArgs(openPaywallAfterDelay: true),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 1999));
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsOneWidget);

      await tester.tap(find.byKey(PaywallKey.continueWithFreeButton));
      await tester.pumpAndSettle();

      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
      expect(find.byKey(AhaMomentKey.screen), findsNothing);
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, Routes.home);
    },
  );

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
        await _redirectFor(router, context, Routes.rectification),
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

    authBloc.setState(const AuthState.authenticated(_user));
    expect(
      await _redirectFor(router, context, _legacyAskReadReplyLocation),
      Routes.home,
    );
  });

  testWidgets('uses canonical conversation route contracts', (tester) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    authBloc.setState(const AuthState.authenticated(_user));

    expect(await _redirectFor(router, context, _conversationListPath), isNull);
    expect(await _redirectFor(router, context, _conversationDraftPath), isNull);
    expect(
      await _redirectFor(router, context, '/conversations/conversation-1'),
      isNull,
    );
    expect(
      await _redirectFor(
        router,
        context,
        '/conversations/conversation-1/extra',
      ),
      Routes.home,
    );
    expect(
      await _redirectFor(router, context, _legacyAskLetterListPath),
      Routes.home,
    );
    expect(
      await _redirectFor(router, context, _legacyAskPriestPath),
      Routes.home,
    );
  });

  testWidgets(
    'reaches concrete rectification Q&A/swap session locations without '
    'bouncing to Home',
    (tester) async {
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      final context = await _buildContext(tester);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      authBloc.setState(const AuthState.authenticated(_user));

      expect(await _redirectFor(router, context, _rectificationQaPath), isNull);
      expect(
        await _redirectFor(router, context, _rectificationSwapPath),
        isNull,
      );
      expect(
        await _redirectFor(router, context, '$_rectificationQaPath/extra'),
        Routes.home,
      );
      expect(
        await _redirectFor(router, context, '$_rectificationSwapPath/extra'),
        Routes.home,
      );
    },
  );
}

const _legacyAskReadReplyLocation = '/ask-read-reply/turn-1';
const _conversationListPath = '/conversations';
const _conversationDraftPath = '/conversations/new';
const _legacyAskLetterListPath = '/ask-letters';
const _legacyAskPriestPath = '/ask-the-priest';
const _rectificationQaPath = '/rectification/qa/session-1';
const _rectificationSwapPath = '/rectification/swap/session-1';

Widget _routerHarness(GoRouter router, AuthBloc authBloc) =>
    BlocProvider<AuthBloc>.value(
      value: authBloc,
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );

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

void _registerNotificationBadgeCubit() {
  sl.registerFactory<NotificationBadgeCubit>(
    () => NotificationBadgeCubit(_UnreadNotificationRepository()),
  );
}

const _redirectCases = <_RedirectCase>[
  _RedirectCase(AuthState.initial(), Routes.home, Routes.splash),
  _RedirectCase(AuthState.loading(), Routes.login, Routes.splash),
  _RedirectCase(AuthState.authenticated(_user), Routes.home, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.conversationDraft, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.paywall, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.componentAudit, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.rectification, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.onboarding, Routes.home),
  _RedirectCase(AuthState.unauthenticated(), Routes.onboarding, Routes.login),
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
    String? authorizationCode,
    String? fullName,
  }) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _UnreadNotificationRepository implements INotificationRepository {
  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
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
