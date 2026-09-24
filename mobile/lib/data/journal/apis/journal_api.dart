import 'package:dio/dio.dart';
import 'package:lifelight/data/journal/models/requests/reauth_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/journal_lease_request.dart';
import 'package:lifelight/data/journal/models/responses/journal_keepalive_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_lock_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_reauth_response.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/journal/models/requests/change_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/create_journal_entry_request.dart';
import 'package:lifelight/data/journal/models/requests/reset_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/set_ai_optin_request.dart';
import 'package:lifelight/data/journal/models/requests/set_pin_request.dart';
import 'package:lifelight/data/journal/models/requests/unlock_request.dart';
import 'package:lifelight/data/journal/models/requests/update_journal_entry_request.dart';
import 'package:lifelight/data/journal/models/responses/journal_ai_optin_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_calendar_day_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_delete_entry_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_entry_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_change_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_reset_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_set_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_status_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_unlock_response.dart';
import 'package:retrofit/retrofit.dart';

part 'journal_api.g.dart';

/// Retrofit client for Journal (F04) JSON endpoints.
@RestApi()
@injectable
abstract class JournalApi {
  @factoryMethod
  factory JournalApi(@Named(DioScope.main) Dio dio) = _JournalApi;

  /// Sets the journal PIN for the first time.
  @POST('/journal/pin')
  Future<ApiResponse<JournalPinSetResponse>> setPin(
    @Body() SetPinRequest request,
  );

  /// Reads the journal PIN gate state without reading journal entries.
  @GET('/journal/pin/status')
  Future<ApiResponse<JournalPinStatusResponse>> getPinStatus();

  /// Unlocks the journal session with the PIN.
  @POST('/journal/unlock')
  Future<ApiResponse<JournalUnlockResponse>> unlock(
    @Body() UnlockRequest request,
  );

  /// Re-locks the current journal lease.
  @POST('/journal/lock')
  Future<ApiResponse<JournalLockResponse>> lock(
    @Body() JournalLeaseRequest request,
  );

  /// Slides the current journal lease expiry by 60 idle minutes.
  @POST('/journal/keepalive')
  Future<ApiResponse<JournalKeepaliveResponse>> keepalive(
    @Body() JournalLeaseRequest request,
  );

  /// Issues an isolated proof without creating or replacing an auth session.
  @POST('/journal/pin/reauth')
  Future<ApiResponse<JournalPinReauthResponse>> reauthenticatePin(
    @Body() ReauthPinRequest request,
  );

  /// Forgot-PIN recovery: overwrites the PIN after re-authentication.
  @POST('/journal/pin/reset')
  Future<ApiResponse<JournalPinResetResponse>> resetPin(
    @Body() ResetPinRequest request,
  );

  /// Changes the PIN, proving knowledge of the current one (UC-JOUR-W-03).
  @PATCH('/journal/pin')
  Future<ApiResponse<JournalPinChangeResponse>> changePin(
    @Body() ChangePinRequest request,
  );

  /// Lists journal entries, optionally narrowed to one calendar [day].
  @GET('/journal/entries')
  Future<ApiResponse<List<JournalEntryResponse>>> getEntries({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('day') String? day,
  });

  /// Reads the day markers for one calendar [month] (`YYYY-MM`).
  @GET('/journal/calendar')
  Future<ApiResponse<List<JournalCalendarDayResponse>>> getCalendarMonth({
    @Query('month') required String month,
  });

  /// Creates a journal entry.
  @POST('/journal/entries')
  Future<ApiResponse<JournalEntryResponse>> createEntry(
    @Body() CreateJournalEntryRequest request,
  );

  /// Updates an existing entry's body and title.
  @PATCH('/journal/entries/{id}')
  Future<ApiResponse<JournalEntryResponse>> updateEntry(
    @Path('id') String id,
    @Body() UpdateJournalEntryRequest request,
  );

  /// Hard-deletes a journal entry.
  @DELETE('/journal/entries/{id}')
  Future<ApiResponse<JournalDeleteEntryResponse>> deleteEntry(
    @Path('id') String id,
  );

  /// Toggles the user's AI journal read opt-in.
  @PATCH('/journal/ai-optin')
  Future<ApiResponse<JournalAiOptinResponse>> setAiOptin(
    @Body() SetAiOptinRequest request,
  );
}
