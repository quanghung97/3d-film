import 'package:freezed_annotation/freezed_annotation.dart';

part 'unlock_request.freezed.dart';
part 'unlock_request.g.dart';

/// JSON body for `POST /journal/unlock` — unlocks the journal session with
/// the PIN.
@freezed
abstract class UnlockRequest with _$UnlockRequest {
  const factory UnlockRequest({
    /// 6-digit numeric journal PIN under `pin`.
    required String pin,
  }) = _UnlockRequest;

  factory UnlockRequest.fromJson(Map<String, dynamic> json) =>
      _$UnlockRequestFromJson(json);
}
