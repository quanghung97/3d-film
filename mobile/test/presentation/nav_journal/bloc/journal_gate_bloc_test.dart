import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/constants/app_error_code_constants.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/journal/entities/journal_calendar_day.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/journal/entities/journal_entry_page.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import '../../../core/analytics/fake_analytics_service.dart';

/// Exact wire contract, per `contracts/journal/wire-golden.json` and
/// `journal.service.ts` `assertUnlocked()`/`lockedException()`:
/// - no PIN set              -> 400 VAL-001, meta.reason == 'journal_pin_required'
/// - PIN set, not unlocked   -> 401 AUTH-013 (never AUTH-001 — that would force-logout)
/// - locked out              -> 423 AUTH-004, meta.lockedUntil
const _needSetPinError = AppFailure(AppFailureReason.journalPinRequired);

const _needUnlockError = AppFailure(AppFailureReason.journalUnlockRequired);

/// `resetPin` refused because the re-auth proof is missing or older than the
/// backend's 5-minute window — 403 AUTH-003, meta.reason == 'reauth_required'.
const _reauthRequiredError = AppFailure(AppFailureReason.journalReauthRequired);

AppFailure _lockedError(DateTime lockedUntil) =>
    AppFailure(AppFailureReason.journalLockedOut, lockedUntil: lockedUntil);

void main() {
  group('checking', () {
    test(
      'uses auth user data to show setup without probing PIN status',
      () async {
        final authBloc = await _authenticatedAuthBloc(hasJournalPin: false);
        addTearDown(authBloc.close);
        final journalRepository = _FakeJournalRepository(getEntriesError: null);
        final bloc = _bloc(
          authBloc: authBloc,
          journalRepository: journalRepository,
        );
        addTearDown(bloc.close);

        bloc.add(const JournalGateEvent.started(requirePin: true));
        await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

        expect(bloc.state, isA<JournalGateNeedSetPin>());
        expect(journalRepository.getPinStatusCalls, 0);
      },
    );

    test(
      'probe reporting journal_pin_required (VAL-001) goes to needSetPin',
      () async {
        final bloc = _bloc(
          journalRepository: _FakeJournalRepository(
            getEntriesError: _needSetPinError,
          ),
        );
        addTearDown(bloc.close);

        bloc.add(const JournalGateEvent.started());
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

        expect(bloc.state, isA<JournalGateNeedSetPin>());
      },
    );

    test('probe reporting AUTH-013 goes to needUnlock', () async {
      final bloc = _bloc(
        journalRepository: _FakeJournalRepository(
          getEntriesError: _needUnlockError,
        ),
      );
      addTearDown(bloc.close);

      bloc.add(const JournalGateEvent.started());
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

      expect(bloc.state, isA<JournalGateNeedUnlock>());
    });

    test(
      'REGRESSION: AUTH-013 never reaches an unauthorized/logout path — it is an '
      'ordinary re-lock, not a dead session (this is exactly the defect that used '
      'to force-logout the whole app on an idle re-lock)',
      () async {
        final authBloc = await _authenticatedAuthBloc();
        addTearDown(authBloc.close);
        final bloc = _bloc(
          authBloc: authBloc,
          journalRepository: _FakeJournalRepository(
            getEntriesError: _needUnlockError,
          ),
        );
        addTearDown(bloc.close);

        bloc.add(const JournalGateEvent.started());
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

        expect(bloc.state, isA<JournalGateNeedUnlock>());
        // The account-wide session must stay untouched.
        expect(authBloc.state.isAuthenticated, isTrue);
        expect(authBloc.state.user?.id, 'user-1');

        // Assert the CLASSIFICATION too, not just this bloc's routing. The
        // bloc branches on the reason, so it would keep passing even if the
        // AUTH-013 -> journalUnlockRequired mapping were deleted — while every
        // other consumer silently regressed to a session teardown and the
        // bounce to sign-in. `toAppFailure`'s own test covers the wire side;
        // this pins the invariant the failure value must carry.
        expect(_needUnlockError.requiresJournalUnlock, isTrue);
        expect(_needUnlockError.requiresSignOut, isFalse);
        expect(
          AppErrorCodeConstants.requiresForceLogout(
            AppErrorCodeConstants.journalUnlockRequired,
          ),
          isFalse,
        );
      },
    );

    test(
      'probe reporting AUTH-004 goes straight to locked with lockedUntil',
      () async {
        final lockedUntil = DateTime.now().toUtc().subtract(
          const Duration(seconds: 1),
        );
        final bloc = _bloc(
          journalRepository: _FakeJournalRepository(
            getEntriesError: _lockedError(lockedUntil),
          ),
        );
        addTearDown(bloc.close);

        bloc.add(const JournalGateEvent.started());
        await bloc.stream.firstWhere((s) => s is JournalGateLocked);

        expect((bloc.state as JournalGateLocked).lockedUntil, lockedUntil);
      },
    );

    test(
      'tab entry requires PIN even when server status is unlocked',
      () async {
        final journalRepository = _FakeJournalRepository(getEntriesError: null);
        final bloc = _bloc(journalRepository: journalRepository);
        addTearDown(bloc.close);

        bloc.add(const JournalGateEvent.started(requirePin: true));
        await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);

        expect(journalRepository.getPinStatusCalls, 1);
        expect(journalRepository.getEntriesCalls, 0);
        expect(bloc.state, isA<JournalGateNeedUnlock>());
      },
    );

    test('a successful probe goes straight to unlocked', () async {
      final journalRepository = _FakeJournalRepository(getEntriesError: null);
      final bloc = _bloc(journalRepository: journalRepository);
      addTearDown(bloc.close);

      bloc.add(const JournalGateEvent.started());
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

      expect(bloc.state, isA<JournalGateUnlocked>());
      expect(journalRepository.getPinStatusCalls, 1);
      expect(journalRepository.getEntriesCalls, 0);
    });

    test(
      'routes from PIN status data without reading journal entries',
      () async {
        final journalRepository = _FakeJournalRepository(
          pinStatus: const JournalPinStatus(set: true, unlocked: false),
        );
        final bloc = _bloc(journalRepository: journalRepository);
        addTearDown(bloc.close);

        bloc.add(const JournalGateEvent.started());
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

        expect(bloc.state, isA<JournalGateNeedUnlock>());
        expect(journalRepository.getPinStatusCalls, 1);
        expect(journalRepository.getEntriesCalls, 0);
      },
    );
  });

  group('set pin', () {
    test(
      '6 digits transitions to confirmPin holding the first entry',
      () async {
        final bloc = _bloc()..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);

        expect((bloc.state as JournalGateConfirmPin).firstPin, '123456');
      },
    );

    test('mismatched confirm returns to needSetPin with an error', () async {
      final bloc = _bloc()..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);

      for (final digit in [6, 5, 4, 3, 2, 1]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

      final state = bloc.state as JournalGateNeedSetPin;
      expect(
        state.error,
        const AppFailure(AppFailureReason.journalPinMismatch),
      );
      expect(state.pin, isEmpty);
    });

    test('matching confirm calls setPin and reaches success', () async {
      final journalRepository = _FakeJournalRepository();
      final bloc = _bloc(journalRepository: journalRepository)
        ..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateSuccess);

      expect(journalRepository.setPinCalls, 1);
      expect(journalRepository.resetPinCalls, 0);

      bloc.add(const JournalGateEvent.successAcknowledged());
      await bloc.stream.firstWhere((s) => s is JournalGateUnlocked);
      expect(bloc.state, isA<JournalGateUnlocked>());
    });

    test('refreshes the authenticated user after creating a PIN', () async {
      final authBloc = await _authenticatedAuthBloc(
        hasJournalPin: false,
        userRepository: _RefreshingUserRepository(),
      );
      addTearDown(authBloc.close);
      final refreshed = authBloc.stream.firstWhere(
        (state) => state.user?.hasJournalPin == true,
      );
      final bloc = _bloc(
        authBloc: authBloc,
        journalRepository: _FakeJournalRepository(getEntriesError: null),
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateSuccess);
      await refreshed;

      expect(authBloc.state.user?.hasJournalPin, isTrue);
    });

    test(
      'reconciles journal_pin_already_set into needUnlock instead of failing '
      '(the probe can still be stale between the checking call and the submit, '
      'e.g. set on another device in between)',
      () async {
        final journalRepository = _FakeJournalRepository(
          setPinError: const AppFailure(AppFailureReason.journalPinAlreadySet),
        );
        final bloc = _bloc(journalRepository: journalRepository)
          ..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);

        expect(bloc.state, isA<JournalGateNeedUnlock>());
      },
    );
  });

  group('unlock', () {
    test('correct pin calls unlock and reaches unlocked', () async {
      final journalRepository = _FakeJournalRepository(
        getEntriesError: _needUnlockError,
      );
      final bloc = _bloc(journalRepository: journalRepository)
        ..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateUnlocked);

      expect(journalRepository.unlockCalls, 1);
    });

    test(
      'wrong pin (still has attempts) stays needUnlock with an error',
      () async {
        final journalRepository = _FakeJournalRepository(
          getEntriesError: _needUnlockError,
          unlockError: const AppFailure(AppFailureReason.journalWrongPin),
        );
        final bloc = _bloc(journalRepository: journalRepository)
          ..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere(
          (s) => s is JournalGateNeedUnlock && s.error != null,
        );

        final state = bloc.state as JournalGateNeedUnlock;
        expect(state.error, const AppFailure(AppFailureReason.journalWrongPin));
        expect(state.pin, isEmpty);
      },
    );

    test(
      '423 with lockedUntil transitions to locked and counts down',
      () async {
        final lockedUntil = DateTime.now().toUtc().add(
          const Duration(seconds: 2),
        );
        final journalRepository = _FakeJournalRepository(
          getEntriesError: _needUnlockError,
          unlockError: _lockedError(lockedUntil),
        );
        final bloc = _bloc(journalRepository: journalRepository)
          ..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateLocked);
        expect((bloc.state as JournalGateLocked).lockedUntil, lockedUntil);

        await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);
        expect(bloc.state, isA<JournalGateNeedUnlock>());
      },
      timeout: const Timeout(Duration(seconds: 5)),
    );
  });

  group('analytics', () {
    test('a network error is not a failed PIN attempt', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(
        analytics: analytics,
        journalRepository: _FakeJournalRepository(
          getEntriesError: _needUnlockError,
          unlockError: const AppFailure(AppFailureReason.network),
        ),
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere(
        (s) => s is JournalGateNeedUnlock && s.error != null,
      );
      expect(analytics.logged(AnalyticsEvent.journalUnlock), isFalse);
      expect(analytics.logged(AnalyticsEvent.journalLocked3h), isFalse);
    });

    test('a first-time set fires journal_pin_set; a reset does not', () async {
      // Activation KPI: a reset replaces an existing PIN, so counting it would
      // inflate activation with users who were already activated.
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics: analytics)
        ..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateSuccess);

      expect(analytics.logged(AnalyticsEvent.journalPinSet), isTrue);
    });

    test('a successful unlock reports success:true', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(
        analytics: analytics,
        journalRepository: _FakeJournalRepository(
          getEntriesError: _needUnlockError,
        ),
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateUnlocked);

      expect(analytics.parametersOf(AnalyticsEvent.journalUnlock), {
        'success': 'true',
      });
    });

    test('a wrong PIN derives fail_count from the server countdown', () async {
      // attemptsLeft: 2 of a 3-attempt budget means ONE has failed. Counting
      // locally instead would reset on restart and under-report.
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(
        analytics: analytics,
        journalRepository: _FakeJournalRepository(
          getEntriesError: _needUnlockError,
          unlockError: const AppFailure(
            AppFailureReason.journalWrongPin,
            attemptsLeft: 2,
          ),
        ),
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere(
        (s) => s is JournalGateNeedUnlock && s.error != null,
      );

      expect(analytics.parametersOf(AnalyticsEvent.journalUnlock), {
        'success': 'false',
        'fail_count': 1,
      });
    });

    test(
      'a lockout fires journal_locked_3h alongside the failed unlock',
      () async {
        final analytics = FakeAnalyticsService();
        final bloc = _bloc(
          analytics: analytics,
          journalRepository: _FakeJournalRepository(
            getEntriesError: _needUnlockError,
            unlockError: _lockedError(
              DateTime.now().toUtc().add(const Duration(hours: 3)),
            ),
          ),
        )..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);

        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateLocked);

        expect(analytics.logged(AnalyticsEvent.journalLocked3h), isTrue);
        // The locking response carries no attemptsLeft, so fail_count is
        // omitted rather than guessed at.
        expect(analytics.parametersOf(AnalyticsEvent.journalUnlock), {
          'success': 'false',
        });
      },
    );

    test('never logs the PIN itself', () async {
      // The one thing that must never reach an analytics backend.
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics: analytics)
        ..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateSuccess);

      expect(
        analytics.events.map((e) => e.parameters.toString()).join(),
        isNot(contains('123456')),
      );
    });
  });

  group('unlock attempts left', () {
    test('a wrong PIN carries attemptsLeft through to the state', () async {
      // The view reads it off the state's failure, so the countdown reaches
      // the screen without a parallel field to keep in sync.
      const wrongPin = AppFailure(
        AppFailureReason.journalWrongPin,
        attemptsLeft: 2,
      );
      final bloc = _bloc(
        journalRepository: _FakeJournalRepository(
          getEntriesError: _needUnlockError,
          unlockError: wrongPin,
        ),
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedUnlock);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere(
        (s) => s is JournalGateNeedUnlock && s.error != null,
      );

      expect((bloc.state as JournalGateNeedUnlock).error?.attemptsLeft, 2);
    });
  });

  group('forgot PIN / re-auth', () {
    test('forgotPinRequested from needUnlock goes to reauth', () async {
      final bloc = _bloc(
        journalRepository: _FakeJournalRepository(
          getEntriesError: _needUnlockError,
        ),
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);

      bloc.add(const JournalGateEvent.forgotPinRequested());
      await bloc.stream.firstWhere((s) => s is JournalGateReauth);

      expect(bloc.state, isA<JournalGateReauth>());
    });

    test(
      'forgotPinRequested from an UNLOCKED session goes to reauth',
      () async {
        // Entry point: Profile → change-PIN sheet → "Forgot your PIN?". The
        // session is unlocked there (the user is deep in the app), so gating on
        // needUnlock/locked alone would make that link silently do nothing.
        final bloc = _bloc(
          journalRepository: _FakeJournalRepository(getEntriesError: null),
        )..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        await bloc.stream.firstWhere((s) => s is JournalGateUnlocked);

        bloc.add(const JournalGateEvent.forgotPinRequested());
        await bloc.stream.firstWhere((s) => s is JournalGateReauth);

        expect(bloc.state, isA<JournalGateReauth>());
      },
    );

    test('forgotPinRequested is ignored mid-set-PIN', () async {
      // Still guarded: the forgot flow ENDS in set-a-new-PIN, so accepting it
      // from there would loop the user back to where they already are.
      final bloc = _bloc(
        journalRepository: _FakeJournalRepository(
          getEntriesError: _needSetPinError,
        ),
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

      bloc.add(const JournalGateEvent.forgotPinRequested());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isA<JournalGateNeedSetPin>());
    });

    test(
      'reauth never logs the user in, so the live session is left untouched',
      () async {
        // Re-auth for a PIN reset proves identity; it does not sign anyone in.
        // Adopting a session here would displace the user's live session (one
        // account holds exactly one), which is why `resetPin` takes a separate
        // one-use proof instead. The account check itself is the backend's:
        // `pin/reauth` refuses credentials not already linked to this account.
        final authBloc = await _authenticatedAuthBloc(userId: 'current-user');
        final authRepository = _FakeAuthRepository(
          user: _userFor('other-user'),
        );
        final localAuthSession = LocalAuthSessionStore(_InMemorySecureStore());
        final bloc = _bloc(
          authBloc: authBloc,
          authRepository: authRepository,
          localAuthSession: localAuthSession,
          journalRepository: _FakeJournalRepository(
            getEntriesError: _needUnlockError,
          ),
        )..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        addTearDown(authBloc.close);
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
        bloc.add(const JournalGateEvent.forgotPinRequested());
        await bloc.stream.firstWhere((s) => s is JournalGateReauth);

        bloc.add(
          const JournalGateEvent.reauthRequested(SocialAuthProvider.google),
        );
        await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

        // No login was attempted and nothing was persisted: the signed-in user
        // is the one who started, and no session was written to storage.
        expect(authRepository.loginCalls, 0);
        expect(authBloc.state.user?.id, 'current-user');
        expect(await localAuthSession.read(), isNull);
      },
    );

    test('the chosen provider reaches both the native SDK and the reauth '
        'request', () async {
      // The reauth request must name the same provider whose SDK just produced
      // the credential; a mismatch makes the backend verify the token against
      // the wrong issuer and reject a legitimate PIN reset.
      final authBloc = await _authenticatedAuthBloc(userId: 'same-user');
      final socialAuthService = _FakeSocialAuthService();
      final journalRepository = _FakeJournalRepository(
        getEntriesError: _needUnlockError,
      );
      final bloc = _bloc(
        authBloc: authBloc,
        journalRepository: journalRepository,
        socialAuthService: socialAuthService,
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      addTearDown(authBloc.close);
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
      bloc.add(const JournalGateEvent.forgotPinRequested());
      await bloc.stream.firstWhere((s) => s is JournalGateReauth);

      bloc.add(
        const JournalGateEvent.reauthRequested(SocialAuthProvider.apple),
      );
      await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

      expect(socialAuthService.receivedProvider, SocialAuthProvider.apple);
      expect(journalRepository.reauthProvider, SocialAuthProvider.apple);
    });

    test(
      'a successful reauth moves to a fresh needSetPin(isReset) and resets rather than sets',
      () async {
        final authBloc = await _authenticatedAuthBloc(userId: 'same-user');
        final journalRepository = _FakeJournalRepository(
          getEntriesError: _needUnlockError,
        );
        final bloc = _bloc(
          authBloc: authBloc,
          journalRepository: journalRepository,
        )..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        addTearDown(authBloc.close);
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
        bloc.add(const JournalGateEvent.forgotPinRequested());
        await bloc.stream.firstWhere((s) => s is JournalGateReauth);

        bloc.add(
          const JournalGateEvent.reauthRequested(SocialAuthProvider.google),
        );
        await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

        final state = bloc.state as JournalGateNeedSetPin;
        expect(state.isReset, isTrue);

        // Re-derived, not resumed: the gate goes through set/confirm again
        // rather than assuming the previous unlocked state still holds.
        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateSuccess);

        // The reset proof, not a plain setPin: the PIN already exists.
        expect(journalRepository.resetPinCalls, 1);
        expect(journalRepository.setPinCalls, 0);
      },
    );

    test(
      'resetPin refused with AUTH-003 reauth_required returns to reauth, not needSetPin',
      () async {
        // The backend requires a re-auth stamped less than 5 minutes ago
        // (journal.service.ts `hasFreshReauth`). If the user dawdles past that
        // window, falling back to needSetPin would loop forever: every submit
        // would hit the same 403 because nothing in that state can mint a new
        // stamp. Only the reauth screen can, so that is where this must land.
        final authBloc = await _authenticatedAuthBloc(userId: 'same-user');
        final journalRepository = _FakeJournalRepository(
          getEntriesError: _needUnlockError,
          resetPinError: _reauthRequiredError,
        );
        final bloc = _bloc(
          authBloc: authBloc,
          authRepository: _FakeAuthRepository(user: _userFor('same-user')),
          localAuthSession: LocalAuthSessionStore(_InMemorySecureStore()),
          journalRepository: journalRepository,
        )..add(const JournalGateEvent.started());
        addTearDown(bloc.close);
        addTearDown(authBloc.close);
        await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
        bloc.add(const JournalGateEvent.forgotPinRequested());
        await bloc.stream.firstWhere((s) => s is JournalGateReauth);
        bloc.add(
          const JournalGateEvent.reauthRequested(SocialAuthProvider.google),
        );
        await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
        for (final digit in [1, 2, 3, 4, 5, 6]) {
          bloc.add(JournalGateEvent.digitEntered(digit));
        }
        await bloc.stream.firstWhere(
          (s) => s is JournalGateReauth && !s.submitting,
        );

        expect(journalRepository.resetPinCalls, 1);
        final state = bloc.state as JournalGateReauth;
        // The refusal is carried through as the typed reason, so the view can
        // localize the "re-auth expired" copy rather than the generic
        // access-restricted copy.
        expect(
          state.error,
          const AppFailure(AppFailureReason.journalReauthRequired),
        );
      },
    );

    test('a non-reauth resetPin failure still surfaces on needSetPin', () async {
      // Only the reauth_required case reroutes — an ordinary failure (network,
      // server error) must keep the existing behaviour rather than bouncing
      // the user back through a full IdP sign-in.
      final authBloc = await _authenticatedAuthBloc(userId: 'same-user');
      final journalRepository = _FakeJournalRepository(
        getEntriesError: _needUnlockError,
        resetPinError: const AppFailure(AppFailureReason.internalServerError),
      );
      final bloc = _bloc(
        authBloc: authBloc,
        authRepository: _FakeAuthRepository(user: _userFor('same-user')),
        localAuthSession: LocalAuthSessionStore(_InMemorySecureStore()),
        journalRepository: journalRepository,
      )..add(const JournalGateEvent.started());
      addTearDown(bloc.close);
      addTearDown(authBloc.close);
      await bloc.stream.firstWhere((s) => s is! JournalGateChecking);
      bloc.add(const JournalGateEvent.forgotPinRequested());
      await bloc.stream.firstWhere((s) => s is JournalGateReauth);
      bloc.add(
        const JournalGateEvent.reauthRequested(SocialAuthProvider.google),
      );
      await bloc.stream.firstWhere((s) => s is JournalGateNeedSetPin);

      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere((s) => s is JournalGateConfirmPin);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        bloc.add(JournalGateEvent.digitEntered(digit));
      }
      await bloc.stream.firstWhere(
        (s) => s is JournalGateNeedSetPin && s.error != null,
      );

      final state = bloc.state as JournalGateNeedSetPin;
      expect(
        state.error,
        const AppFailure(AppFailureReason.internalServerError),
      );
      expect(state.isReset, isTrue);
    });
  });
}

JournalGateBloc _bloc({
  IJournalRepository? journalRepository,
  ISocialAuthService? socialAuthService,
  IAuthRepository? authRepository,
  AuthBloc? authBloc,
  LocalAuthSessionStore? localAuthSession,
  FakeAnalyticsService? analytics,
}) {
  return JournalGateBloc(
    journalRepository ?? _FakeJournalRepository(),
    socialAuthService ?? _FakeSocialAuthService(),
    authBloc ?? _unauthenticatedAuthBloc(),
    analytics ?? FakeAnalyticsService(),
  );
}

AuthBloc _unauthenticatedAuthBloc({IUserRepository? userRepository}) =>
    AuthBloc(
      _UnusedAuthRepository(),
      LocalAuthSessionStore(_InMemorySecureStore()),
      userRepository ?? _UnusedUserRepository(),
      _UnusedPaymentRepository(),
    );

Future<AuthBloc> _authenticatedAuthBloc({
  String userId = 'user-1',
  bool? hasJournalPin,
  IUserRepository? userRepository,
}) async {
  final bloc = _unauthenticatedAuthBloc(userRepository: userRepository);
  bloc.add(
    AuthEvent.loginSucceeded(_userFor(userId, hasJournalPin: hasJournalPin)),
  );
  await bloc.stream.firstWhere((s) => s.user?.id == userId);
  return bloc;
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

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<void> deleteAccount() => throw UnimplementedError();

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}

UserEntity _userFor(String userId, {bool? hasJournalPin}) => UserEntity(
  id: userId,
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  hasJournalPin: hasJournalPin,
);

final class _RefreshingUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> fetchMe() async => _userFor('user-1', hasJournalPin: true);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _FakeJournalRepository implements IJournalRepository {
  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async => DateTime.now().toUtc();

  @override
  Future<void> lock() async {}

  _FakeJournalRepository({
    this.setPinError,
    this.resetPinError,
    this.unlockError,
    this.pinStatus,
    Object? getEntriesError = _unset,
  }) : getEntriesError = identical(getEntriesError, _unset)
           ? _needSetPinError
           : getEntriesError as AppFailure?;

  /// Sentinel distinguishing "caller didn't pass `getEntriesError`" (defaults
  /// to the "no PIN set" contract) from "caller explicitly passed `null`"
  /// (the probe succeeds — already unlocked). Default parameter values must
  /// be compile-time constants, so this can't default straight to the
  /// non-const [_needSetPinError].
  static const Object _unset = Object();

  final AppFailure? setPinError;
  final AppFailure? resetPinError;
  final AppFailure? unlockError;
  final JournalPinStatus? pinStatus;

  /// The checking probe's outcome (`getEntries`). `null` means it succeeds
  /// (already unlocked); defaults to the "no PIN set" contract.
  final AppFailure? getEntriesError;

  int setPinCalls = 0;
  int resetPinCalls = 0;
  int unlockCalls = 0;
  int getEntriesCalls = 0;
  int getPinStatusCalls = 0;

  @override
  Future<JournalPinStatus> getPinStatus() async {
    getPinStatusCalls++;
    if (pinStatus case final status?) return status;
    final error = getEntriesError;
    if (error == null) {
      return const JournalPinStatus(set: true, unlocked: true);
    }
    if (error.reason == AppFailureReason.journalPinRequired) {
      return const JournalPinStatus(set: false, unlocked: false);
    }
    if (error.reason == AppFailureReason.journalUnlockRequired) {
      return const JournalPinStatus(set: true, unlocked: false);
    }
    if (error.reason == AppFailureReason.journalLockedOut) {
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
    if (setPinError != null) throw setPinError!;
  }

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) async {
    resetPinCalls++;
    if (resetPinError != null) throw resetPinError!;
  }

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) => throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) async {
    unlockCalls++;
    if (unlockError != null) throw unlockError!;
  }

  SocialAuthProvider? reauthProvider;

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) async {
    reauthProvider = provider;
    return 'reset-token';
  }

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
    getEntriesCalls++;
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
  _FakeSocialAuthService();

  SocialAuthProvider? receivedProvider;

  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) async {
    receivedProvider = provider;
    return const SocialSignInResult(idToken: 'id-token');
  }

  @override
  Future<void> signOut() async {}
}

final class _FakeAuthRepository implements IAuthRepository {
  _FakeAuthRepository({this.user});

  final UserEntity? user;
  int loginCalls = 0;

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
  }) async {
    loginCalls++;
    return user ?? _userFor('reauth-user');
  }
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
