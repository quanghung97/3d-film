import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/analytics_events.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import '../../../../core/analytics/fake_analytics_service.dart';

final _pinRequiredError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'VAL-001', meta: {'reason': 'journal_pin_required'}),
  ),
);

final _unlockRequiredError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'AUTH-013'),
  ),
);

final _otherError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'SERVER-500'),
  ),
);

JournalEntry _entry({
  String id = 'entry-1',
  String body = 'existing body',
  String? title = 'existing title',
}) => JournalEntry(
  id: id,
  calendarDayId: 'day-1',
  body: body,
  title: title,
  entryTimestamp: DateTime.utc(2026),
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

/// Mục 9: create/update/delete each report the entry uuid and nothing else —
/// never the body or title (privacy concern 2 in the plan).
void _expectNoContent(FakeAnalyticsService analytics, String forbidden) {
  expect(
    analytics.events.map((e) => e.parameters.toString()).join(),
    isNot(contains(forbidden)),
  );
}

void main() {
  group('create mode', () {
    test('initial state is empty and not editing', () {
      final bloc = JournalComposeBloc(
        _FakeJournalRepository(),
        FakeAnalyticsService(),
      );
      addTearDown(bloc.close);

      expect(bloc.state.entryId, isNull);
      expect(bloc.state.title, isEmpty);
      expect(bloc.state.body, isEmpty);
      expect(bloc.state.isEditing, isFalse);
    });

    test('typing updates title/body draft', () async {
      final bloc = JournalComposeBloc(
        _FakeJournalRepository(),
        FakeAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(const JournalComposeEvent.titleChanged('My day'));
      bloc.add(const JournalComposeEvent.bodyChanged('Today was good.'));
      await bloc.stream.firstWhere((s) => s.body == 'Today was good.');

      expect(bloc.state.title, 'My day');
      expect(bloc.state.body, 'Today was good.');
    });

    test('saveRequested creates a new entry on success', () async {
      final repo = _FakeJournalRepository(
        createResult: _entry(id: 'new-1', title: 'My day'),
      );
      final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
      addTearDown(bloc.close);

      bloc.add(const JournalComposeEvent.titleChanged('My day'));
      bloc.add(const JournalComposeEvent.bodyChanged('Today was good.'));
      bloc.add(const JournalComposeEvent.saveRequested());
      await bloc.stream.firstWhere((s) => s.saveStatus.isSuccess);

      expect(repo.createCalls, 1);
      expect(repo.updateCalls, 0);
      expect(bloc.state.savedEntry?.id, 'new-1');
    });

    test('a create fires journal_entry_create with only the uuid', () async {
      final analytics = FakeAnalyticsService();
      final repo = _FakeJournalRepository(
        createResult: _entry(id: 'new-1', title: 'My day'),
      );
      final bloc = JournalComposeBloc(repo, analytics);
      addTearDown(bloc.close);

      bloc.add(const JournalComposeEvent.titleChanged('My day'));
      bloc.add(const JournalComposeEvent.bodyChanged('Today was good.'));
      bloc.add(const JournalComposeEvent.saveRequested());
      await bloc.stream.firstWhere((s) => s.saveStatus.isSuccess);

      expect(analytics.parametersOf(AnalyticsEvents.journalEntryCreate), {
        AnalyticsEvents.paramEntryId: 'new-1',
      });
      expect(
        analytics.names,
        isNot(contains(AnalyticsEvents.journalEntryUpdate)),
      );
      // Privacy: the entry's text must never reach analytics.
      _expectNoContent(analytics, 'Today was good.');
      _expectNoContent(analytics, 'My day');
    });

    test('an edit fires journal_entry_update, not create', () async {
      // The two are told apart by which repository call was made, not by the
      // response — an id comes back either way.
      final analytics = FakeAnalyticsService();
      final repo = _FakeJournalRepository(
        updateResult: _entry(id: 'existing-1', title: 'Edited'),
      );
      final bloc = JournalComposeBloc(repo, analytics);
      addTearDown(bloc.close);

      bloc.add(JournalComposeEvent.started(entry: _entry(id: 'existing-1')));
      bloc.add(const JournalComposeEvent.titleChanged('Edited'));
      bloc.add(const JournalComposeEvent.bodyChanged('Changed body.'));
      bloc.add(const JournalComposeEvent.saveRequested());
      await bloc.stream.firstWhere((s) => s.saveStatus.isSuccess);

      expect(analytics.parametersOf(AnalyticsEvents.journalEntryUpdate), {
        AnalyticsEvents.paramEntryId: 'existing-1',
      });
      expect(
        analytics.names,
        isNot(contains(AnalyticsEvents.journalEntryCreate)),
      );
    });

    test('a delete fires journal_entry_delete with the uuid', () async {
      final analytics = FakeAnalyticsService();
      final repo = _FakeJournalRepository();
      final bloc = JournalComposeBloc(repo, analytics);
      addTearDown(bloc.close);

      bloc.add(JournalComposeEvent.started(entry: _entry(id: 'doomed-1')));
      bloc.add(const JournalComposeEvent.deleteRequested());
      await bloc.stream.firstWhere((s) => s.deleteStatus.isSuccess);

      expect(analytics.parametersOf(AnalyticsEvents.journalEntryDelete), {
        AnalyticsEvents.paramEntryId: 'doomed-1',
      });
    });

    test('a failed save fires nothing', () async {
      // Only completed actions are measured; a failure would inflate counts.
      final analytics = FakeAnalyticsService();
      final repo = _FakeJournalRepository(createError: _pinRequiredError);
      final bloc = JournalComposeBloc(repo, analytics);
      addTearDown(bloc.close);

      bloc.add(const JournalComposeEvent.bodyChanged('Draft.'));
      bloc.add(const JournalComposeEvent.saveRequested());
      await bloc.stream.firstWhere((s) => s.unlockRequired);

      expect(analytics.names, isEmpty);
    });

    test('saveRequested is a no-op when the body is blank', () async {
      final repo = _FakeJournalRepository();
      final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
      addTearDown(bloc.close);

      bloc.add(const JournalComposeEvent.saveRequested());
      await Future<void>.delayed(Duration.zero);

      expect(repo.createCalls, 0);
      expect(bloc.state.saveStatus, AppBlocStatus.initial);
    });

    test(
      'VAL-001 journal_pin_required keeps the draft and flags unlockRequired',
      () async {
        final repo = _FakeJournalRepository(createError: _pinRequiredError);
        final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
        addTearDown(bloc.close);

        bloc.add(const JournalComposeEvent.titleChanged('My day'));
        bloc.add(const JournalComposeEvent.bodyChanged('Draft body.'));
        bloc.add(const JournalComposeEvent.saveRequested());
        await bloc.stream.firstWhere((s) => s.unlockRequired);

        expect(bloc.state.title, 'My day');
        expect(bloc.state.body, 'Draft body.');
        expect(bloc.state.unlockRequired, isTrue);
        expect(bloc.state.saveStatus, isNot(AppBlocStatus.failure));
      },
    );

    test(
      'AUTH-013 (re-lock mid-compose) keeps the draft and flags unlockRequired',
      () async {
        final repo = _FakeJournalRepository(createError: _unlockRequiredError);
        final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
        addTearDown(bloc.close);

        bloc.add(const JournalComposeEvent.bodyChanged('Draft survives.'));
        bloc.add(const JournalComposeEvent.saveRequested());
        await bloc.stream.firstWhere((s) => s.unlockRequired);

        expect(bloc.state.body, 'Draft survives.');
        expect(bloc.state.unlockRequired, isTrue);
      },
    );

    test(
      'unlockAcknowledged clears the flag without touching the draft',
      () async {
        final repo = _FakeJournalRepository(createError: _unlockRequiredError);
        final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
        addTearDown(bloc.close);

        bloc.add(const JournalComposeEvent.bodyChanged('Draft survives.'));
        bloc.add(const JournalComposeEvent.saveRequested());
        await bloc.stream.firstWhere((s) => s.unlockRequired);

        bloc.add(const JournalComposeEvent.unlockAcknowledged());
        await bloc.stream.firstWhere((s) => !s.unlockRequired);

        expect(bloc.state.unlockRequired, isFalse);
        expect(bloc.state.body, 'Draft survives.');
      },
    );

    test('an unrelated failure surfaces as a normal save failure', () async {
      final repo = _FakeJournalRepository(createError: _otherError);
      final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
      addTearDown(bloc.close);

      bloc.add(const JournalComposeEvent.bodyChanged('Draft body.'));
      bloc.add(const JournalComposeEvent.saveRequested());
      await bloc.stream.firstWhere((s) => s.saveStatus.isFailure);

      expect(bloc.state.unlockRequired, isFalse);
      expect(bloc.state.error, _otherError);
    });
  });

  group('edit mode', () {
    test('started(entry) hydrates the draft from the existing entry', () async {
      final bloc = JournalComposeBloc(
        _FakeJournalRepository(),
        FakeAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(JournalComposeEvent.started(entry: _entry()));
      await bloc.stream.firstWhere((s) => s.entryId != null);

      expect(bloc.state.entryId, 'entry-1');
      expect(bloc.state.title, 'existing title');
      expect(bloc.state.body, 'existing body');
      expect(bloc.state.isEditing, isTrue);
    });

    test('saveRequested updates the existing entry', () async {
      final repo = _FakeJournalRepository(
        updateResult: _entry(body: 'edited body'),
      );
      final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
      addTearDown(bloc.close);

      bloc.add(JournalComposeEvent.started(entry: _entry()));
      bloc.add(const JournalComposeEvent.bodyChanged('edited body'));
      bloc.add(const JournalComposeEvent.saveRequested());
      await bloc.stream.firstWhere((s) => s.saveStatus.isSuccess);

      expect(repo.updateCalls, 1);
      expect(repo.createCalls, 0);
      expect(repo.lastUpdateId, 'entry-1');
    });

    test('deleteRequested deletes the entry on success', () async {
      final repo = _FakeJournalRepository();
      final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
      addTearDown(bloc.close);

      bloc.add(JournalComposeEvent.started(entry: _entry()));
      bloc.add(const JournalComposeEvent.deleteRequested());
      await bloc.stream.firstWhere((s) => s.deleteStatus.isSuccess);

      expect(repo.deleteCalls, 1);
      expect(repo.lastDeleteId, 'entry-1');
    });

    test(
      'deleteRequested re-locked mid-flow keeps the draft, flags unlock',
      () async {
        final repo = _FakeJournalRepository(deleteError: _unlockRequiredError);
        final bloc = JournalComposeBloc(repo, FakeAnalyticsService());
        addTearDown(bloc.close);

        bloc.add(JournalComposeEvent.started(entry: _entry()));
        bloc.add(const JournalComposeEvent.deleteRequested());
        await bloc.stream.firstWhere((s) => s.unlockRequired);

        expect(bloc.state.entryId, 'entry-1');
        expect(bloc.state.deleteStatus, isNot(AppBlocStatus.failure));
      },
    );
  });
}

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({
    this.createResult,
    this.createError,
    this.updateResult,
    this.deleteError,
  });

  final JournalEntry? createResult;
  final ApiException? createError;
  final JournalEntry? updateResult;
  final ApiException? deleteError;

  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  String? lastUpdateId;
  String? lastDeleteId;

  @override
  Future<JournalEntry> createEntry({
    required String body,
    String? title,
  }) async {
    createCalls++;
    if (createError != null) throw createError!;
    return createResult ??
        JournalEntry(
          id: 'created',
          calendarDayId: 'day-1',
          body: body,
          title: title,
          entryTimestamp: DateTime.utc(2026),
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        );
  }

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) async {
    updateCalls++;
    lastUpdateId = id;
    return updateResult ??
        JournalEntry(
          id: id,
          calendarDayId: 'day-1',
          body: body,
          title: title,
          entryTimestamp: DateTime.utc(2026),
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        );
  }

  @override
  Future<void> deleteEntry(String id) async {
    deleteCalls++;
    lastDeleteId = id;
    if (deleteError != null) throw deleteError!;
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) =>
      throw UnimplementedError();

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) => throw UnimplementedError();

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
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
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
}
