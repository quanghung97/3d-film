import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response.dart';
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

final _failure = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: 'boom',
    error: ApiError(code: 'RES-001'),
  ),
);

/// The 15-minute idle re-lock (`journal.service.ts` `assertUnlocked()`).
final _relockError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'AUTH-013'),
  ),
);

/// The other half of the re-lock contract: no PIN hash at all. Compose has
/// always treated this as "needs the PIN screen" too, so the list must not
/// recognise a narrower set of codes than compose does.
final _pinRequiredError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'VAL-001', meta: {'reason': 'journal_pin_required'}),
  ),
);

void main() {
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

  group('JournalListBloc — Time Wheel (calendar)', () {
    test(
      'switching to the calendar tab loads the current month once',
      () async {
        final repo = _FakeJournalRepository(
          entriesPage1: const JournalEntryPage(
            entries: [],
            page: 1,
            limit: 20,
            total: 0,
            totalPages: 0,
            hasNextPage: false,
            hasPrevPage: false,
          ),
          calendarDays: const [
            JournalCalendarDay(day: '2026-09-05', hasJournal: true),
          ],
        );
        final bloc = JournalListBloc(repo);
        addTearDown(bloc.close);

        bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
        await bloc.stream.firstWhere((s) => s.calendarStatus.isSuccess);

        expect(bloc.state.tab, JournalListTab.calendar);
        expect(bloc.state.calendarDays.single.day, '2026-09-05');
        expect(repo.calendarMonthCalls, ['2026-09']);

        // Switching tab again does not re-fetch the same month.
        bloc.add(const JournalListEvent.tabChanged(JournalListTab.chronicle));
        bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
        await Future<void>.delayed(Duration.zero);
        expect(repo.calendarMonthCalls, ['2026-09']);
      },
    );

    test('calendarMonthChanged loads the requested month', () async {
      final repo = _FakeJournalRepository();
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
      await bloc.stream.firstWhere((s) => s.calendarStatus.isSuccess);

      bloc.add(const JournalListEvent.calendarMonthChanged(1));
      await Future<void>.delayed(Duration.zero);

      final expectedNextMonth = DateTime(
        DateTime.now().year,
        DateTime.now().month + 1,
      );
      expect(bloc.state.month, expectedNextMonth);
      expect(
        repo.calendarMonthCalls.last,
        endsWith('-${expectedNextMonth.month.toString().padLeft(2, '0')}'),
      );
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

      bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
      await bloc.stream.firstWhere((s) => s.calendarStatus.isSuccess);

      bloc.add(JournalListEvent.calendarDaySelected(day));
      await bloc.stream.firstWhere((s) => s.dayEntriesStatus.isSuccess);

      expect(bloc.state.selectedDay, day);
      expect(bloc.state.dayEntries.single.title, 'Moon notes');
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

      bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
      await bloc.stream.firstWhere((s) => s.unlockRequired);

      expect(bloc.state.unlockRequired, isTrue);
      expect(bloc.state.calendarStatus.isFailure, isFalse);
    });

    test('re-locked day entries ask for unlock', () async {
      final repo = _FakeJournalRepository(dayEntriesError: _relockError);
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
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

        bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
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

  final JournalEntryPage? entriesPage1;
  final JournalEntryPage? entriesPage2;
  final ApiException? entriesError;

  /// Fails only the `?day=` read, leaving the plain list read healthy — the
  /// three surfaces re-lock independently.
  final ApiException? dayEntriesError;
  final ApiException? calendarError;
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
      if (dayEntriesError != null) throw dayEntriesError!;
    } else {
      getEntriesCalls++;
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
