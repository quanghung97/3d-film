import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart';

/// `PATCH /journal/pin` refusals, per `contracts/journal/wire-golden.json`.
final _wrongCurrentPin = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'VAL-001', meta: {'reason': 'wrong_current_pin'}),
  ),
);

ApiException _lockedError(DateTime lockedUntil) => ApiException.fromResponse(
  ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(
      code: 'AUTH-004',
      meta: {'lockedUntil': lockedUntil.toIso8601String()},
    ),
  ),
);

/// Feeds a full 6-digit PIN one keypress at a time, letting the bloc drain its
/// event queue between presses so each digit lands on the state the previous
/// one produced.
Future<void> _enter(JournalChangePinBloc bloc, String pin) async {
  for (final digit in pin.split('')) {
    bloc.add(JournalChangePinEvent.digitEntered(int.parse(digit)));
    await Future<void>.delayed(Duration.zero);
  }
}

/// Waits for [predicate] to hold, checking the CURRENT state first.
///
/// `stream.firstWhere` alone would hang whenever the state it is waiting for
/// has already been emitted — the last digit of the last step completes the
/// whole submit before the listener attaches.
Future<void> _settle(
  JournalChangePinBloc bloc,
  bool Function(JournalChangePinState) predicate,
) async {
  for (var tick = 0; tick < 50; tick++) {
    if (predicate(bloc.state)) return;
    await Future<void>.delayed(Duration.zero);
  }
  fail('state never satisfied the predicate; last was ${bloc.state.step}');
}

Future<JournalChangePinBloc> _ready(_FakeJournalRepository repo) async {
  final bloc = JournalChangePinBloc(repo);
  bloc.add(const JournalChangePinEvent.started());
  await _settle(bloc, (state) => !state.probing);
  return bloc;
}

void main() {
  group('JournalChangePinBloc', () {
    test('walks current -> new -> confirm and calls changePin once', () async {
      final repo = _FakeJournalRepository();
      final bloc = await _ready(repo);
      addTearDown(bloc.close);

      expect(bloc.state.step, JournalChangePinStep.current);
      await _enter(bloc, '123456');
      expect(bloc.state.step, JournalChangePinStep.newPin);
      await _enter(bloc, '654321');
      expect(bloc.state.step, JournalChangePinStep.confirm);
      await _enter(bloc, '654321');
      await _settle(bloc, (s) => s.isSuccess);

      expect(repo.changePinCalls, [('123456', '654321', '654321')]);
    });

    test('a mismatched confirmation returns to the new-PIN step', () async {
      // Local check: the user mistyped their own new PIN, so there is nothing
      // to ask the server about. Re-entering the CURRENT pin again would be
      // busywork, so only the new/confirm pair is redone.
      final repo = _FakeJournalRepository();
      final bloc = await _ready(repo);
      addTearDown(bloc.close);

      await _enter(bloc, '123456');
      await _enter(bloc, '654321');
      await _enter(bloc, '000000');

      expect(bloc.state.step, JournalChangePinStep.newPin);
      expect(bloc.state.error, JournalChangePinError.mismatch);
      expect(repo.changePinCalls, isEmpty);
    });

    test('a wrong current PIN returns to the first step', () async {
      final repo = _FakeJournalRepository(changePinError: _wrongCurrentPin);
      final bloc = await _ready(repo);
      addTearDown(bloc.close);

      await _enter(bloc, '000000');
      await _enter(bloc, '654321');
      await _enter(bloc, '654321');
      await _settle(bloc, (s) => s.error != null);

      expect(bloc.state.step, JournalChangePinStep.current);
      expect(bloc.state.error, JournalChangePinError.wrongCurrentPin);
      // Nothing is retained from a refused attempt.
      expect(bloc.state.pin, isEmpty);
    });

    test('a lockout surfaces lockedUntil so the sheet can hand off', () async {
      final lockedUntil = DateTime.now().toUtc().add(const Duration(hours: 3));
      final repo = _FakeJournalRepository(
        changePinError: _lockedError(lockedUntil),
      );
      final bloc = await _ready(repo);
      addTearDown(bloc.close);

      await _enter(bloc, '111111');
      await _enter(bloc, '654321');
      await _enter(bloc, '654321');
      await _settle(bloc, (s) => s.lockedUntil != null);

      expect(bloc.state.lockedUntil, lockedUntil);
      expect(bloc.state.error, JournalChangePinError.locked);
    });

    test(
      'opening status failure blocks digits until a successful retry',
      () async {
        final repo = _FakeJournalRepository(statusError: _wrongCurrentPin);
        final bloc = await _ready(repo);
        addTearDown(bloc.close);

        expect(bloc.state.statusFailed, isTrue);
        await _enter(bloc, '123456');
        expect(bloc.state.pin, isEmpty);
        expect(bloc.state.step, JournalChangePinStep.current);

        repo.statusError = null;
        bloc.add(const JournalChangePinEvent.started());
        await _settle(bloc, (s) => !s.statusFailed);
        expect(repo.statusCalls, 2);
        await _enter(bloc, '123456');
        expect(bloc.state.step, JournalChangePinStep.newPin);
      },
    );

    test('unset PIN status does not enable the change-PIN keypad', () async {
      final repo = _FakeJournalRepository(
        pinStatus: const JournalPinStatus(set: false, unlocked: false),
      );
      final bloc = await _ready(repo);
      addTearDown(bloc.close);

      expect(bloc.state.needsSetup, isTrue);
      await _enter(bloc, '123456');
      expect(bloc.state.pin, isEmpty);
      expect(repo.changePinCalls, isEmpty);
    });

    test('delete removes the last digit of the step in progress', () async {
      final repo = _FakeJournalRepository();
      final bloc = await _ready(repo);
      addTearDown(bloc.close);

      await _enter(bloc, '123');
      bloc.add(const JournalChangePinEvent.deletePressed());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.pin, '12');
      expect(bloc.state.step, JournalChangePinStep.current);
    });

    test('ignores extra digits while a submit is in flight', () async {
      final repo = _FakeJournalRepository();
      final bloc = await _ready(repo);
      addTearDown(bloc.close);

      await _enter(bloc, '123456');
      await _enter(bloc, '654321');
      await _enter(bloc, '654321');
      // Typing during the request must not start a fourth step or re-submit.
      bloc.add(const JournalChangePinEvent.digitEntered(9));
      await _settle(bloc, (s) => s.isSuccess);

      expect(repo.changePinCalls, hasLength(1));
    });
  });
}

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({
    this.changePinError,
    this.statusError,
    this.pinStatus,
  });

  final ApiException? changePinError;
  ApiException? statusError;
  final JournalPinStatus? pinStatus;
  int statusCalls = 0;
  final changePinCalls = <(String, String, String)>[];

  @override
  Future<JournalPinStatus> getPinStatus() async {
    statusCalls++;
    if (statusError != null) throw statusError!;
    return pinStatus ?? const JournalPinStatus(set: true, unlocked: true);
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
  }) => throw UnimplementedError();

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
