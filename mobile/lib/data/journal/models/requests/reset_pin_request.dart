import 'package:freezed_annotation/freezed_annotation.dart';

part 'reset_pin_request.freezed.dart';
part 'reset_pin_request.g.dart';

/// JSON body for `POST /journal/pin/reset` — forgot-PIN recovery, permitted
/// only after re-authentication cleared any active lock.
@freezed
abstract class ResetPinRequest with _$ResetPinRequest {
  const factory ResetPinRequest({
    /// New 6-digit numeric journal PIN under `pin`.
    required String pin,

    /// Re-entered new PIN under `confirmPin`; must match [pin] or the
    /// backend rejects the request with `VAL-001`.
    required String confirmPin,

    /// One-use proof from `/journal/pin/reauth`; never a session access token.
    required String resetToken,
  }) = _ResetPinRequest;

  factory ResetPinRequest.fromJson(Map<String, dynamic> json) =>
      _$ResetPinRequestFromJson(json);
}
