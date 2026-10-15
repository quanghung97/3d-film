import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';

JournalEntry _entry(String id, {String? title}) => JournalEntry(
  id: id,
  calendarDayId: 'day-$id',
  body: 'body $id',
  title: title,
  entryTimestamp: DateTime(2026, 9, id.hashCode.abs() % 28 + 1),
  createdAt: DateTime(2026, 9),
  updatedAt: DateTime(2026, 9),
);

const _failure = AppFailure(AppFailureReason.resourceNotFound);

/// The 15-minute idle re-lock (`journal.service.ts` `assertUnlocked()`).
const _relockError = AppFailure(AppFailureReason.journalUnlockRequired);

/// The other half of the re-lock contract: no PIN hash at all. Compose has
/// always treated this as "needs the PIN screen" too, so the list must not
/// recognise a narrower set of codes than compose does.
const _pinRequiredError = AppFailure(AppFailureReason.journalPinRequired);

void main() {
  group('JournalListBloc — visit access', () {
    test('a concealed visit ignores protected read events', () async {
      final repo = _FakeJournalRepository();
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);
      bloc.setVisitAccess(
        visit: 1,
        authorized: false,
        month: DateTime(2026, 9),
      );

      bloc
        ..add(const JournalListEvent.started())
        ..add(const JournalListEvent.refreshed())
        ..add(JournalListEvent.calendarMonthShown(DateTime(2026, 9)))
        ..add(JournalListEvent.calendarDaySelected(DateTime(2026, 9, 12)));
      await Future<void>.delayed(Duration.zero);

      expect(repo.getEntriesCalls, 0);
      expect(repo.calendarMonthCalls, isEmpty);
      expect(repo.dayEntriesCalls, 0);
    });

    for (final failOldRead in [false, true]) {
      test(
        'a new visit replaces a pending read (old failure: $failOldRead)',
        () async {
          final repo = _FakeJournalRepository();
          final pending = Completer<JournalEntryPage>();
          repo.nextEntriesRead = pending;
          final bloc = JournalListBloc(repo);
          addTearDown(bloc.close);
          bloc.setVisitAccess(
            visit: 1,
            authorized: true,
            month: DateTime(2026, 9),
          );
          await Future<void>.delayed(Duration.zero);
          expect(repo.getEntriesCalls, 1);

          bloc.setVisitAccess(
            visit: 2,
            authorized: false,
            month: DateTime(2026, 9),
          );
          repo.entriesPage1 = JournalEntryPage(
            entries: [_entry('current')],
            page: 1,
            limit: 20,
            total: 1,
            totalPages: 1,
            hasNextPage: false,
            hasPrevPage: false,
          );
          bloc.setVisitAccess(
            visit: 3,
            authorized: true,
            month: DateTime(2026, 9),
            selectedDay: DateTime(2026, 9, 12),
          );
          await Future<void>.delayed(Duration.zero);
          expect(repo.getEntriesCalls, 2);
          expect(bloc.state.entries.single.id, 'current');
          final monthReads = repo.calendarMonthCalls.length;
          final dayReads = repo.dayEntriesCalls;

          if (failOldRead) {
            pending.completeError(_relockError);
          } else {
            pending.complete(
              const JournalEntryPage(
                entries: [],
                page: 1,
                limit: 20,
                total: 0,
                totalPages: 0,
                hasNextPage: false,
                hasPrevPage: false,
              ),
            );
          }
          await Future<void>.delayed(Duration.zero);

          expect(bloc.state.entries.single.id, 'current');
          expect(bloc.state.unlockRequired, isFalse);
          expect(repo.calendarMonthCalls.length, monthReads);
          expect(repo.dayEntriesCalls, dayReads);
          expect(bloc.state.selectedDay, DateTime(2026, 9, 12));
        },
      );
    }

    test(
      'abandoned month and day failures cannot request another PIN',
      () async {
        final repo = _FakeJournalRepository();
        final monthRead = Completer<List<JournalCalendarDay>>();
        final dayRead = Completer<JournalEntryPage>();
        repo.nextCalendarRead = monthRead;
        final bloc = JournalListBloc(repo);
        addTearDown(bloc.close);
        bloc.setVisitAccess(
          visit: 1,
          authorized: true,
          month: DateTime(2026, 9),
        );
        await Future<void>.delayed(Duration.zero);
        repo.nextDayRead = dayRead;
        bloc.add(JournalListEvent.calendarDaySelected(DateTime(2026, 9, 12)));
        await Future<void>.delayed(Duration.zero);

        bloc.setVisitAccess(
          visit: 2,
          authorized: false,
          month: DateTime(2026, 9),
        );
        bloc.setVisitAccess(
          visit: 3,
          authorized: true,
          month: DateTime(2026, 10),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.month, DateTime(2026, 10));
        expect(bloc.state.calendarStatus.isSuccess, isTrue);
        expect(bloc.state.selectedDay, isNull);

        monthRead.completeError(_relockError);
        dayRead.completeError(_relockError);
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.unlockRequired, isFalse);
        expect(bloc.state.calendarStatus.isSuccess, isTrue);
        expect(bloc.state.selectedDay, isNull);
      },
    );

    test(
      'queued activation from an abandoned visit cannot refresh a new one',
      () async {
        final repo = _FakeJournalRepository();
        final bloc = JournalListBloc(repo);
        addTearDown(bloc.close);
        bloc.setVisitAccess(
          visit: 1,
          authorized: true,
          month: DateTime(2026, 9),
        );
        bloc.setVisitAccess(
          visit: 2,
          authorized: false,
          month: DateTime(2026, 9),
        );
        bloc.setVisitAccess(
          visit: 3,
          authorized: true,
          month: DateTime(2026, 10),
        );
        await Future<void>.delayed(Duration.zero);
        expect(repo.getEntriesCalls, 1);
        expect(repo.calendarMonthCalls, ['2026-10']);
      },
    );

    test('resume retries a read interrupted by concealment', () async {
      final repo = _FakeJournalRepository();
      final pending = Completer<JournalEntryPage>();
      repo.nextEntriesRead = pending;
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);
      bloc.setVisitAccess(visit: 1, authorized: true, month: DateTime(2026, 9));
      await Future<void>.delayed(Duration.zero);
      bloc.setVisitAccess(
        visit: 1,
        authorized: false,
        month: DateTime(2026, 9),
      );
      await Future<void>.delayed(Duration.zero);
      bloc.setVisitAccess(
        visit: 2,
        authorized: true,
        month: DateTime(2026, 9),
        refresh: false,
      );
      await Future<void>.delayed(Duration.zero);
      expect(repo.getEntriesCalls, 2);
      expect(bloc.state.status.isSuccess, isTrue);
      pending.completeError(_relockError);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.unlockRequired, isFalse);
    });

    test(
      'a changed day never reuses another day cache while refreshing',
      () async {
        final repo = _FakeJournalRepository(
          dayEntries: {
            '2026-09-12': [_entry('old-day')],
          },
        );
        final bloc = JournalListBloc(repo);
        addTearDown(bloc.close);
        bloc.setVisitAccess(
          visit: 1,
          authorized: true,
          month: DateTime(2026, 9),
          selectedDay: DateTime(2026, 9, 12),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.dayEntries.single.id, 'old-day');
        bloc.setVisitAccess(
          visit: 2,
          authorized: false,
          month: DateTime(2026, 9),
          selectedDay: DateTime(2026, 9, 12),
        );
        await Future<void>.delayed(Duration.zero);
        final pending = Completer<JournalEntryPage>();
        repo.nextEntriesRead = pending;
        bloc.setVisitAccess(
          visit: 3,
          authorized: true,
          month: DateTime(2026, 9),
          selectedDay: DateTime(2026, 9, 13),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.selectedDay, DateTime(2026, 9, 13));
        expect(bloc.state.dayEntries, isEmpty);
        expect(bloc.state.dayEntriesStatus.isInitial, isTrue);
        pending.complete(
          const JournalEntryPage(
            entries: [],
            page: 1,
            limit: 20,
            total: 0,
            totalPages: 0,
            hasNextPage: false,
            hasPrevPage: false,
          ),
        );
        await Future<void>.delayed(Duration.zero);
      },
    );

    test('repeated activation does not duplicate reads', () async {
      final repo = _FakeJournalRepository();
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);
      for (var time = 0; time < 2; time++) {
        bloc.setVisitAccess(
          visit: 1,
          authorized: true,
          month: DateTime(2026, 9),
        );
        await Future<void>.delayed(Duration.zero);
      }
      expect(repo.getEntriesCalls, 1);
      expect(repo.calendarMonthCalls, ['2026-09']);
    });
  });

  group('JournalListBloc — Chronicle List', () {
    test('started loads the first page', () async {
      final repo = _FakeJournalRepository(
        entriesPage1: JournalEntryPage(
          entries: [_entry('a'), _entry('b')],
          page: 1,
          limit: 20,
          total: 2,
          totalPages: 1,
          hasNextPage: false,
          hasPrevPage: false,
        ),
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      expect(bloc.state.entries.map((e) => e.id), ['a', 'b']);
      expect(bloc.state.hasNextPage, isFalse);
      expect(repo.getEntriesCalls, 1);
    });

    test('a failed first page surfaces the error', () async {
      final repo = _FakeJournalRepository(entriesError: _failure);
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isFailure);

      expect(bloc.state.error, _failure);
    });

    test('loadMoreRequested appends the next page', () async {
      final repo = _FakeJournalRepository(
        entriesPage1: JournalEntryPage(
          entries: [_entry('a')],
          page: 1,
          limit: 20,
          total: 2,
          totalPages: 2,
          hasNextPage: true,
          hasPrevPage: false,
        ),
        entriesPage2: JournalEntryPage(
          entries: [_entry('b')],
          page: 2,
          limit: 20,
          total: 2,
          totalPages: 2,
          hasNextPage: false,
          hasPrevPage: true,
        ),
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      bloc.add(const JournalListEvent.loadMoreRequested());
      await bloc.stream.firstWhere(
        (s) => s.entries.length == 2 && !s.isLoadingMore,
      );

      expect(bloc.state.entries.map((e) => e.id), ['a', 'b']);
      expect(bloc.state.hasNextPage, isFalse);
    });

    test('loadMoreRequested is a no-op when there is no next page', () async {
      final repo = _FakeJournalRepository(
        entriesPage1: JournalEntryPage(
          entries: [_entry('a')],
          page: 1,
          limit: 20,
          total: 1,
          totalPages: 1,
          hasNextPage: false,
          hasPrevPage: false,
        ),
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      bloc.add(const JournalListEvent.loadMoreRequested());
      await Future<void>.delayed(Duration.zero);

      expect(repo.getEntriesCalls, 1);
    });
  });

  group('JournalListBloc — Calendar month and day', () {
    test('calendarMonthShown loads that month\'s markers once', () async {
      final repo = _FakeJournalRepository(
        calendarDays: const [
          JournalCalendarDay(day: '2026-09-05', hasJournal: true),
        ],
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(JournalListEvent.calendarMonthShown(DateTime(2026, 9)));
      await bloc.stream.firstWhere((s) => s.calendarStatus.isSuccess);

      expect(bloc.state.month, DateTime(2026, 9));
      expect(bloc.state.calendarDays.single.day, '2026-09-05');
      expect(repo.calendarMonthCalls, ['2026-09']);

      // Showing the same month again (re-entering the sub-tab) does not
      // re-fetch it.
      bloc.add(JournalListEvent.calendarMonthShown(DateTime(2026, 9)));
      await Future<void>.delayed(Duration.zero);
      expect(repo.calendarMonthCalls, ['2026-09']);
    });

    test('showing another month loads it and drops the picked day', () async {
      final repo = _FakeJournalRepository(
        dayEntries: {
          '2026-09-12': [_entry('c', title: 'Moon notes')],
        },
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(JournalListEvent.calendarMonthShown(DateTime(2026, 9)));
      bloc.add(JournalListEvent.calendarDaySelected(DateTime(2026, 9, 12)));
      await bloc.stream.firstWhere((s) => s.dayEntriesStatus.isSuccess);

      bloc.add(JournalListEvent.calendarMonthShown(DateTime(2026, 10)));
      await bloc.stream.firstWhere(
        (s) => s.month == DateTime(2026, 10) && s.calendarStatus.isSuccess,
      );

      expect(repo.calendarMonthCalls, ['2026-09', '2026-10']);
      expect(bloc.state.selectedDay, isNull);
      expect(bloc.state.dayEntries, isEmpty);
    });

    test('calendarDaySelected loads that day\'s entries', () async {
      final day = DateTime(2026, 9, 12);
      final repo = _FakeJournalRepository(
        dayEntries: {
          '2026-09-12': [_entry('c', title: 'Moon notes')],
        },
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(JournalListEvent.calendarDaySelected(day));
      await bloc.stream.firstWhere((s) => s.dayEntriesStatus.isSuccess);

      expect(bloc.state.selectedDay, day);
      expect(bloc.state.dayEntries.single.title, 'Moon notes');
    });

    test('calendarDayCleared returns to every entry', () async {
      final repo = _FakeJournalRepository(
        dayEntries: {
          '2026-09-12': [_entry('c', title: 'Moon notes')],
        },
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(JournalListEvent.calendarDaySelected(DateTime(2026, 9, 12)));
      await bloc.stream.firstWhere((s) => s.dayEntriesStatus.isSuccess);

      bloc.add(const JournalListEvent.calendarDayCleared());
      await bloc.stream.firstWhere((s) => s.selectedDay == null);

      expect(bloc.state.dayEntries, isEmpty);
      expect(bloc.state.dayEntriesStatus, AppBlocStatus.initial);
    });
  });

  /// Idling 15 minutes on the list re-locks the journal server-side, so the
  /// next read throws AUTH-013. Treating that as an ordinary failure leaves
  /// the user staring at a dead screen with no way back in; it has to raise
  /// the same `unlockRequired` flag compose does, so the screen can push the
  /// PIN route.
  group('JournalListBloc — idle re-lock', () {
    test('a re-locked first page asks for unlock instead of failing', () async {
      final repo = _FakeJournalRepository(entriesError: _relockError);
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.started());
      await bloc.stream.firstWhere((s) => s.unlockRequired);

      expect(bloc.state.unlockRequired, isTrue);
      expect(bloc.state.status.isFailure, isFalse);
    });

    test('VAL-001 journal_pin_required also asks for unlock', () async {
      // Compose recognises both codes; the list must not recognise fewer.
      final repo = _FakeJournalRepository(entriesError: _pinRequiredError);
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.started());
      await bloc.stream.firstWhere((s) => s.unlockRequired);

      expect(bloc.state.unlockRequired, isTrue);
    });

    test('an ordinary failure still surfaces as a failure', () async {
      final repo = _FakeJournalRepository(entriesError: _failure);
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isFailure);

      expect(bloc.state.unlockRequired, isFalse);
      expect(bloc.state.error, _failure);
    });

    test('a re-locked calendar month asks for unlock', () async {
      final repo = _FakeJournalRepository(calendarError: _relockError);
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(JournalListEvent.calendarMonthShown(DateTime(2026, 9)));
      await bloc.stream.firstWhere((s) => s.unlockRequired);

      expect(bloc.state.unlockRequired, isTrue);
      expect(bloc.state.calendarStatus.isFailure, isFalse);
    });

    test('re-locked day entries ask for unlock', () async {
      final repo = _FakeJournalRepository(dayEntriesError: _relockError);
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(JournalListEvent.calendarMonthShown(DateTime(2026, 9)));
      await bloc.stream.firstWhere((s) => s.calendarStatus.isSuccess);

      bloc.add(JournalListEvent.calendarDaySelected(DateTime(2026, 9, 12)));
      await bloc.stream.firstWhere((s) => s.unlockRequired);

      expect(bloc.state.unlockRequired, isTrue);
      expect(bloc.state.dayEntriesStatus.isFailure, isFalse);
    });

    test(
      'unlockAcknowledged clears the flag and retries only the failed surface',
      () async {
        // Reloading all three blindly would fire two extra requests the user
        // never asked for — and on the chronicle tab, re-fetch a calendar
        // month that was never opened.
        final repo = _FakeJournalRepository(entriesError: _relockError);
        final bloc = JournalListBloc(repo);
        addTearDown(bloc.close);

        bloc.add(const JournalListEvent.started());
        await bloc.stream.firstWhere((s) => s.unlockRequired);
        expect(repo.getEntriesCalls, 1);

        bloc.add(const JournalListEvent.unlockAcknowledged());
        await bloc.stream.firstWhere((s) => !s.unlockRequired);

        expect(bloc.state.unlockRequired, isFalse);
        expect(repo.getEntriesCalls, 2);
        // The calendar was never the surface that failed — leave it alone.
        expect(repo.calendarMonthCalls, isEmpty);
        expect(repo.dayEntriesCalls, 0);
      },
    );

    test(
      'unlockAcknowledged after a calendar re-lock retries the calendar',
      () async {
        final repo = _FakeJournalRepository(calendarError: _relockError);
        final bloc = JournalListBloc(repo);
        addTearDown(bloc.close);

        bloc.add(JournalListEvent.calendarMonthShown(DateTime(2026, 9)));
        await bloc.stream.firstWhere((s) => s.unlockRequired);
        expect(repo.calendarMonthCalls.length, 1);

        bloc.add(const JournalListEvent.unlockAcknowledged());
        await bloc.stream.firstWhere((s) => !s.unlockRequired);

        expect(repo.calendarMonthCalls.length, 2);
        expect(repo.getEntriesCalls, 0);
      },
    );
  });
}

final class _FakeJournalRepository implements IJournalRepository {
  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async => DateTime.now().toUtc();

  @override
  Future<void> lock() async {}

  _FakeJournalRepository({
    this.entriesPage1,
    this.entriesPage2,
    this.entriesError,
    this.dayEntriesError,
    this.calendarError,
    this.calendarDays = const [],
    this.dayEntries = const {},
  });

  JournalEntryPage? entriesPage1;
  Completer<JournalEntryPage>? nextEntriesRead;
  Completer<JournalEntryPage>? nextDayRead;
  Completer<List<JournalCalendarDay>>? nextCalendarRead;
  final JournalEntryPage? entriesPage2;
  final AppFailure? entriesError;

  /// Fails only the `?day=` read, leaving the plain list read healthy — the
  /// three surfaces re-lock independently.
  final AppFailure? dayEntriesError;
  final AppFailure? calendarError;
  final List<JournalCalendarDay> calendarDays;
  final Map<String, List<JournalEntry>> dayEntries;

  int getEntriesCalls = 0;
  int dayEntriesCalls = 0;
  final calendarMonthCalls = <String>[];

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    if (day != null) {
      dayEntriesCalls++;
      if (nextDayRead case final pending?) {
        nextDayRead = null;
        return pending.future;
      }
      if (dayEntriesError != null) throw dayEntriesError!;
    } else {
      getEntriesCalls++;
      if (nextEntriesRead case final pending?) {
        nextEntriesRead = null;
        return pending.future;
      }
      if (entriesError != null) throw entriesError!;
    }
    if (day != null) {
      final entries = dayEntries[day] ?? const <JournalEntry>[];
      return JournalEntryPage(
        entries: entries,
        page: 1,
        limit: limit,
        total: entries.length,
        totalPages: 1,
        hasNextPage: false,
        hasPrevPage: false,
      );
    }
    if (page == 1) {
      return entriesPage1 ??
          const JournalEntryPage(
            entries: [],
            page: 1,
            limit: 20,
            total: 0,
            totalPages: 0,
            hasNextPage: false,
            hasPrevPage: false,
          );
    }
    return entriesPage2!;
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async {
    calendarMonthCalls.add(month);
    if (nextCalendarRead case final pending?) {
      nextCalendarRead = null;
      return pending.future;
    }
    if (calendarError != null) throw calendarError!;
    return calendarDays;
  }

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<JournalPinStatus> getPinStatus() {
    throw UnimplementedError();
  }

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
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
