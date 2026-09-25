import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_pin_reauth_response.freezed.dart';
part 'journal_pin_reauth_response.g.dart';

@freezed
abstract class JournalPinReauthResponse with _$JournalPinReauthResponse {
  const factory JournalPinReauthResponse({
    /// One-use proof for PIN reset; expires after five minutes and is never persisted.
    required String resetToken,
  }) = _JournalPinReauthResponse;

  factory JournalPinReauthResponse.fromJson(Map<String, dynamic> json) =>
      _$JournalPinReauthResponseFromJson(json);
}
