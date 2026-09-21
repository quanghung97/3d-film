import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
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

        bloc.add(
          const JournalListEvent.tabChanged(JournalListTab.calendar),
        );
        await bloc.stream.firstWhere((s) => s.calendarStatus.isSuccess);

        expect(bloc.state.tab, JournalListTab.calendar);
        expect(bloc.state.calendarDays.single.day, '2026-09-05');
        expect(repo.calendarMonthCalls, ['2026-09']);

        // Switching tab again does not re-fetch the same month.
        bloc.add(
          const JournalListEvent.tabChanged(JournalListTab.chronicle),
        );
        bloc.add(
          const JournalListEvent.tabChanged(JournalListTab.calendar),
        );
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
      expect(repo.calendarMonthCalls.last, endsWith(
        '-${expectedNextMonth.month.toString().padLeft(2, '0')}',
      ));
    });

    test('calendarDaySelected loads that day\'s entries', () async {
      final day = DateTime(2026, 9, 12);
      final repo = _FakeJournalRepository(
        dayEntries: {'2026-09-12': [_entry('c', title: 'Moon notes')]},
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
}

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({
    this.entriesPage1,
    this.entriesPage2,
    this.entriesError,
    this.calendarDays = const [],
    this.dayEntries = const {},
  });

  final JournalEntryPage? entriesPage1;
  final JournalEntryPage? entriesPage2;
  final ApiException? entriesError;
  final List<JournalCalendarDay> calendarDays;
  final Map<String, List<JournalEntry>> dayEntries;

  int getEntriesCalls = 0;
  final calendarMonthCalls = <String>[];

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    getEntriesCalls++;
    if (entriesError != null) throw entriesError!;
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
    return calendarDays;
  }

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<void> resetPin({required String pin, required String confirmPin}) =>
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
  Future<bool> toggleAiOptin() => throw UnimplementedError();
}
