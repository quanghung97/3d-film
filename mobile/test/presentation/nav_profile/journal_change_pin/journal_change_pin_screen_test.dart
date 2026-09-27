import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/journal_change_pin_screen.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

final _wrongCurrentPin = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'VAL-001', meta: {'reason': 'wrong_current_pin'}),
  ),
);

final _locked = ApiException.fromResponse(
  ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(
      code: 'AUTH-004',
      meta: {'lockedUntil': DateTime.utc(2026, 9, 22, 18).toIso8601String()},
    ),
  ),
);

/// Taps a full 6-digit PIN on the rendered keypad.
Future<void> _tapPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(
      find.byKey(NavProfileKey.changePinDigit(int.parse(digit))),
    );
    await tester.pump();
  }
}

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 1600);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('renders the Figma step-1 screen: current-PIN copy and the '
      'unlock hint', (tester) async {
    await _pumpScreen(tester, repo: _FakeJournalRepository());
    final l10n = _l10nOf(tester);

    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalChangePinCurrentStep,
    );
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinDescription)).data,
      l10n.journalChangePinCurrentDescription,
    );
    // Figma `601:9624` — the hint sits under the keypad on all three steps.
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinHint)).data,
      l10n.journalPinRequiredHint,
    );
    expect(find.byKey(NavProfileKey.changePinBackButton), findsOneWidget);
  });

  testWidgets('walks the three steps with the Figma copy for each', (
    tester,
  ) async {
    final repo = _FakeJournalRepository();
    await _pumpScreen(tester, repo: repo);
    final l10n = _l10nOf(tester);

    await _tapPin(tester, '123456');
    // Figma `601:9480` — step 2 reuses the set-PIN copy verbatim.
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalPinSetupTitle,
    );
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinDescription)).data,
      l10n.journalPinSetupDescription,
    );

    await _tapPin(tester, '654321');
    // Figma `860:9221`.
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalPinConfirmTitle,
    );
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinDescription)).data,
      l10n.journalPinConfirmDescription,
    );

    await _tapPin(tester, '654321');
    await tester.pumpAndSettle();

    expect(repo.changePinCalls, [('123456', '654321', '654321')]);
  });

  testWidgets('shows the success dialog and pops on Done', (tester) async {
    await _pumpScreen(tester, repo: _FakeJournalRepository());

    await _tapPin(tester, '123456');
    await _tapPin(tester, '654321');
    await _tapPin(tester, '654321');
    await tester.pumpAndSettle();

    // Figma `601:9760` — an ornamental dialog over Profile, not a toast.
    expect(find.byKey(NavProfileKey.changePinSuccessModal), findsOneWidget);

    await tester.tap(find.byKey(NavProfileKey.changePinSuccessCta));
    await tester.pumpAndSettle();

    // Dismissing the dialog leaves the flow entirely: the user is back on
    // Profile, not on a spent PIN screen.
    expect(find.byKey(NavProfileKey.changePinScreen), findsNothing);
    expect(find.byKey(_profileScreenKey), findsOneWidget);
  });

  testWidgets('shows the mismatch error and returns to the new-PIN step', (
    tester,
  ) async {
    final repo = _FakeJournalRepository();
    await _pumpScreen(tester, repo: repo);

    await _tapPin(tester, '123456');
    await _tapPin(tester, '654321');
    await _tapPin(tester, '000000');
    await tester.pump();

    final l10n = _l10nOf(tester);
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinError)).data,
      l10n.journalChangePinMismatchError,
    );
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalPinSetupTitle,
    );
    expect(repo.changePinCalls, isEmpty);
  });

  testWidgets('shows the wrong-current-PIN error from the backend', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(changePinError: _wrongCurrentPin);
    await _pumpScreen(tester, repo: repo);

    await _tapPin(tester, '000000');
    await _tapPin(tester, '654321');
    await _tapPin(tester, '654321');
    await tester.pumpAndSettle();

    final l10n = _l10nOf(tester);
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinError)).data,
      l10n.journalChangePinWrongCurrentError,
    );
    // Back to step 1: a refused attempt retains nothing.
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.changePinTitle)).data,
      l10n.journalChangePinCurrentStep,
    );
  });

  testWidgets('a lockout replaces the keypad with a countdown in place', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      repo: _FakeJournalRepository(changePinError: _locked),
    );

    await _tapPin(tester, '000000');
    await _tapPin(tester, '654321');
    await _tapPin(tester, '654321');
    await tester.pump();

    // The user arrived from Settings, so routing them to the journal's own
    // locked screen would strand them in another feature. The countdown is
    // rendered here instead, and the keypad goes away: during the lockout the
    // backend refuses every guess, even a correct current PIN.
    expect(find.byKey(NavProfileKey.changePinLocked), findsOneWidget);
    expect(find.byKey(NavProfileKey.changePinKeypad), findsNothing);
    expect(find.byKey(NavProfileKey.changePinScreen), findsOneWidget);

    // Drain the bloc's 1s countdown timer so the binding sees no pending one.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('an already-locked journal shows the countdown before any '
      'digits are typed', (tester) async {
    await _pumpScreen(
      tester,
      repo: _FakeJournalRepository(getEntriesError: _locked),
    );
    await tester.pump();

    // The screen probes on open: without it the user would type all three
    // PINs before being told the lockout is still running.
    expect(find.byKey(NavProfileKey.changePinLocked), findsOneWidget);
    expect(find.byKey(NavProfileKey.changePinKeypad), findsNothing);

    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'status failure hides the keypad and retries with localized copy',
    (tester) async {
      final repo = _FakeJournalRepository(statusError: _wrongCurrentPin);
      await _pumpScreen(tester, repo: repo);
      final l10n = _l10nOf(tester);

      expect(find.byKey(NavProfileKey.changePinKeypad), findsNothing);
      expect(find.byKey(NavProfileKey.changePinIndicator), findsNothing);
      expect(
        tester
            .widget<Text>(find.byKey(NavProfileKey.changePinStatusError))
            .data,
        l10n.apiErrorGeneric,
      );
      expect(
        (tester
                    .widget<TextButton>(
                      find.byKey(NavProfileKey.changePinStatusRetry),
                    )
                    .child
                as Text)
            .data,
        l10n.journalRetryCta,
      );
      repo.statusError = null;
      await tester.tap(find.byKey(NavProfileKey.changePinStatusRetry));
      await tester.pumpAndSettle();

      expect(repo.statusCalls, 2);
      expect(find.byKey(NavProfileKey.changePinStatusError), findsNothing);
      expect(find.byKey(NavProfileKey.changePinKeypad), findsOneWidget);
    },
  );

  testWidgets('unset status routes to journal PIN setup without a keypad', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(
      pinStatus: const JournalPinStatus(set: false, unlocked: false),
    );
    await _pumpScreen(tester, repo: repo);

    expect(find.byKey(_pinSetupRouteKey), findsOneWidget);
    expect(find.byKey(NavProfileKey.changePinKeypad), findsNothing);
    expect(repo.changePinCalls, isEmpty);
  });

  testWidgets('the back button leaves without calling the API', (tester) async {
    final repo = _FakeJournalRepository();
    await _pumpScreen(tester, repo: repo);

    await _tapPin(tester, '123456');
    await tester.tap(find.byKey(NavProfileKey.changePinBackButton));
    await tester.pumpAndSettle();

    expect(repo.changePinCalls, isEmpty);
    expect(find.byKey(_profileScreenKey), findsOneWidget);
  });
}

AppLocalizations _l10nOf(WidgetTester tester) => AppLocalizations.of(
  tester.element(find.byKey(NavProfileKey.changePinScreen)),
)!;

/// Stands in for the Profile tab, which lives inside the home shell rather
/// than on a route of its own.
const _profileRoute = '/test-profile';
const _profileScreenKey = ValueKey<String>('test.profileScreen');
const _pinSetupRouteKey = ValueKey<String>('test.pinSetupRoute');

/// Mounts the screen on a real router so back/hand-off navigation is asserted
/// on what is actually rendered, rather than on a callback the screen never
/// uses.
Future<void> _pumpScreen(
  WidgetTester tester, {
  required _FakeJournalRepository repo,
}) async {
  final router = GoRouter(
    initialLocation: _profileRoute,
    routes: [
      GoRoute(
        path: _profileRoute,
        builder: (context, state) => Scaffold(
          key: _profileScreenKey,
          body: Center(
            child: TextButton(
              key: const ValueKey<String>('test.openChangePin'),
              onPressed: () => context.push(Routes.journalChangePin),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.journalPin,
        builder: (context, state) => const Scaffold(key: _pinSetupRouteKey),
      ),
      GoRoute(
        path: Routes.journalChangePin,
        builder: (context, state) => BlocProvider<JournalChangePinBloc>(
          create: (_) =>
              JournalChangePinBloc(repo)
                ..add(const JournalChangePinEvent.started()),
          child: const JournalChangePinScreen(),
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const ValueKey<String>('test.openChangePin')));
  // Two pumps, not one: the screen probes the session as it opens and renders
  // a spinner until that answers, so the keypad is not mounted on frame one.
  await tester.pumpAndSettle();
  await tester.pumpAndSettle();
}

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({
    this.changePinError,
    this.getEntriesError,
    this.pinStatus,
    this.statusError,
  });

  final ApiException? changePinError;
  final JournalPinStatus? pinStatus;
  ApiException? statusError;
  int statusCalls = 0;

  /// Answers the screen's opening PIN-status probe.
  final ApiException? getEntriesError;

  final changePinCalls = <(String, String, String)>[];

  @override
  Future<JournalPinStatus> getPinStatus() async {
    statusCalls++;
    if (statusError != null) throw statusError!;
    if (pinStatus != null) return pinStatus!;
    final error = getEntriesError;
    if (error?.code == 'AUTH-004') {
      return JournalPinStatus(
        set: true,
        unlocked: false,
        lockedUntil: error!.lockedUntil,
      );
    }
    return const JournalPinStatus(set: true, unlocked: true);
  }

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) async {
    changePinCalls.add((currentPin, newPin, confirmNewPin));
    if (changePinError != null) throw changePinError!;
  }

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<DateTime> keepalive() => throw UnimplementedError();

  @override
  Future<void> lock() => throw UnimplementedError();

  @override
  void clearLease() {}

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
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) =>
      throw UnimplementedError();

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
