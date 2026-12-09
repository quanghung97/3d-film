import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/keys/app_ornamental_dialog_key.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:astara/presentation/login/login_screen.dart';
import 'package:astara/presentation/login/keys/login_keys.dart';

import '../../visual/ui_evidence_capture.dart';
import '../../support/test_auth_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    view.padding = const FakeViewPadding();
    view.viewPadding = const FakeViewPadding();
    addTearDown(view.reset);
  });

  registerWelcomeJourney();

  testWidgets('requests tracking on active login display only once', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    var requests = 0;
    const channel = MethodChannel('app_tracking_transparency');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'requestTrackingAuthorization') {
        requests++;
        return 2;
      }
      return 0;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    final bloc = _loginBlocWithError(
      const AppFailure(AppFailureReason.unknown),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    await tester.pump();
    expect(requests, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(requests, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 600));
    expect(requests, 1);
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('welcome content starts below the top safe area', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(top: 59, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    final bloc = _loginBlocWithError(
      const AppFailure(AppFailureReason.unknown),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final root = tester.element(find.byKey(LoginKey.captureBoundary));
      final images = <ImageProvider>[
        Assets.images.imageWelcomeBackground.provider(),
        Assets.images.imageWelcomeHero.provider(),
      ];
      for (final image in images) {
        await precacheImage(image, root);
      }
    });
    await tester.pump();
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        LoginKey.captureBoundary,
        screen: 'login',
        state: 'safe-area',
        locale: 'en',
        theme: 'western',
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(LoginKey.welcomeHero)).dy,
      greaterThanOrEqualTo(59 + 24),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not show a toast for a cancelled sign-in', (tester) async {
    final loginBloc = _loginBlocWithError(
      const AppFailure(AppFailureReason.cancelled),
    );
    addTearDown(loginBloc.close);

    await tester.pumpWidget(_harness(loginBloc));
    loginBloc.add(
      const LoginEvent.socialRequested(
        provider: SocialAuthProvider.google,
        language: 'en',
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(AppToast), findsNothing);
  });

  testWidgets('shows a toast for a real login failure', (tester) async {
    final loginBloc = _loginBlocWithError(
      const AppFailure(AppFailureReason.internalServerError),
    );
    addTearDown(loginBloc.close);

    await tester.pumpWidget(_harness(loginBloc));
    loginBloc.add(
      const LoginEvent.socialRequested(
        provider: SocialAuthProvider.google,
        language: 'en',
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(AppToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('shows no toast when the user cancels the provider sheet', (
    tester,
  ) async {
    final loginBloc = _loginBlocWithRawError(
      const SocialSignInCancelledException(),
    );
    addTearDown(loginBloc.close);

    await tester.pumpWidget(_harness(loginBloc));
    loginBloc.add(
      const LoginEvent.socialRequested(
        provider: SocialAuthProvider.google,
        language: 'en',
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(AppToast), findsNothing);
  });

  testWidgets('shows a toast when the provider SDK itself fails', (
    tester,
  ) async {
    // A misconfigured native SDK used to be swallowed as a client error,
    // leaving the spinner to vanish with no explanation at all.
    final loginBloc = _loginBlocWithRawError(
      StateError('Google sign-in returned no id token'),
    );
    addTearDown(loginBloc.close);

    await tester.pumpWidget(_harness(loginBloc));
    loginBloc.add(
      const LoginEvent.socialRequested(
        provider: SocialAuthProvider.google,
        language: 'en',
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(AppToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('confirmed reactivation adopts the returned account', (
    tester,
  ) async {
    final repository = _RecoverableAuthRepository()
      ..succeedOnReactivation = true;
    final login = LoginBloc(
      _SuccessfulSocialAuthService(),
      repository,
      const NoopAnalyticsService(),
    );
    final auth = TestAuthBloc();
    addTearDown(login.close);
    addTearDown(auth.close);
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(value: auth, child: _harness(login)),
    );
    login.add(
      const LoginEvent.socialRequested(
        provider: SocialAuthProvider.google,
        language: 'en',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(LoginKey.reactivateAccount));
    await tester.pumpAndSettle();
    expect(repository.choices, [false, true]);
    expect(
      auth.dispatchedEvents.whereType<AuthLoginSucceeded>().single.user.id,
      'reactivated-user',
    );
    expect(find.byKey(LoginKey.reactivationDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final reactivate in [false, true]) {
    testWidgets(
      'pending deletion dialog asks before reactivating: $reactivate',
      (tester) async {
        final repository = _RecoverableAuthRepository();
        final bloc = LoginBloc(
          _SuccessfulSocialAuthService(),
          repository,
          const NoopAnalyticsService(),
        );
        addTearDown(bloc.close);
        await tester.pumpWidget(_harness(bloc));
        bloc.add(
          const LoginEvent.socialRequested(
            provider: SocialAuthProvider.google,
            language: 'en',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(LoginKey.reactivationDialog), findsOneWidget);
        expect(repository.choices, [false]);
        await tester.runAsync(
          () => precacheImage(
            tester
                .widget<Image>(find.byKey(AppOrnamentalDialogKey.artwork))
                .image,
            tester.element(find.byKey(LoginKey.reactivationDialog)),
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            LoginKey.captureBoundary,
            screen: 'login-reactivation',
            state: 'after-awaiting-choice-$reactivate',
            locale: 'en',
            theme: 'western',
          ),
        );
        final description = tester.widget<Text>(
          find.byKey(LoginKey.reactivationDescription),
        );
        expect(description.data, contains('30-day countdown'));
        _expectBalancedRecoveryCard(tester);
        // Let the confirmed request fail deliberately: this checks the choice
        // without needing the app-wide auth router in this component fixture.
        await tester.ensureVisible(
          find.byKey(
            reactivate ? LoginKey.reactivateAccount : LoginKey.keepDeletion,
          ),
        );
        await tester.tap(
          find.byKey(
            reactivate ? LoginKey.reactivateAccount : LoginKey.keepDeletion,
          ),
        );
        await tester.pumpAndSettle();
        expect(repository.choices, reactivate ? [false, true] : [false]);
        expect(find.byKey(LoginKey.reactivationDialog), findsNothing);
        await tester.pump(const Duration(seconds: 4));
      },
    );
  }

  testWidgets(
    'Vietnamese recovery choices fit a narrow phone with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      final bloc = LoginBloc(
        _SuccessfulSocialAuthService(),
        _RecoverableAuthRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(
        _harness(
          bloc,
          locale: const Locale('vi'),
          textScaler: const TextScaler.linear(1.3),
        ),
      );
      bloc.add(
        const LoginEvent.socialRequested(
          provider: SocialAuthProvider.google,
          language: 'vi',
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => precacheImage(
          tester
              .widget<Image>(find.byKey(AppOrnamentalDialogKey.artwork))
              .image,
          tester.element(find.byKey(LoginKey.reactivationDialog)),
        ),
      );
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(LoginKey.reactivationDescription)).data,
        contains('30 ngày'),
      );
      expect(find.byKey(LoginKey.reactivateAccount), findsOneWidget);
      _expectBalancedRecoveryCard(tester, allowScroll: true);
      await tester.ensureVisible(find.byKey(LoginKey.keepDeletion));
      await tester.pumpAndSettle();
      final card = tester.getRect(find.byKey(AppOrnamentalDialogKey.surface));
      final secondary = tester.getRect(find.byKey(LoginKey.keepDeletion));
      expect(card.bottom - secondary.bottom, inInclusiveRange(44, 72));
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          LoginKey.captureBoundary,
          screen: 'login-reactivation',
          state: 'after-narrow-text1.3x',
          locale: 'vi',
          theme: 'western',
        ),
      );
      await tester.tap(find.byKey(LoginKey.keepDeletion));
      await tester.pumpAndSettle();
      expect(find.byKey(LoginKey.reactivationDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (viewport, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(844, 390), 1.0),
    (const Size(768, 1024), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    testWidgets('recovery card keeps both actions reachable at '
        '${viewport.width}x${viewport.height} text $scale', (tester) async {
      tester.view.physicalSize = viewport;
      final bloc = LoginBloc(
        _SuccessfulSocialAuthService(),
        _RecoverableAuthRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(
        _harness(
          bloc,
          locale: const Locale('vi'),
          textScaler: TextScaler.linear(scale),
        ),
      );
      bloc.add(
        const LoginEvent.socialRequested(
          provider: SocialAuthProvider.google,
          language: 'vi',
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => precacheImage(
          tester
              .widget<Image>(find.byKey(AppOrnamentalDialogKey.artwork))
              .image,
          tester.element(find.byKey(LoginKey.reactivationDialog)),
        ),
      );
      await tester.pump();
      final card = tester.getRect(find.byKey(AppOrnamentalDialogKey.surface));
      expect(card.width, lessThanOrEqualTo(353));
      expect(card.top, greaterThanOrEqualTo(16));
      expect(card.bottom, lessThanOrEqualTo(viewport.height - 16));
      _expectBalancedRecoveryCard(tester, allowScroll: true);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          LoginKey.captureBoundary,
          screen: 'login-reactivation',
          state: 'after-adaptive-card-top-text${scale}x',
          locale: 'vi',
          theme: 'western',
        ),
      );
      for (final key in [LoginKey.reactivateAccount, LoginKey.keepDeletion]) {
        await tester.ensureVisible(find.byKey(key));
        await tester.pumpAndSettle();
        expect(card.contains(tester.getCenter(find.byKey(key))), isTrue);
      }
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          LoginKey.captureBoundary,
          screen: 'login-reactivation',
          state: 'after-adaptive-card-actions-text${scale}x',
          locale: 'vi',
          theme: 'western',
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(LoginKey.keepDeletion));
      await tester.pumpAndSettle();
      expect(find.byKey(LoginKey.reactivationDialog), findsNothing);
    });
  }

  for (final locale in const [Locale('en'), Locale('vi')]) {
    testWidgets(
      'welcome title uses semantic typography without overflow in ${locale.languageCode}',
      (tester) async {
        final view =
            TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
        view.physicalSize = const Size(320, 700);
        final loginBloc = _loginBlocWithError(
          const AppFailure(AppFailureReason.unknown),
        );
        addTearDown(loginBloc.close);

        await tester.pumpWidget(
          _harness(
            loginBloc,
            locale: locale,
            textScaler: const TextScaler.linear(2),
          ),
        );
        await tester.pumpAndSettle();

        final titleFinder = find.byKey(LoginKey.welcomeTitle);
        final title = tester.widget<Text>(titleFinder);
        final context = tester.element(titleFinder);
        expect(
          title.style,
          AppTypography.of(context).title.displayRegular.copyWith(
            color: context.appColors.text.onOverlay,
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

void registerWelcomeJourney() {
  testWidgets('welcome shows the designed social actions and subtitle', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('app_tracking_transparency');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => 3,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 44, bottom: 32);
    tester.view.viewPadding = const FakeViewPadding(top: 44, bottom: 32);
    addTearDown(tester.view.reset);
    final bloc = _loginBlocWithError(
      const AppFailure(AppFailureReason.unknown),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();
    expect(find.byKey(LoginKey.welcomeSubtitle), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(LoginKey.welcomeSubtitle))
          .textSpan!
          .toPlainText(),
      'Understand yourself at such level  that\nyou have never been experienced',
    );
    for (final key in [
      LoginKey.appleButton,
      LoginKey.googleButton,
      LoginKey.facebookButton,
    ]) {
      expect(find.byKey(key), findsOneWidget);
      expect(tester.getSize(find.byKey(key)).height, closeTo(52, 0.1));
    }
    expect(
      tester.getSize(find.byKey(LoginKey.welcomeHero)).height,
      closeTo(364.4, 1),
    );
    await tester.runAsync(() async {
      final root = tester.element(find.byKey(LoginKey.captureBoundary));
      await precacheImage(
        Assets.images.imageWelcomeBackground.provider(),
        root,
      );
      await precacheImage(Assets.images.imageWelcomeHero.provider(), root);
    });
    await tester.pump();
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        LoginKey.captureBoundary,
        screen: 'login',
        state: 'welcome-ios',
        locale: 'en',
        theme: 'western',
      ),
    );
    await tester.tap(find.byKey(LoginKey.googleButton));
    await tester.pumpAndSettle();
    expect(bloc.state.status, AppBlocStatus.failure);
    await tester.pump(const Duration(seconds: 3));
    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();
    expect(find.byKey(LoginKey.welcomeSubtitle), findsOneWidget);
    expect(
      tester.getSize(find.byKey(LoginKey.googleButton)).height,
      closeTo(52 * 700 / 844, 1),
    );
    expect(tester.takeException(), isNull);
    debugDefaultTargetPlatformOverride = null;
  });
}

void _expectBalancedRecoveryCard(
  WidgetTester tester, {
  bool allowScroll = false,
}) {
  final card = tester.getRect(find.byKey(AppOrnamentalDialogKey.surface));
  final title = tester.getRect(find.byKey(LoginKey.reactivationTitleViewport));
  final titleText = tester.getRect(find.byKey(LoginKey.reactivationTitle));
  expect(titleText.top, greaterThanOrEqualTo(title.top));
  expect(titleText.bottom, lessThanOrEqualTo(title.bottom));
  final primary = tester.getRect(find.byKey(LoginKey.reactivateAccount));
  final secondary = tester.getRect(find.byKey(LoginKey.keepDeletion));
  final dividerY = card.top + 252 * card.width / 712;
  final description = tester.getRect(
    find.byKey(LoginKey.reactivationDescription),
  );
  expect(title.bottom, lessThanOrEqualTo(dividerY - 8));
  expect(
    title.top,
    greaterThanOrEqualTo(card.top + 104 * card.width / 712 - 0.01),
  );
  expect(description.top, greaterThanOrEqualTo(dividerY + 12));
  if (!allowScroll) {
    expect(card.bottom - secondary.bottom, inInclusiveRange(44, 72));
    expect(secondary.bottom, lessThan(card.bottom));
  }
  expect(primary.left - card.left, greaterThanOrEqualTo(28));
  expect(primary.right, lessThanOrEqualTo(card.right - 28));
  expect(tester.takeException(), isNull);
}

Widget _harness(
  LoginBloc loginBloc, {
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => RepaintBoundary(
      key: LoginKey.captureBoundary,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child!,
      ),
    ),
    home: BlocProvider.value(value: loginBloc, child: const LoginScreen()),
  ),
);

LoginBloc _loginBlocWithError(AppFailure error) =>
    _loginBlocWithRawError(error);

LoginBloc _loginBlocWithRawError(Object error) => LoginBloc(
  _FailingSocialAuthService(error),
  _UnusedAuthRepository(),
  const NoopAnalyticsService(),
);

final class _SuccessfulSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) async =>
      const SocialSignInResult(idToken: 'verified-token-fixture');
  @override
  Future<void> signOut() async {}
}

final class _RecoverableAuthRepository implements IAuthRepository {
  bool succeedOnReactivation = false;
  final choices = <bool>[];
  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) async {
    choices.add(reactivateAccount);
    if (reactivateAccount && succeedOnReactivation) {
      return const UserEntity(
        id: 'reactivated-user',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
      );
    }
    throw AppFailure(
      reactivateAccount
          ? AppFailureReason.network
          : AppFailureReason.accountReactivationRequired,
    );
  }

  @override
  Future<void> logout() async {}
}

final class _FailingSocialAuthService implements ISocialAuthService {
  const _FailingSocialAuthService(this.error);

  final Object error;

  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      Future.error(error);

  @override
  Future<void> signOut() async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<void> logout() => throw UnimplementedError();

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
