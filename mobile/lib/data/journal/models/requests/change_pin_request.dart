import 'package:freezed_annotation/freezed_annotation.dart';

part 'change_pin_request.freezed.dart';
part 'change_pin_request.g.dart';

/// JSON body for `PATCH /journal/pin` — change an existing PIN (UC-JOUR-W-03).
///
/// Distinct from [ResetPinRequest]: this proves knowledge of the current PIN
/// rather than a fresh re-authentication, so it needs no re-auth. A wrong
/// [currentPin] counts toward the same 3-attempt lockout as `unlock`.
@freezed
abstract class ChangePinRequest with _$ChangePinRequest {
  const factory ChangePinRequest({
    /// The 6-digit PIN currently in force, under `currentPin`. A wrong value
    /// is `VAL-001` with `reason: wrong_current_pin` and spends one of the
    /// three attempts before the journal locks for 3 hours.
    required String currentPin,

    /// New 6-digit numeric PIN under `newPin`.
    required String newPin,

    /// Re-entered new PIN under `confirmNewPin`; must match [newPin] or the
    /// backend rejects with `VAL-001` / `reason: pin_mismatch`.
    required String confirmNewPin,
  }) = _ChangePinRequest;

  factory ChangePinRequest.fromJson(Map<String, dynamic> json) =>
      _$ChangePinRequestFromJson(json);
}
