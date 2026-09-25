import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/widgets/journal_pin_forgot_view.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

import '../../../support/test_auth_bloc.dart';

const _previousScreenKey = ValueKey<String>('test.previousScreen');

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 1400);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('offers one route into re-authentication, not the provider '
      'buttons themselves', (tester) async {
    final authBloc = TestAuthBloc();
    addTearDown(authBloc.close);

    await _pumpForgotView(tester, authBloc);

    // This view only explains the reset and hands off: the per-provider
    // buttons live on `JournalPinReauthScreen`, which this pushes. Asserting
    // them here would duplicate that screen's own suite and, more to the
    // point, would pass only if this view grew a second copy of them.
    expect(find.byKey(NavJournalKey.signInToResetButton), findsOneWidget);
    expect(find.byKey(NavJournalKey.reauthGoogleButton), findsNothing);
    expect(find.byKey(NavJournalKey.reauthFacebookButton), findsNothing);
    expect(authBloc.dispatchedEvents.whereType<AuthLoggedOut>(), isEmpty);
  });

  testWidgets('the back button returns to the previous screen', (tester) async {
    final authBloc = TestAuthBloc();
    addTearDown(authBloc.close);

    await _pumpForgotView(tester, authBloc);

    await tester.tap(find.byKey(NavJournalKey.pinBackButton));
    await tester.pumpAndSettle();

    // The route is gone, so the previous screen is showing again. Asserted on
    // the forgot view's own button rather than the previous screen's key,
    // which stays in the tree while merely covered.
    expect(find.byKey(NavJournalKey.signInToResetButton), findsNothing);
    expect(find.byKey(_previousScreenKey), findsOneWidget);
    // Backing out is not a sign-out: the user changed their mind about
    // resetting, and their session is untouched.
    expect(authBloc.dispatchedEvents.whereType<AuthLoggedOut>(), isEmpty);
  });
}

Future<void> _pumpForgotView(WidgetTester tester, TestAuthBloc authBloc) async {
  final router = GoRouter(
    // Keep the same root navigator setup as the app route while exercising
    // the local-context localization lookup used by the view.
    navigatorKey: rootNavigatorKey,
    initialLocation: '/previous',
    routes: [
      GoRoute(
        path: '/previous',
        builder: (context, state) => Scaffold(
          key: _previousScreenKey,
          body: Center(
            child: TextButton(
              key: const ValueKey<String>('test.openForgot'),
              onPressed: () => context.push('/forgot'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/forgot',
        builder: (context, state) => const Scaffold(
          body: JournalPinForgotView(state: JournalGateReauth()),
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp.router(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const ValueKey<String>('test.openForgot')));
  await tester.pumpAndSettle();
}
