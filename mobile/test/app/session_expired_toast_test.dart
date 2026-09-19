import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/keys/app_toast_key.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';

import '../support/test_auth_bloc.dart';

/// The app owns what an unauthenticated state tells the user. A session the
/// backend rejected must say so; only a sign-out the user asked for may
/// confirm success.
void main() {
  testWidgets('explains an unavailable account for AUTH-001', (tester) async {
    final bloc = await _pumpApp(tester);

    await _signOut(tester, bloc, AppErrorCodeConstants.invalidSession);

    _expectToast(
      tester,
      'This account is no longer available. Please sign in again.',
      AppToastType.error,
    );
    await _dismissToast(tester);
  });

  testWidgets('explains an expired session for AUTH-006', (tester) async {
    final bloc = await _pumpApp(tester);

    await _signOut(tester, bloc, AppErrorCodeConstants.invalidRefreshToken);

    _expectToast(
      tester,
      'Your session has expired. Please sign in again.',
      AppToastType.error,
    );
    await _dismissToast(tester);
  });

  testWidgets('explains a revoked session for AUTH-009', (tester) async {
    final bloc = await _pumpApp(tester);

    await _signOut(tester, bloc, AppErrorCodeConstants.sessionRevoked);

    _expectToast(
      tester,
      'Your session has ended. Please sign in again.',
      AppToastType.error,
    );
    await _dismissToast(tester);
  });

  testWidgets('explains an expired session for a bare 401', (tester) async {
    final bloc = await _pumpApp(tester);

    await _signOut(tester, bloc, AppErrorCodeConstants.sessionExpiredReason);

    _expectToast(
      tester,
      'Your session has expired. Please sign in again.',
      AppToastType.error,
    );
    await _dismissToast(tester);
  });

  testWidgets('confirms success only when the user signed out', (tester) async {
    final bloc = await _pumpApp(tester);

    await _signOut(tester, bloc, AppErrorCodeConstants.logoutReason);

    _expectToast(
      tester,
      'You have been successfully logged out.',
      AppToastType.success,
    );
    await _dismissToast(tester);
  });

  testWidgets('stays silent when onboarding resets its own session', (
    tester,
  ) async {
    final bloc = await _pumpApp(tester);

    await _signOut(tester, bloc, AppErrorCodeConstants.onboardingResetReason);

    expect(find.byKey(AppToastKey.message), findsNothing);
  });

  testWidgets('shows one toast for one dead session', (tester) async {
    // Parallel 401s all report the same dead session; the user must not be
    // told about it once per in-flight request.
    final bloc = await _pumpApp(tester);

    for (var i = 0; i < 3; i++) {
      bloc.emit(
        const AuthState.unauthenticated(
          reason: AppErrorCodeConstants.invalidRefreshToken,
        ),
      );
    }
    await _settleToast(tester);

    expect(find.byKey(AppToastKey.message), findsOneWidget);
    await _dismissToast(tester);
  });
}

Future<TestAuthBloc> _pumpApp(WidgetTester tester) async {
  final authBloc = TestAuthBloc();
  final languageBloc = testAppLanguageBloc();
  addTearDown(authBloc.close);
  addTearDown(languageBloc.close);

  await tester.pumpWidget(
    LifelightApp(
      authBloc: authBloc,
      appLanguageBloc: languageBloc,
      appLanguageManager: AppLanguageManager(),
      // Both the localized copy and the toast overlay are resolved from the
      // root navigator, so the harness has to route through the real key.
      routerConfig: GoRouter(
        navigatorKey: rootNavigatorKey,
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: SizedBox()),
          ),
        ],
      ),
    ),
  );
  languageBloc.add(const AppLanguageEvent.languageChanged('en'));
  await tester.pumpAndSettle();

  return authBloc;
}

Future<void> _signOut(
  WidgetTester tester,
  TestAuthBloc bloc,
  String reason,
) async {
  bloc.emit(AuthState.unauthenticated(reason: reason));
  await _settleToast(tester);
}

/// Delivers the state, runs the post-frame overlay insert, then builds it.
Future<void> _settleToast(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

/// Lets the toast's self-dismiss timer expire, so it does not outlive the test.
Future<void> _dismissToast(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 4));

void _expectToast(WidgetTester tester, String message, AppToastType type) {
  final label = tester.widget<Text>(find.byKey(AppToastKey.message));
  expect(label.data, message);

  // The glyph's tint is what distinguishes a failure from a confirmation, so
  // the right copy in success green would still be the wrong toast.
  final glyph = tester.widget<SvgPicture>(find.byKey(AppToastKey.icon));
  expect(
    glyph.colorFilter,
    ColorFilter.mode(type.accentColor, BlendMode.srcIn),
    reason: 'a rejected session must not be styled as a success',
  );
}
