import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/data/journal/models/requests/reauth_pin_request.dart';
import 'package:astara/core/network/journal_lease_interceptor.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/data/journal/models/requests/journal_lease_request.dart';
import 'package:astara/data/core/api_response_extensions.dart';
import 'package:astara/data/journal/apis/journal_api.dart';
import 'package:astara/data/journal/models/requests/change_pin_request.dart';
import 'package:astara/data/journal/models/requests/create_journal_entry_request.dart';
import 'package:astara/data/journal/models/requests/reset_pin_request.dart';
import 'package:astara/data/journal/models/requests/set_ai_optin_request.dart';
import 'package:astara/data/journal/models/requests/set_pin_request.dart';
import 'package:astara/data/journal/models/requests/unlock_request.dart';
import 'package:astara/data/journal/models/requests/update_journal_entry_request.dart';
import 'package:astara/data/journal/models/responses/journal_calendar_day_response.dart';
import 'package:astara/data/journal/models/responses/journal_entry_response.dart';
import 'package:astara/data/journal/models/responses/journal_pin_status_response.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/journal/entities/journal_calendar_day.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/journal/entities/journal_entry_page.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';

/// Backend-backed implementation of the Journal repository contract.
@LazySingleton(as: IJournalRepository)
class JournalRepositoryImpl implements IJournalRepository {
  JournalRepositoryImpl(
    this._api,
    this._lease, {
    EventTrackingManager? eventTracking,
    // Keep the public parameter name for Injectable.
    // ignore: prefer_initializing_formals
  }) : _eventTracking = eventTracking;

  final JournalApi _api;
  final JournalLeaseStore _lease;
  final EventTrackingManager? _eventTracking;

  @override
  Future<JournalPinStatus> getPinStatus() async => guardFailure(() async {
    return (await _api.getPinStatus()).requireData().toEntity();
  });

  @override
  Future<void> setPin({
    required String pin,
    required String confirmPin,
  }) async => guardFailure(() async {
    _lease.leaseId = (await _api.setPin(
      SetPinRequest(pin: pin, confirmPin: confirmPin),
    )).requireData().leaseId;
  });

  @override
  Future<void> unlock({required String pin}) async => guardFailure(() async {
    _lease.leaseId = (await _api.unlock(
      UnlockRequest(pin: pin),
    )).requireData().leaseId;
  });

  @override
  Future<DateTime> keepalive() async => guardFailure(() async {
    final id = _lease.leaseId;
    if (id == null) {
      // No lease to extend: a local precondition, not a backend verdict, so it
      // gets the same typed failure shape as everything else rather than a
      // transport exception carrying a hand-written English sentence.
      throw const AppFailure(AppFailureReason.journalUnlockRequired);
    }
    return (await _api.keepalive(
      JournalLeaseRequest(leaseId: id),
    )).requireData().unlockedUntil;
  });

  @override
  Future<void> lock() async {
    final id = _lease.leaseId;
    _lease.clear();
    if (id == null) return;
    await guardFailure(
      () async =>
          (await _api.lock(JournalLeaseRequest(leaseId: id))).requireData(),
    );
  }

  @override
  void clearLease() => _lease.clear();

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) async => guardFailure(() async {
    return (await _api.reauthenticatePin(
      ReauthPinRequest(provider: provider, idToken: idToken),
    )).requireData().resetToken;
  });

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) async => guardFailure(() async {
    _lease.leaseId = (await _api.resetPin(
      ResetPinRequest(pin: pin, confirmPin: confirmPin, resetToken: resetToken),
    )).requireData().leaseId;
  });

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) async => guardFailure(() async {
    (await _api.changePin(
      ChangePinRequest(
        currentPin: currentPin,
        newPin: newPin,
        confirmNewPin: confirmNewPin,
      ),
    )).requireData();
  });

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async => guardFailure(() async {
    final response = await _api.getEntries(page: page, limit: limit, day: day);
    final entries = response
        .requireData()
        .map((JournalEntryResponse entry) => entry.toEntity())
        .toList(growable: false);
    final meta = response.meta;
    return JournalEntryPage(
      entries: entries,
      page: meta?.page ?? page,
      limit: meta?.limit ?? limit,
      total: meta?.total,
      totalPages: meta?.totalPages,
      hasNextPage: meta?.hasNextPage ?? false,
      hasPrevPage: meta?.hasPrevPage ?? false,
    );
  });

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async =>
      guardFailure(() async {
        final response = await _api.getCalendarMonth(month: month);
        return response
            .requireData()
            .map((JournalCalendarDayResponse day) => day.toEntity())
            .toList(growable: false);
      });

  @override
  Future<JournalEntry> createEntry({
    required String body,
    String? title,
  }) async => guardFailure(() async {
    return (await _api.createEntry(
      CreateJournalEntryRequest(body: body, title: title),
    )).requireData().toEntity();
  });

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) async => guardFailure(() async {
    return (await _api.updateEntry(
      id,
      UpdateJournalEntryRequest(body: body, title: title),
    )).requireData().toEntity();
  });

  @override
  Future<void> deleteEntry(String id) async => guardFailure(() async {
    (await _api.deleteEntry(id)).requireData();
  });

  @override
  Future<bool> setAiOptin({required bool enabled}) async =>
      guardFailure(() async {
        final stored = (await _api.setAiOptin(
          SetAiOptinRequest(enabled: enabled),
        )).requireData().journalAiOptin;
        unawaited(_eventTracking?.reportAiJournalOptInChanged(stored));
        return stored;
      });
}
