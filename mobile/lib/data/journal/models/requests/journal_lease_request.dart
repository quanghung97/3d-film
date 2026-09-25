import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_lease_request.freezed.dart';
part 'journal_lease_request.g.dart';

/// The explicit lease used by POST /journal/lock and POST /journal/keepalive.
@freezed
abstract class JournalLeaseRequest with _$JournalLeaseRequest {
  const factory JournalLeaseRequest({
    /// Opaque UUID identifying the current journal unlock window.
    required String leaseId,
  }) = _JournalLeaseRequest;

  factory JournalLeaseRequest.fromJson(Map<String, dynamic> json) =>
      _$JournalLeaseRequestFromJson(json);
}
