import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/core/network/journal_lease_interceptor.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/data/journal/models/requests/journal_lease_request.dart';
import 'package:astara/data/journal/models/responses/journal_keepalive_response.dart';
import 'package:astara/data/journal/models/responses/journal_lock_response.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/journal/apis/journal_api.dart';
import 'package:astara/data/journal/models/requests/create_journal_entry_request.dart';
import 'package:astara/data/journal/models/requests/change_pin_request.dart';
import 'package:astara/data/journal/models/requests/reset_pin_request.dart';
import 'package:astara/data/journal/models/requests/reauth_pin_request.dart';
import 'package:astara/data/journal/models/requests/set_ai_optin_request.dart';
import 'package:astara/data/journal/models/requests/set_pin_request.dart';
import 'package:astara/data/journal/models/requests/unlock_request.dart';
import 'package:astara/data/journal/models/requests/update_journal_entry_request.dart';
import 'package:astara/data/journal/models/responses/journal_ai_optin_response.dart';
import 'package:astara/data/journal/models/responses/journal_calendar_day_response.dart';
import 'package:astara/data/journal/models/responses/journal_delete_entry_response.dart';
import 'package:astara/data/journal/models/responses/journal_entry_response.dart';
import 'package:astara/data/journal/models/responses/journal_pin_change_response.dart';
import 'package:astara/data/journal/models/responses/journal_pin_reset_response.dart';
import 'package:astara/data/journal/models/responses/journal_pin_reauth_response.dart';
import 'package:astara/data/journal/models/responses/journal_pin_set_response.dart';
import 'package:astara/data/journal/models/responses/journal_pin_status_response.dart';
import 'package:astara/data/journal/models/responses/journal_unlock_response.dart';
import 'package:astara/data/journal/repositories/journal_repository_impl.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';

import 'package:astara/core/analytics/event_tracking_manager.dart';
import '../../../core/analytics/fake_analytics_service.dart';
import '../../../support/journal_wire_golden.dart';
import '../../../support/journal_wire_golden_fixtures.dart';

void main() {
  group('JournalRepositoryImpl', () {
    test('setPin sends the pin pair and completes without throwing on '
        'success', () async {
      final api = _FakeJournalApi();
      final lease = JournalLeaseStore();
      final repository = JournalRepositoryImpl(api, lease);

      await repository.setPin(pin: '123456', confirmPin: '123456');

      expect(api.setPinCalls, [('123456', '123456')]);
      expect(lease.leaseId, 'lease-set');
    });

    test('unlock throws a journalLockedOut AppFailure from the golden '
        'lockedError envelope', () async {
      final lockedJson = journalGolden('lockedError');
      final api = _FakeJournalApi()
        ..unlockResponse = ApiResponse<JournalUnlockResponse>.fromJson(
          lockedJson,
          (json) =>
              JournalUnlockResponse.fromJson(json! as Map<String, dynamic>),
        );
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      await expectLater(
        repository.unlock(pin: '000000'),
        throwsA(
          isA<AppFailure>().having(
            (f) => f.reason,
            'reason',
            AppFailureReason.journalLockedOut,
          ),
        ),
      );
    });

    test('resetPin sends the new pin pair', () async {
      final api = _FakeJournalApi();
      final lease = JournalLeaseStore();
      final repository = JournalRepositoryImpl(api, lease);

      await repository.resetPin(
        pin: '654321',
        confirmPin: '654321',
        resetToken: 'reset-token',
      );

      expect(api.resetPinCalls, [('654321', '654321')]);
      expect(lease.leaseId, 'lease-reset');
    });

    test(
      'successful unlock stores the lease; leaving the tab clears it',
      () async {
        final api = _FakeJournalApi();
        final lease = JournalLeaseStore();
        final repository = JournalRepositoryImpl(api, lease);

        await repository.unlock(pin: '123456');
        expect(lease.leaseId, 'lease-unlock');
        await repository.lock();
        expect(api.lockCalls, ['lease-unlock']);
        expect(lease.leaseId, isNull);
      },
    );

    test('failed unlock does not replace the previous lease', () async {
      final api = _FakeJournalApi()
        ..unlockResponse = const ApiResponse(
          success: false,
          message: 'Wrong PIN',
          error: ApiError(code: 'VAL-001'),
        );
      final lease = JournalLeaseStore()..leaseId = 'previous-lease';
      final repository = JournalRepositoryImpl(api, lease);

      await expectLater(
        repository.unlock(pin: '000000'),
        throwsA(isA<AppFailure>()),
      );
      expect(lease.leaseId, 'previous-lease');
    });

    test('status never authorizes a visit without a new PIN', () async {
      final api = _FakeJournalApi()
        ..pinStatusResponse = const ApiResponse(
          success: true,
          message: 'OK',
          data: JournalPinStatusResponse(
            set: true,
            unlocked: true,
            leaseId: 'status-lease',
          ),
        );
      final lease = JournalLeaseStore();
      final repository = JournalRepositoryImpl(api, lease);

      await repository.getPinStatus();
      expect(lease.leaseId, isNull);
      api.pinStatusResponse = const ApiResponse(
        success: true,
        message: 'OK',
        data: JournalPinStatusResponse(set: true, unlocked: false),
      );
      await repository.getPinStatus();
      expect(lease.leaseId, isNull);
    });

    test(
      'keepalive sends the active lease and returns the new deadline',
      () async {
        final api = _FakeJournalApi();
        final lease = JournalLeaseStore()..leaseId = 'lease-unlock';
        final repository = JournalRepositoryImpl(api, lease);

        final deadline = await repository.keepalive();
        expect(api.keepaliveCalls, ['lease-unlock']);
        expect(deadline, DateTime.utc(2026, 9, 22, 14, 15));
      },
    );

    test('late lock response cannot erase a newer unlock lease', () async {
      final api = _FakeJournalApi()..delayLock = true;
      final lease = JournalLeaseStore()..leaseId = 'old-lease';
      final repository = JournalRepositoryImpl(api, lease);

      final locking = repository.lock();
      await repository.unlock(pin: '123456');
      api.completeLock();
      await locking;
      expect(lease.leaseId, 'lease-unlock');
    });

    test('explicit clearLease discards the lease without a network call', () {
      final api = _FakeJournalApi();
      final lease = JournalLeaseStore()..leaseId = 'lease-unlock';
      final repository = JournalRepositoryImpl(api, lease);

      repository.clearLease();
      expect(lease.leaseId, isNull);
      expect(api.lockCalls, isEmpty);
    });

    test('lock clears local lease even if the network fails', () async {
      final api = _FakeJournalApi()..lockShouldThrow = true;
      final lease = JournalLeaseStore()..leaseId = 'lease-unlock';
      final repository = JournalRepositoryImpl(api, lease);

      await expectLater(repository.lock(), throwsA(isA<AppFailure>()));
      expect(lease.leaseId, isNull);
    });

    test(
      'changePin sends the field names the backend golden captured',
      () async {
        // Read from the captured contract rather than hand-typed strings: a
        // backend rename would otherwise only surface as a runtime 400.
        final golden = journalGolden('changePinRequest');
        final api = _FakeJournalApi();
        final repository = JournalRepositoryImpl(api, JournalLeaseStore());

        await repository.changePin(
          currentPin: golden['currentPin'] as String,
          newPin: golden['newPin'] as String,
          confirmNewPin: golden['confirmNewPin'] as String,
        );

        expect(api.changePinCalls, [
          (
            golden['currentPin'] as String,
            golden['newPin'] as String,
            golden['confirmNewPin'] as String,
          ),
        ]);
        // The request model must serialize to exactly the captured wire shape.
        expect(
          ChangePinRequest(
            currentPin: golden['currentPin'] as String,
            newPin: golden['newPin'] as String,
            confirmNewPin: golden['confirmNewPin'] as String,
          ).toJson(),
          golden,
        );
      },
    );

    test(
      'changePin surfaces a wrong-current-PIN refusal as a typed failure',
      () async {
        final golden = journalGolden('wrongCurrentPinError');
        final api = _FakeJournalApi()
          ..changePinShouldThrow = ApiException.fromResponse(
            ApiResponse<dynamic>(
              success: false,
              message: golden['message'] as String,
              error: ApiError(
                code:
                    (golden['error'] as Map<String, dynamic>)['code'] as String,
                meta:
                    (golden['error'] as Map<String, dynamic>)['meta']
                        as Map<String, dynamic>,
              ),
            ),
          );
        final repository = JournalRepositoryImpl(api, JournalLeaseStore());

        await expectLater(
          repository.changePin(
            currentPin: '000000',
            newPin: '112233',
            confirmNewPin: '112233',
          ),
          throwsA(
            isA<AppFailure>()
                .having(
                  (f) => f.reason,
                  'reason',
                  AppFailureReason.journalWrongCurrentPin,
                )
                .having((f) => f.attemptsLeft, 'attemptsLeft', 2),
          ),
        );
      },
    );

    test('getEntries maps entries and the golden entriesPageMeta onto the '
        'domain page', () async {
      final entryJson = journalGolden('entryWithTitle');
      final metaJson = journalGolden('entriesPageMeta');
      final api = _FakeJournalApi()
        ..entriesResponse = ApiResponse<List<JournalEntryResponse>>(
          success: true,
          message: 'OK',
          data: [
            JournalEntryResponse.fromJson(
              resolveJournalGoldenPlaceholders('entryWithTitle'),
            ),
          ],
          meta: ApiPaginationMeta.fromJson(metaJson),
        );
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      final page = await repository.getEntries(limit: 1);

      expect(page.entries, hasLength(1));
      expect(page.entries.single.body, entryJson['body']);
      expect(page.entries.single.title, entryJson['title']);
      expect(page.page, metaJson['page']);
      expect(page.total, metaJson['total']);
      expect(page.totalPages, metaJson['totalPages']);
      expect(page.hasNextPage, metaJson['hasNextPage']);
      expect(page.hasPrevPage, metaJson['hasPrevPage']);
    });

    test('getEntries forwards the optional day filter', () async {
      final api = _FakeJournalApi();
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      await repository.getEntries(day: '2026-10-19');

      expect(api.getEntriesCalls, [(1, 20, '2026-10-19')]);
    });

    test('getPinStatus maps the gate response', () async {
      final api = _FakeJournalApi()
        ..pinStatusResponse = const ApiResponse<JournalPinStatusResponse>(
          success: true,
          message: 'OK',
          data: JournalPinStatusResponse(set: true, unlocked: false),
        );
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      final status = await repository.getPinStatus();

      expect(status, isA<JournalPinStatus>());
      expect(status.set, isTrue);
      expect(status.unlocked, isFalse);
      expect(api.getPinStatusCalls, 1);
    });

    test('getCalendarMonth maps the golden calendarMonth list', () async {
      final dayJson =
          journalGoldenList('calendarMonth').first as Map<String, dynamic>;
      final api = _FakeJournalApi()
        ..calendarResponse = ApiResponse<List<JournalCalendarDayResponse>>(
          success: true,
          message: 'OK',
          data: [JournalCalendarDayResponse.fromJson(dayJson)],
        );
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      final days = await repository.getCalendarMonth('2026-10');

      expect(days.single.hasJournal, dayJson['hasJournal']);
      // UC-JOUR-S-02: the contract carries both markers. Read from the golden
      // so a backend rename fails here rather than silently parsing to false.
      expect(dayJson.containsKey('hasEvent'), isTrue);
      expect(days.single.hasEvent, dayJson['hasEvent']);
    });

    test('getCalendarMonth parses an event-only day', () async {
      // The backend no longer filters these out, so the client has to survive
      // a day with no journal entry on it.
      final api = _FakeJournalApi()
        ..calendarResponse =
            const ApiResponse<List<JournalCalendarDayResponse>>(
              success: true,
              message: 'OK',
              data: [
                JournalCalendarDayResponse(
                  day: '2026-10-07',
                  hasJournal: false,
                  hasEvent: true,
                ),
              ],
            );
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      final days = await repository.getCalendarMonth('2026-10');

      expect(days.single.hasJournal, isFalse);
      expect(days.single.hasEvent, isTrue);
    });

    test(
      'createEntry sends body/title and returns the mapped entity',
      () async {
        final entryJson = journalGolden('entryWithTitle');
        final api = _FakeJournalApi()
          ..createEntryResponse = JournalEntryResponse.fromJson(
            resolveJournalGoldenPlaceholders('entryWithTitle'),
          );
        final repository = JournalRepositoryImpl(api, JournalLeaseStore());

        final entry = await repository.createEntry(
          body: 'wire body',
          title: 'Wire title',
        );

        expect(api.createEntryCalls, [('wire body', 'Wire title')]);
        expect(entry.body, entryJson['body']);
        expect(entry.title, entryJson['title']);
      },
    );

    test(
      'updateEntry sends body/title and returns the mapped entity',
      () async {
        final entryJson = journalGolden('entryWithoutTitle');
        final api = _FakeJournalApi()
          ..updateEntryResponse = JournalEntryResponse.fromJson(
            resolveJournalGoldenPlaceholders('entryWithoutTitle'),
          );
        final repository = JournalRepositoryImpl(api, JournalLeaseStore());

        final entry = await repository.updateEntry(
          'entry-1',
          body: 'wire body untitled',
        );

        expect(api.updateEntryCalls, [('entry-1', 'wire body untitled', null)]);
        expect(entry.title, isNull);
        expect(entry.body, entryJson['body']);
      },
    );

    test('deleteEntry completes without throwing on success', () async {
      final api = _FakeJournalApi();
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      await repository.deleteEntry('entry-1');

      expect(api.deleteEntryCalls, ['entry-1']);
    });

    test(
      'setAiOptin sends the requested value and returns what was stored',
      () async {
        // Idempotent by construction: the desired value goes on the wire, so a
        // retry cannot land consent on the opposite of what the user chose.
        final api = _FakeJournalApi()
          ..aiOptinResponse = const JournalAiOptinResponse(
            journalAiOptin: true,
          );
        final repository = JournalRepositoryImpl(api, JournalLeaseStore());

        final result = await repository.setAiOptin(enabled: true);

        expect(result, isTrue);
        expect(api.setAiOptinCalls, [true]);
      },
    );

    test(
      'reports the stored AI consent only after a successful response',
      () async {
        final analytics = FakeAnalyticsService();
        final api = _FakeJournalApi()
          ..aiOptinResponse = const JournalAiOptinResponse(
            journalAiOptin: true,
          );
        final repository = JournalRepositoryImpl(
          api,
          JournalLeaseStore(),
          eventTracking: EventTrackingManager(analytics),
        );
        await repository.setAiOptin(enabled: true);
        api.aiOptinResponse = const JournalAiOptinResponse(
          journalAiOptin: false,
        );
        await repository.setAiOptin(enabled: false);
        api.aiOptinResponse = null;
        await expectLater(
          repository.setAiOptin(enabled: true),
          throwsA(isA<AppFailure>()),
        );
        expect(analytics.names, [
          'ai_journal_opt_in_change',
          'ai_journal_opt_in_change',
        ]);
        expect(analytics.events.map((e) => e.parameters), [
          {'opt_in': 'true'},
          {'opt_in': 'false'},
        ]);
      },
    );

    test('setAiOptin forwards a disable request', () async {
      final api = _FakeJournalApi()
        ..aiOptinResponse = const JournalAiOptinResponse(journalAiOptin: false);
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      expect(await repository.setAiOptin(enabled: false), isFalse);
      expect(api.setAiOptinCalls, [false]);
    });

    test('a repository failure surfaces as an AppFailure, never a raw '
        'exception or a transport type', () async {
      final api = _FakeJournalApi()..getCalendarMonthShouldThrow = true;
      final repository = JournalRepositoryImpl(api, JournalLeaseStore());

      await expectLater(
        repository.getCalendarMonth('2026-10'),
        throwsA(allOf(isA<AppFailure>(), isNot(isA<ApiException>()))),
      );
    });
  });
}

final class _FakeJournalApi implements JournalApi {
  final setPinCalls = <(String, String)>[];
  final lockCalls = <String>[];
  final keepaliveCalls = <String>[];
  bool lockShouldThrow = false;
  bool delayLock = false;
  final _lockCompletion = Completer<void>();

  void completeLock() => _lockCompletion.complete();
  final resetPinCalls = <(String, String)>[];
  final changePinCalls = <(String, String, String)>[];
  final setAiOptinCalls = <bool>[];
  Object? changePinShouldThrow;
  final getEntriesCalls = <(int, int, String?)>[];
  int getPinStatusCalls = 0;
  final createEntryCalls = <(String, String?)>[];
  final updateEntryCalls = <(String, String, String?)>[];
  final deleteEntryCalls = <String>[];

  ApiResponse<JournalUnlockResponse>? unlockResponse;
  ApiResponse<JournalPinStatusResponse>? pinStatusResponse;
  ApiResponse<List<JournalEntryResponse>>? entriesResponse;
  ApiResponse<List<JournalCalendarDayResponse>>? calendarResponse;
  JournalEntryResponse? createEntryResponse;
  JournalEntryResponse? updateEntryResponse;
  JournalAiOptinResponse? aiOptinResponse;
  bool getCalendarMonthShouldThrow = false;

  @override
  Future<ApiResponse<JournalPinStatusResponse>> getPinStatus() async {
    getPinStatusCalls++;
    return pinStatusResponse ??
        const ApiResponse(
          success: true,
          message: 'OK',
          data: JournalPinStatusResponse(set: true, unlocked: true),
        );
  }

  @override
  Future<ApiResponse<JournalPinSetResponse>> setPin(
    SetPinRequest request,
  ) async {
    setPinCalls.add((request.pin, request.confirmPin));
    return const ApiResponse(
      success: true,
      message: 'OK',
      data: JournalPinSetResponse(set: true, leaseId: 'lease-set'),
    );
  }

  @override
  Future<ApiResponse<JournalUnlockResponse>> unlock(
    UnlockRequest request,
  ) async =>
      unlockResponse ??
      const ApiResponse(
        success: true,
        message: 'OK',
        data: JournalUnlockResponse(unlocked: true, leaseId: 'lease-unlock'),
      );

  @override
  Future<ApiResponse<JournalPinReauthResponse>> reauthenticatePin(
    ReauthPinRequest request,
  ) async => const ApiResponse(
    success: true,
    message: 'OK',
    data: JournalPinReauthResponse(resetToken: 'reset-token'),
  );

  @override
  Future<ApiResponse<JournalPinResetResponse>> resetPin(
    ResetPinRequest request,
  ) async {
    resetPinCalls.add((request.pin, request.confirmPin));
    return const ApiResponse(
      success: true,
      message: 'OK',
      data: JournalPinResetResponse(reset: true, leaseId: 'lease-reset'),
    );
  }

  @override
  Future<ApiResponse<JournalLockResponse>> lock(
    JournalLeaseRequest request,
  ) async {
    lockCalls.add(request.leaseId);
    if (delayLock) await _lockCompletion.future;
    if (lockShouldThrow) throw StateError('network failed');
    return const ApiResponse(
      success: true,
      message: 'OK',
      data: JournalLockResponse(locked: true),
    );
  }

  @override
  Future<ApiResponse<JournalKeepaliveResponse>> keepalive(
    JournalLeaseRequest request,
  ) async {
    keepaliveCalls.add(request.leaseId);
    return ApiResponse(
      success: true,
      message: 'OK',
      data: JournalKeepaliveResponse(
        unlockedUntil: DateTime.utc(2026, 9, 22, 14, 15),
      ),
    );
  }

  @override
  Future<ApiResponse<JournalPinChangeResponse>> changePin(
    ChangePinRequest request,
  ) async {
    changePinCalls.add((
      request.currentPin,
      request.newPin,
      request.confirmNewPin,
    ));
    if (changePinShouldThrow != null) throw changePinShouldThrow!;
    return const ApiResponse(
      success: true,
      message: 'OK',
      data: JournalPinChangeResponse(changed: true),
    );
  }

  @override
  Future<ApiResponse<List<JournalEntryResponse>>> getEntries({
    required int page,
    required int limit,
    String? day,
  }) async {
    getEntriesCalls.add((page, limit, day));
    return entriesResponse ??
        const ApiResponse(success: true, message: 'OK', data: []);
  }

  @override
  Future<ApiResponse<List<JournalCalendarDayResponse>>> getCalendarMonth({
    required String month,
  }) async {
    if (getCalendarMonthShouldThrow) {
      throw StateError('boom');
    }
    return calendarResponse ??
        const ApiResponse(success: true, message: 'OK', data: []);
  }

  @override
  Future<ApiResponse<JournalEntryResponse>> createEntry(
    CreateJournalEntryRequest request,
  ) async {
    createEntryCalls.add((request.body, request.title));
    return ApiResponse(success: true, message: 'OK', data: createEntryResponse);
  }

  @override
  Future<ApiResponse<JournalEntryResponse>> updateEntry(
    String id,
    UpdateJournalEntryRequest request,
  ) async {
    updateEntryCalls.add((id, request.body, request.title));
    return ApiResponse(success: true, message: 'OK', data: updateEntryResponse);
  }

  @override
  Future<ApiResponse<JournalDeleteEntryResponse>> deleteEntry(String id) async {
    deleteEntryCalls.add(id);
    return const ApiResponse(
      success: true,
      message: 'OK',
      data: JournalDeleteEntryResponse(deleted: true),
    );
  }

  @override
  Future<ApiResponse<JournalAiOptinResponse>> setAiOptin(
    SetAiOptinRequest request,
  ) async {
    setAiOptinCalls.add(request.enabled);
    return ApiResponse(success: true, message: 'OK', data: aiOptinResponse);
  }
}
