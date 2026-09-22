import 'package:injectable/injectable.dart';
import 'package:lifelight/data/journal/models/requests/reauth_pin_request.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/journal/apis/journal_api.dart';
import 'package:lifelight/data/journal/models/requests/change_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/create_journal_entry_request.dart';
import 'package:lifelight/data/journal/models/requests/reset_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/set_ai_optin_request.dart';
import 'package:lifelight/data/journal/models/requests/set_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/unlock_request.dart';
import 'package:lifelight/data/journal/models/requests/update_journal_entry_request.dart';
import 'package:lifelight/data/journal/models/responses/journal_calendar_day_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_entry_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_status_response.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';

/// Backend-backed implementation of the Journal repository contract.
@LazySingleton(as: IJournalRepository)
class JournalRepositoryImpl implements IJournalRepository {
  JournalRepositoryImpl(this._api);

  final JournalApi _api;

  @override
  Future<JournalPinStatus> getPinStatus() async {
    try {
      return (await _api.getPinStatus()).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<void> setPin({required String pin, required String confirmPin}) async {
    try {
      (await _api.setPin(
        SetPinRequest(pin: pin, confirmPin: confirmPin),
      )).requireData();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<void> unlock({required String pin}) async {
    try {
      (await _api.unlock(UnlockRequest(pin: pin))).requireData();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<String> reauthenticatePin({
    required String provider,
    required String idToken,
  }) async {
    try {
      return (await _api.reauthenticatePin(
        ReauthPinRequest(provider: provider, idToken: idToken),
      )).requireData().resetToken;
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) async {
    try {
      (await _api.resetPin(
        ResetPinRequest(
          pin: pin,
          confirmPin: confirmPin,
          resetToken: resetToken,
        ),
      )).requireData();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) async {
    try {
      (await _api.changePin(
        ChangePinRequest(
          currentPin: currentPin,
          newPin: newPin,
          confirmNewPin: confirmNewPin,
        ),
      )).requireData();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    try {
      final response = await _api.getEntries(
        page: page,
        limit: limit,
        day: day,
      );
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
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async {
    try {
      final response = await _api.getCalendarMonth(month: month);
      return response
          .requireData()
          .map((JournalCalendarDayResponse day) => day.toEntity())
          .toList(growable: false);
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<JournalEntry> createEntry({
    required String body,
    String? title,
  }) async {
    try {
      return (await _api.createEntry(
        CreateJournalEntryRequest(body: body, title: title),
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) async {
    try {
      return (await _api.updateEntry(
        id,
        UpdateJournalEntryRequest(body: body, title: title),
      )).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<void> deleteEntry(String id) async {
    try {
      (await _api.deleteEntry(id)).requireData();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<bool> setAiOptin({required bool enabled}) async {
    try {
      return (await _api.setAiOptin(
        SetAiOptinRequest(enabled: enabled),
      )).requireData().journalAiOptin;
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }
}
