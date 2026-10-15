import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/journal_list_screen.dart';
import 'package:lifelight/presentation/nav_journal/journal_shell_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// The shell renders the journal tab's body; it no longer decides anything.
///
/// The PIN gate moved out of this widget: `home_page_view.dart` selects the
/// tab, runs the status probe and shows the PIN popup above it, then feeds the
/// outcome back down as these three flags. The route-pushing behaviour the
/// earlier revision of this suite asserted is gone with it — the popup specs
/// live in `test/presentation/home/home_screen_test.dart`.
/// The month the Calendar shows above the journal.
final _month = DateTime(2026, 10);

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
    sl.registerFactory<JournalListBloc>(
      () => JournalListBloc(_FakeJournalRepository()),
    );
  });

  tearDown(sl.reset);

  testWidgets('before any visit has loaded it builds no journal content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        JournalShellScreen(
          authorized: false,
          concealed: false,
          hasLoaded: false,
          child: JournalListScreen(month: _month),
        ),
      ),
    );
    await tester.pump();

    // The list must not be constructed on a first, unauthenticated entry:
    // mounting `JournalListScreen` would let its `initState` fetch entries
    // before the PIN has been accepted.
    expect(find.byKey(NavJournalKey.shellLoading), findsOneWidget);
    expect(find.byKey(NavJournalKey.listScreen), findsNothing);
  });

  testWidgets('an authorized, unconcealed visit renders the list', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        JournalShellScreen(
          authorized: true,
          concealed: false,
          hasLoaded: true,
          child: JournalListScreen(month: _month),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(find.byKey(NavJournalKey.shellLoading), findsNothing);
  });

  testWidgets('a concealed visit keeps the loaded list but withholds pointers '
      'and semantics', (tester) async {
    await tester.pumpWidget(
      _harness(
        JournalShellScreen(
          authorized: false,
          concealed: true,
          hasLoaded: true,
          child: JournalListScreen(month: _month),
        ),
      ),
    );
    await tester.pump();

    // Re-authenticating mid-visit keeps what was already on screen rather than
    // dumping the user into an empty tab. The blur is presentation only; the
    // pointer and semantics barriers are what actually withhold the content,
    // so they are what this asserts.
    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(find.byType(IgnorePointer), findsAtLeastNWidgets(1));
    expect(find.byType(ExcludeSemantics), findsAtLeastNWidgets(1));
  });

  testWidgets('a concealed visit that never loaded still shows no content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        JournalShellScreen(
          authorized: false,
          concealed: true,
          hasLoaded: false,
          child: JournalListScreen(month: _month),
        ),
      ),
    );
    await tester.pump();

    // Backgrounding during the very first visit has nothing to blur, and must
    // not take that as a reason to build the list.
    expect(find.byKey(NavJournalKey.shellLoading), findsOneWidget);
    expect(find.byKey(NavJournalKey.listScreen), findsNothing);
  });

  testWidgets('concealing and reopening keeps the loaded list mounted', (
    tester,
  ) async {
    final authorized = ValueNotifier(false);
    final loaded = ValueNotifier(false);
    final repository = _FakeJournalRepository();
    addTearDown(authorized.dispose);
    addTearDown(loaded.dispose);
    await tester.pumpWidget(
      _harness(
        ListenableBuilder(
          listenable: Listenable.merge([authorized, loaded]),
          builder: (context, _) => JournalShellScreen(
            authorized: authorized.value,
            concealed: !authorized.value,
            hasLoaded: loaded.value,
            child: JournalListScreen(month: _month),
          ),
        ),
        repository: repository,
      ),
    );
    await tester.pump();
    expect(repository.getEntriesCalls, 0);

    loaded.value = true;
    authorized.value = true;
    await tester.pump();
    await tester.pump();
    expect(repository.getEntriesCalls, 1);

    authorized.value = false;
    await tester.pump();
    await tester.pump();
    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(
      repository.getEntriesCalls,
      1,
      reason: 'concealment must not remount and re-read the list',
    );

    authorized.value = true;
    await tester.pump();
    await tester.pump();
    expect(repository.getEntriesCalls, 1);
  });

  testWidgets('authorized but concealed withholds the content', (tester) async {
    await tester.pumpWidget(
      _harness(
        JournalShellScreen(
          authorized: true,
          concealed: true,
          hasLoaded: true,
          child: JournalListScreen(month: _month),
        ),
      ),
    );
    await tester.pump();

    // Leaving the tab conceals before the lock request resolves, so authorized
    // and concealed overlap. Concealment has to win, or the app switcher would
    // capture readable journal content.
    expect(find.byType(IgnorePointer), findsAtLeastNWidgets(1));
    expect(find.byType(ExcludeSemantics), findsAtLeastNWidgets(1));
  });
}

Widget _harness(Widget child, {IJournalRepository? repository}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Production provides this on the Home shell, above the tab bodies, so
        // the list can read it as soon as the shell decides to build it.
        home: BlocProvider<JournalListBloc>(
          create: (_) =>
              JournalListBloc(repository ?? _FakeJournalRepository()),
          child: Scaffold(body: child),
        ),
      ),
    );

final class _FakeJournalRepository implements IJournalRepository {
  int getEntriesCalls = 0;

  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async => DateTime.now().toUtc();

  @override
  Future<void> lock() async {}

  @override
  Future<JournalPinStatus> getPinStatus() async =>
      const JournalPinStatus(set: true, unlocked: true);

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    getEntriesCalls++;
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
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) => throw UnimplementedError();

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) => throw UnimplementedError();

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
