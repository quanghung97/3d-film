import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_shell_screen.dart';

import '../../support/test_auth_bloc.dart';
import '../../core/analytics/fake_analytics_service.dart';

/// Counts how many times the PIN route was *built*, which is what a duplicate
/// push produces — a `findsOneWidget` on the screen key cannot see a second
/// copy stacked underneath the first.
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

  testWidgets('entering the tab pushes the PIN route exactly once', (
    tester,
  ) async {
    final pushes = <int>[];
    final gateBloc = _gateBloc(
      journalRepository: _FakeJournalRepository(
        getEntriesError: _needSetPinError,
      ),
    );
    addTearDown(gateBloc.close);

    // Production order: the gate lives on the Home ShellRoute and probes when
    // that shell builds, so it has usually settled before the journal tab
    // mounts. `initState`'s post-frame callback and the `BlocConsumer`
    // listener then both observe a PIN-required state.
    gateBloc.add(const JournalGateEvent.started());
    await gateBloc.stream.firstWhere((s) => s is! JournalGateChecking);

    await tester.pumpWidget(
      _harness(
        gateBloc,
        pushes,
        // Production wires one backend: a locked journal fails the gate probe
        // *and* the list read underneath it, so both would push.
        listRepository: _FakeJournalRepository(
          getEntriesError: _needSetPinError,
        ),
      ),
    );
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    // One tap on the tab must not stack two PIN screens: popping the top one
    // would reveal a second, which reads as the back button doing nothing.
    expect(pushes.length, 1);
  });

  testWidgets('a gate that settles after the tab mounts still pushes once', (
    tester,
  ) async {
    final pushes = <int>[];
    final gateBloc = _gateBloc(
      journalRepository: _FakeJournalRepository(
        getEntriesError: _needSetPinError,
      ),
    );
    addTearDown(gateBloc.close);

    // The other order: the tab is already mounted and subscribed when the
    // probe resolves, so the listener fires for the transition itself.
    await tester.pumpWidget(_harness(gateBloc, pushes));
    gateBloc.add(const JournalGateEvent.started());
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    expect(pushes.length, 1);
  });

  testWidgets('popping the PIN route while still locked does not stack a '
      'second copy', (tester) async {
    final pushes = <int>[];
    final repository = _FakeJournalRepository(
      getEntriesError: _needSetPinError,
    );
    final gateBloc = _gateBloc(journalRepository: repository);
    addTearDown(gateBloc.close);

    final router = _routerFor(pushes);
    await tester.pumpWidget(_harnessWith(router, gateBloc));
    gateBloc.add(const JournalGateEvent.started());
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
    expect(pushes.length, 1, reason: 'entering the tab pushes once');

    // The user sets a PIN on the pushed screen and pops back. The session is
    // unlocked now, so the shell must land on the list — not re-push.
    repository.getEntriesError = null;
    router.pop();
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    // `_openPinGate`'s `await context.push(...)` resolves on this pop, and it
    // re-probes rather than trusting the pre-pop state — so nothing should be
    // pushed a second time.
    expect(pushes.length, 1);
  });

  testWidgets('swiping back from the PIN route while still locked does not '
      'stack a second copy', (tester) async {
    final pushes = <int>[];
    final repository = _FakeJournalRepository(
      getEntriesError: _needSetPinError,
    );
    final gateBloc = _gateBloc(journalRepository: repository);
    addTearDown(gateBloc.close);

    final router = _routerFor(pushes);
    await tester.pumpWidget(
      _harnessWith(router, gateBloc, listRepository: repository),
    );
    gateBloc.add(const JournalGateEvent.started());
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
    expect(pushes.length, 1, reason: 'entering the tab pushes once');

    // An iOS edge-swipe pops with no result — unlike the back button, which
    // pops `false` and routes home. The session is still locked.
    router.pop();
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    expect(pushes.length, 1);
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

GoRouter _routerFor(List<int> pushes) => GoRouter(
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
          pushes.add(pushes.length);
          return const Scaffold(body: Text('pin'));
        },
      ),
    ],
);

Widget _harness(
  JournalGateBloc gateBloc,
  List<int> pushes, {
  IJournalRepository? listRepository,
}) => _harnessWith(
  _routerFor(pushes),
  gateBloc,
  listRepository: listRepository,
);

Widget _harnessWith(
  GoRouter router,
  JournalGateBloc gateBloc, {
  IJournalRepository? listRepository,
}) {
  return ScreenUtilPlusInit(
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
            create: (_) =>
                JournalListBloc(listRepository ?? _FakeJournalRepository())
                  ..add(const JournalListEvent.started()),
          ),
        ],
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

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
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _FakeAuthRepository implements IAuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _InMemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
