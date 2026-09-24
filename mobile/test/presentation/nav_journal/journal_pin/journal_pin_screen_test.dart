import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/app_pin_keyboard/app_pin_keyboard.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/journal_pin_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import '../../../core/analytics/fake_analytics_service.dart';

/// Checking-probe contract (`getPinStatus`), per
/// `contracts/journal/wire-golden.json` / `journal.service.ts`.
final _needUnlockError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'AUTH-013'),
  ),
);

/// 423 AUTH-004 with a deadline — the state that actually offers forgot-PIN.
final _lockedError = ApiException.fromResponse(
  ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(
      code: 'AUTH-004',
      meta: {
        'lockedUntil': DateTime.now()
            .toUtc()
            .add(const Duration(hours: 2))
            .toIso8601String(),
      },
    ),
  ),
);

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

  testWidgets(
    'needSetPin renders the keypad with the subtle fill, no forgot-PIN link',
    (tester) async {
      final bloc = _bloc()..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await tester.pumpWidget(_harness(bloc));
      await tester.pumpAndSettle();

      expect(find.byKey(NavJournalKey.pinScreen), findsOneWidget);
      expect(find.byKey(NavJournalKey.pinIndicator), findsOneWidget);
      final keyboard = tester.widget<AppPinKeyboard>(
        find.byKey(NavJournalKey.pinKeypad),
      );
      expect(keyboard.fill, AppPinKeyboardFill.subtle);
      expect(find.byKey(NavJournalKey.forgotPinButton), findsNothing);
    },
  );

  testWidgets('needUnlock renders the elevated fill and no forgot-PIN link', (
    tester,
  ) async {
    final authBloc = await _authenticatedAuthBloc();
    addTearDown(authBloc.close);
    final bloc = _bloc(
      authBloc: authBloc,
      journalRepository: _FakeJournalRepository(
        getEntriesError: _needUnlockError,
      ),
    )..add(const JournalGateEvent.started());
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();

    final keyboard = tester.widget<AppPinKeyboard>(
      find.byKey(NavJournalKey.pinKeypad),
    );
    expect(keyboard.fill, AppPinKeyboardFill.elevated);
    // Figma `860:8765` has no forgot-PIN affordance — the whole enter-pin
    // frame contains no such text node. The escape hatch lives on the locked
    // screen (`325:3072`), which is where the design puts it.
    expect(find.byKey(NavJournalKey.forgotPinButton), findsNothing);
  });

  testWidgets('a wrong PIN shows the R-01 attempts-left countdown', (
    tester,
  ) async {
    // Without this the first warning a user gets is the 3-hour lockout.
    final authBloc = await _authenticatedAuthBloc();
    addTearDown(authBloc.close);
    final bloc = _bloc(
      authBloc: authBloc,
      journalRepository: _FakeJournalRepository(
        getEntriesError: _needUnlockError,
        unlockError: ApiException.fromResponse(
          const ApiResponse<dynamic>(
            success: false,
            message: '',
            error: ApiError(
              code: 'VAL-001',
              meta: {'reason': 'wrong_pin', 'attemptsLeft': 2},
            ),
          ),
        ),
      ),
    )..add(const JournalGateEvent.started());
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();

    // Nothing to warn about before an attempt is made.
    expect(find.byKey(NavJournalKey.pinAttemptsLeft), findsNothing);

    for (final digit in [1, 2, 3, 4, 5, 6]) {
      await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    final countdown = find.byKey(NavJournalKey.pinAttemptsLeft);
    expect(countdown, findsOneWidget);
    expect(tester.widget<Text>(countdown).data, contains('2'));

    // A wrong PIN also raises an AppToast, whose 3s auto-dismiss timer the
    // test binding flags if it outlives the tree. Let it expire.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'entering a matching 6-digit PIN twice sets the PIN and shows the success modal',
    (tester) async {
      final journalRepository = _FakeJournalRepository();
      final bloc = _bloc(journalRepository: journalRepository)
        ..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await tester.pumpWidget(_harness(bloc));
      await tester.pumpAndSettle();

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(journalRepository.setPinCalls, 1);
      expect(find.byKey(NavJournalKey.successModal), findsOneWidget);

      await tester.tap(find.byKey(NavJournalKey.successCta));
      await tester.pumpAndSettle();
      expect(bloc.state, isA<JournalGateUnlocked>());
    },
  );

  testWidgets('locked screen shows the countdown and a forgot-PIN link', (
    tester,
  ) async {
    final authBloc = await _authenticatedAuthBloc();
    addTearDown(authBloc.close);
    // Already-expired lock: `testWidgets` runs inside `FakeAsync`, which
    // advances `Timer`s on `tester.pump()` but does not fake `DateTime.now()`
    // — so a future `lockedUntil` can never actually elapse here. Using an
    // expired one instead exercises the same "remaining reaches zero" branch
    // deterministically: the initial render (below) still proves the locked
    // screen's contract, and the bloc's own timer self-cancels on its first
    // tick instead of leaving a real Timer pending past this test (the
    // bloc-level test covers the full 3h/423 real-time countdown).
    final lockedUntil = DateTime.now().toUtc().subtract(
      const Duration(seconds: 1),
    );
    final journalRepository = _FakeJournalRepository(
      getEntriesError: _needUnlockError,
      unlockError: ApiException.fromResponse(
        ApiResponse<dynamic>(
          success: false,
          message: '',
          error: ApiError(
            code: 'AUTH-004',
            meta: {'lockedUntil': lockedUntil.toIso8601String()},
          ),
        ),
      ),
    );
    final bloc = _bloc(authBloc: authBloc, journalRepository: journalRepository)
      ..add(const JournalGateEvent.started());
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();

    for (final digit in [1, 2, 3, 4, 5, 6]) {
      await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
      await tester.pump();
    }
    await tester.pump();

    expect(find.byKey(NavJournalKey.lockedCountdown), findsOneWidget);
    expect(find.byKey(NavJournalKey.forgotPinButton), findsOneWidget);

    // The 1s periodic timer's first tick sees the (already-expired)
    // countdown at zero and cancels itself, transitioning back to
    // needUnlock — no pending Timer left for the test binding to flag.
    await tester.pump(const Duration(seconds: 1));
    expect(bloc.state, isA<JournalGateNeedUnlock>());
  });

  testWidgets('forgot-PIN re-authenticates in place before resetting', (
    tester,
  ) async {
    final authBloc = await _authenticatedAuthBloc(userId: 'reauth-user');
    addTearDown(authBloc.close);
    final bloc = _bloc(
      authBloc: authBloc,
      // Forgot-PIN is reachable from the locked screen, not from enter-pin:
      // Figma `860:8765` has no such affordance, only `325:3072` does.
      journalRepository: _FakeJournalRepository(getEntriesError: _lockedError),
    )..add(const JournalGateEvent.started());
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc, authBloc: authBloc));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byKey(NavJournalKey.forgotPinButton));
    await tester.pumpAndSettle();
    // Forgot-PIN lands on the explanation, whose single CTA pushes
    // `JournalPinReauthScreen`. The per-provider buttons live on that screen,
    // so this suite stops at the hand-off and drives the provider choice
    // through the shared bloc — the same event that screen dispatches.
    expect(find.byKey(NavJournalKey.signInToResetButton), findsOneWidget);

    bloc.add(const JournalGateEvent.reauthRequested(SocialAuthProvider.google));
    await bloc.stream.firstWhere((state) => state is JournalGateNeedSetPin);
    await tester.pumpAndSettle();

    final state = bloc.state as JournalGateNeedSetPin;
    expect(state.isReset, isTrue);
    expect(authBloc.state.user?.id, 'reauth-user');
    expect(find.byKey(NavJournalKey.pinKeypad), findsOneWidget);
  });
}

JournalGateBloc _bloc({
  IJournalRepository? journalRepository,
  ISocialAuthService? socialAuthService,
  AuthBloc? authBloc,
}) {
  return JournalGateBloc(
    journalRepository ?? _FakeJournalRepository(),
    socialAuthService ?? _FakeSocialAuthService(),
    authBloc ?? _unauthenticatedAuthBloc(),
    FakeAnalyticsService(),
  );
}

Widget _harness(
  JournalGateBloc bloc, {
  AuthBloc? authBloc,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    // The forgot-PIN view adopts the re-authenticated session through the
    // app-scoped `AuthBloc`; in the app it is provided far above this screen.
    home: MultiBlocProvider(
      providers: [
        BlocProvider<JournalGateBloc>.value(value: bloc),
        if (authBloc != null) BlocProvider<AuthBloc>.value(value: authBloc),
      ],
      child: const JournalPinScreen(),
    ),
  ),
);

AuthBloc _unauthenticatedAuthBloc() => AuthBloc(
  _FakeAuthRepository(),
  LocalAuthSessionStore(_InMemorySecureStore()),
  _UnusedUserRepository(),
  _UnusedPaymentRepository(),
);

Future<AuthBloc> _authenticatedAuthBloc({String userId = 'user-1'}) async {
  final bloc = _unauthenticatedAuthBloc();
  bloc.add(AuthEvent.sessionAdopted(_sessionFor(userId)));
  await bloc.stream.firstWhere((s) => s.user?.id == userId);
  return bloc;
}

AuthSessionEntity _sessionFor(String userId) => AuthSessionEntity(
  accessToken: 'access-$userId',
  refreshToken: 'refresh-$userId',
  user: UserEntity(
    id: userId,
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'en',
  ),
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  entitlement: const EntitlementEntity(
    plan: PaymentPlan.free,
    preferredInterpretationStyle: ReadingVoiceEnum.digitalSoulmate,
    preferredInterpretationLength: ReadingDepthEnum.brief,
    ahaConsumed: false,
  ),
);

final class _FakeJournalRepository implements IJournalRepository {
  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async => DateTime.now().toUtc();

  @override
  Future<void> lock() async {}

  _FakeJournalRepository({this.unlockError, Object? getEntriesError = _unset})
    : getEntriesError = identical(getEntriesError, _unset)
          ? _defaultNeedSetPinError
          : getEntriesError as ApiException?;

  /// Sentinel distinguishing "caller didn't pass `getEntriesError`" (defaults
  /// to the "no PIN set" contract) from "caller explicitly passed `null`"
  /// (the probe succeeds). Default parameter values must be compile-time
  /// constants, so this can't default straight to the non-const
  /// [_defaultNeedSetPinError].
  static const Object _unset = Object();

  static final ApiException _defaultNeedSetPinError = ApiException.fromResponse(
    const ApiResponse<dynamic>(
      success: false,
      message: '',
      error: ApiError(
        code: 'VAL-001',
        meta: {'reason': 'journal_pin_required'},
      ),
    ),
  );

  final ApiException? unlockError;
  final ApiException? getEntriesError;

  int setPinCalls = 0;
  int unlockCalls = 0;

  @override
  Future<JournalPinStatus> getPinStatus() async {
    final error = getEntriesError;
    if (error == null) {
      return const JournalPinStatus(set: true, unlocked: true);
    }
    if (error.code == 'VAL-001' &&
        error.meta['reason'] == 'journal_pin_required') {
      return const JournalPinStatus(set: false, unlocked: false);
    }
    if (error.code == 'AUTH-013') {
      return const JournalPinStatus(set: true, unlocked: false);
    }
    if (error.code == 'AUTH-004') {
      return JournalPinStatus(
        set: true,
        unlocked: false,
        lockedUntil: error.lockedUntil,
      );
    }
    throw error;
  }

  @override
  Future<void> setPin({required String pin, required String confirmPin}) async {
    setPinCalls++;
  }

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) async {}

  @override
  Future<void> unlock({required String pin}) async {
    unlockCalls++;
    if (unlockError != null) throw unlockError!;
  }

  @override
  Future<String> reauthenticatePin({
    required String provider,
    required String idToken,
  }) async =>
      'reset-token';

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
  Future<void> deleteEntry(String id) => throw UnimplementedError();

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) =>
      throw UnimplementedError();

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    if (getEntriesError != null) throw getEntriesError!;
    return JournalEntryPage(
      entries: const [],
      page: page,
      limit: limit,
      total: 0,
      totalPages: 0,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) => throw UnimplementedError();
}

final class _FakeSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(String provider) async =>
      const SocialSignInResult(idToken: 'id-token');

  @override
  Future<void> signOut() async {}
}

final class _FakeAuthRepository implements IAuthRepository {
  @override
  Future<void> logout() async {}

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
  }) async => _sessionFor('reauth-user');
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<void> deleteAccount() => throw UnimplementedError();

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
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

final class _InMemorySecureStore implements SecureStore {
  final Map<String, String> _values = {};

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}
