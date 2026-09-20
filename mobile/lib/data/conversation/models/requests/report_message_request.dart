import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_message_request.freezed.dart';
part 'report_message_request.g.dart';

/// JSON body for reporting an assistant Conversation message.
@freezed
abstract class ReportMessageRequest with _$ReportMessageRequest {
  /// Creates a strict report request.
  const factory ReportMessageRequest({
    /// User-authored report reason.
    required String reason,
  }) = _ReportMessageRequest;

  /// Decodes a report request for model tests.
  factory ReportMessageRequest.fromJson(Map<String, dynamic> json) =>
      _$ReportMessageRequestFromJson(json);
}
