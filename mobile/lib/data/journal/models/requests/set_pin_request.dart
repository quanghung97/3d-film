import 'package:freezed_annotation/freezed_annotation.dart';

part 'set_pin_request.freezed.dart';
part 'set_pin_request.g.dart';

/// JSON body for `POST /journal/pin` — sets the journal PIN for the first
/// time.
@freezed
abstract class SetPinRequest with _$SetPinRequest {
  const factory SetPinRequest({
    /// New 6-digit numeric journal PIN under `pin`.
    required String pin,

    /// Re-entered PIN under `confirmPin`; must match [pin] or the backend
    /// rejects the request with `VAL-001`.
    required String confirmPin,
  }) = _SetPinRequest;

  factory SetPinRequest.fromJson(Map<String, dynamic> json) =>
      _$SetPinRequestFromJson(json);
}
