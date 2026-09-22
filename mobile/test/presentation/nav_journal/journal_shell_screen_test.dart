import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/journal_pin_screen.dart';
import 'package:lifelight/presentation/nav_journal/journal_shell_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

import '../../support/test_auth_bloc.dart';
import '../../core/analytics/fake_analytics_service.dart';

const _journalPinPlaceholderKey = ValueKey<String>('test.journalPinRoute');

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

  tearDown(sl.reset);


  testWidgets('unlocked gate renders the journal list in-tab', (tester) async {
    final gateBloc = _gateBloc(journalRepository: _FakeJournalRepository());
    addTearDown(gateBloc.close);
    sl.registerFactory<JournalListBloc>(
      () => JournalListBloc(_FakeJournalRepository()),
    );

    // The bloc has to be created and mounted (subscribed) *before* it
    // starts checking: `BlocConsumer`'s listener only fires on transitions
    // it was already subscribed for, matching the real
    // `BlocProvider(create: ...add(started()))` composition in production.
    await tester.pumpWidget(_harness(_router(), gateBloc));
    gateBloc.add(const JournalGateEvent.started());
    await tester.pumpAndSettle();

    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(find.byKey(_journalPinPlaceholderKey), findsNothing);
  });

  testWidgets('gate requiring a PIN pushes the full-screen journal-pin route', (
    tester,
  ) async {
    final gateBloc = _gateBloc(
      journalRepository: _FakeJournalRepository(
        getEntriesError: _needSetPinError,
      ),
    );
    addTearDown(gateBloc.close);

    await tester.pumpWidget(_harness(_router(), gateBloc));
    gateBloc.add(const JournalGateEvent.started());
    await tester.pumpAndSettle();

    // Q-8: PIN screens never render inline in the tab, only as the pushed
    // full-screen route.
    expect(find.byKey(NavJournalKey.listScreen), findsNothing);
    expect(find.byKey(_journalPinPlaceholderKey), findsOneWidget);
  });

  testWidgets(
    'back from the PIN gate returns home without reopening the gate',
    (tester) async {
      final journalRepository = _FakeJournalRepository(
        getEntriesError: _needSetPinError,
      );
      final gateBloc = _gateBloc(journalRepository: journalRepository);
      final pinBloc = _gateBloc(journalRepository: journalRepository)
        ..add(const JournalGateEvent.started());
      addTearDown(gateBloc.close);
      addTearDown(pinBloc.close);
      final router = _router(pinBloc: pinBloc);

      await tester.pumpWidget(_harness(router, gateBloc));
      gateBloc.add(const JournalGateEvent.started());
      await tester.pumpAndSettle();

      expect(find.byKey(NavJournalKey.pinScreen), findsOneWidget);
      await tester.tap(find.byKey(NavJournalKey.pinBackButton));
      // Bounded pumps, not pumpAndSettle: popping back leaves the shell on
      // its in-tab placeholder, whose AppCircularProgress repeats forever, so
      // the tree never goes quiet and pumpAndSettle times out. Same reason as
      // the last spec in this file.
      //
      // 20 frames is well past the pop transition, which is also what makes
      // "without reopening the gate" a real assertion: a shell that re-pushed
      // the route would have done so within this window.
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 32));
      }

      expect(router.routeInformationProvider.value.uri.path, Routes.home);
      expect(find.byKey(NavJournalKey.pinScreen), findsNothing);
    },
  );

  testWidgets('returning unlocked from the pushed route shows the list', (
    tester,
  ) async {
    final journalRepository = _FakeJournalRepository(
      getEntriesError: _needSetPinError,
    );
    final gateBloc = _gateBloc(journalRepository: journalRepository);
    addTearDown(gateBloc.close);
    sl.registerFactory<JournalListBloc>(
      () => JournalListBloc(journalRepository),
    );
    final router = _router();

    await tester.pumpWidget(_harness(router, gateBloc));
    gateBloc.add(const JournalGateEvent.started());
    await tester.pumpAndSettle();
    expect(find.byKey(_journalPinPlaceholderKey), findsOneWidget);

    // The pushed screen would have unlocked the session; simulate it
    // resolving before the pop, then pop back into the shell.
    journalRepository.getEntriesError = null;
    router.pop();
    // Bounded pumps rather than pumpAndSettle: the shell re-probes the gate on
    // return, and the list it then renders drives its own load, so the tree
    // does not reliably go quiet.
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    // The shell re-probed on return and the gate reports an unlocked session.
    expect(gateBloc.state, isA<JournalGateUnlocked>());

    // One pop is enough. The shell awaits its re-probe before acting on the
    // result, so it no longer pushes a second copy of the route while the
    // pre-pop state is still current — see `journal_shell_double_push_test`.
    expect(find.byKey(_journalPinPlaceholderKey), findsNothing);
    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
  });

  testWidgets('a gate already needing a PIN before the tab mounts still '
      'reaches the pin route', (tester) async {
    final gateBloc = _gateBloc(
      journalRepository: _FakeJournalRepository(
        getEntriesError: _needSetPinError,
      ),
    );
    addTearDown(gateBloc.close);

    // Production order, not the test-friendly one: JournalGateBloc lives on
    // the Home ShellRoute and probes when the shell is built, while the
    // journal tab mounts later — often after the gate has already settled.
    // A BlocConsumer listener only fires on transitions it was subscribed
    // for, so a shell that relies on the listener alone would sit on its
    // spinner forever here.
    gateBloc.add(const JournalGateEvent.started());
    // Drain the bloc's own async work before mounting. A bare
    // `Future.delayed` would hang: inside testWidgets it is scheduled on the
    // fake async zone, which only advances when the tester pumps.
    await gateBloc.stream.firstWhere((s) => s is! JournalGateChecking);

    await tester.pumpWidget(_harness(_router(), gateBloc));
    // Bounded pumps, not pumpAndSettle: the in-tab placeholder is an
    // indeterminate spinner, so the tree never goes quiet while it shows.
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    expect(find.byKey(_journalPinPlaceholderKey), findsOneWidget);
  });

  testWidgets('entering the tab pushes the PIN route exactly once', (
    tester,
  ) async {
    final pushes = <String>[];
    final gateBloc = _gateBloc(
      journalRepository: _FakeJournalRepository(
        getEntriesError: _needSetPinError,
      ),
    );
    addTearDown(gateBloc.close);

    // Production order: the gate lives on the Home ShellRoute and probes when
    // that shell builds, so it has usually settled before the journal tab
    // mounts. Both the post-frame callback in `initState` and the
    // `BlocConsumer` listener then see a PIN-required state.
    gateBloc.add(const JournalGateEvent.started());
    await gateBloc.stream.firstWhere((s) => s is! JournalGateChecking);

    await tester.pumpWidget(
      _harness(_router(onPinRouteBuilt: () => pushes.add('pin')), gateBloc),
    );
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    // One tap on the tab must not stack two PIN screens: popping the top one
    // would reveal a second, which reads as the back button doing nothing.
    expect(pushes, ['pin']);
  });
}

final _needSetPinError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'VAL-001', meta: {'reason': 'journal_pin_required'}),
  ),
);

JournalGateBloc _gateBloc({required IJournalRepository journalRepository}) =>
    JournalGateBloc(
      journalRepository,
      _FakeSocialAuthService(),
      _FakeAuthRepository(),
      TestAuthBloc(),
      LocalAuthSessionStore(_InMemorySecureStore()),
      FakeAnalyticsService(),
    );

GoRouter _router({JournalGateBloc? pinBloc, VoidCallback? onPinRouteBuilt}) =>
    GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, state) =>
          Scaffold(body: JournalShellScreen(goToPreviousPage: () {})),
    ),
    GoRoute(
      path: Routes.journalPin,
      builder: (context, state) {
        // Counts *route builds*, which is what a duplicate push produces —
        // `findsOneWidget` on the screen key cannot see a second copy stacked
        // underneath the first.
        onPinRouteBuilt?.call();
        return pinBloc == null
            ? const Scaffold(key: _journalPinPlaceholderKey)
            : BlocProvider.value(
                value: pinBloc,
                child: const JournalPinScreen(),
              );
      },
    ),
  ],
);

/// [JournalGateBloc] and [JournalListBloc] are provided by the Home
/// `ShellRoute` in production (the gate is shared with
/// `HomePageView`'s tab re-check); this harness supplies the same ancestor
/// relationship with caller-controlled instances where needed.
Widget _harness(GoRouter router, JournalGateBloc gateBloc) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MultiBlocProvider(
          providers: [
            BlocProvider<JournalGateBloc>.value(value: gateBloc),
            BlocProvider<JournalListBloc>(
              create: (_) => sl.isRegistered<JournalListBloc>()
                  ? sl<JournalListBloc>()
                  : JournalListBloc(_FakeJournalRepository()),
            ),
          ],
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({this.getEntriesError});

  ApiException? getEntriesError;

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    if (getEntriesError != null) throw getEntriesError!;
    return const JournalEntryPage(
      entries: [],
      page: 1,
      limit: 20,
      total: 0,
      totalPages: 0,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async => [];

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<void> resetPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) => throw UnimplementedError();

  @override
  Future<JournalEntry> createEntry({required String body, String? title}) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteEntry(String id) => throw UnimplementedError();

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();
}

final class _FakeSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(String provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
}

final class _FakeAuthRepository implements IAuthRepository {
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
