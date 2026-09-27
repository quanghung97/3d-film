import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:lifelight/presentation/login/login_screen.dart';
import 'package:lifelight/presentation/login/keys/login_keys.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('does not show a toast for client login errors', (tester) async {
    final loginBloc = _loginBlocWithError(
      ApiException.customError(errorMessage: 'Sign-in canceled'),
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

  testWidgets('shows a toast for non-client login errors', (tester) async {
    final loginBloc = _loginBlocWithError(
      ApiException.fromResponse(
        const ApiResponse<dynamic>(
          success: false,
          message: 'Server error',
          error: ApiError(code: 'INTERNAL_SERVER_ERROR'),
        ),
      ),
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

  for (final locale in const [Locale('en'), Locale('vi')]) {
    testWidgets(
      'welcome title uses semantic typography without overflow in ${locale.languageCode}',
      (tester) async {
        final view =
            TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
        view.physicalSize = const Size(320, 700);
        final loginBloc = _loginBlocWithError(
          ApiException.customError(errorMessage: 'unused'),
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
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: child!,
    ),
    home: BlocProvider.value(value: loginBloc, child: const LoginScreen()),
  ),
);

LoginBloc _loginBlocWithError(ApiException error) =>
    _loginBlocWithRawError(error);

LoginBloc _loginBlocWithRawError(Object error) => LoginBloc(
  _FailingSocialAuthService(error),
  _UnusedAuthRepository(),
  LocalAuthSessionStore(_InMemorySecureStore()),
);

final class _FailingSocialAuthService implements ISocialAuthService {
  const _FailingSocialAuthService(this.error);

  final Object error;

  @override
  Future<SocialSignInResult> signIn(String provider) => Future.error(error);

  @override
  Future<void> signOut() async {}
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

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}
