import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';

part 'rectification_mutation_response.freezed.dart';
part 'rectification_mutation_response.g.dart';

/// Narrow ack returned by `POST /rectification/:id/apply` and
/// `POST /rectification/:id/swap`. Unlike the domain contract
/// (`IRectificationRepository.apply`/`swap`), the backend does not echo a
/// full session here — `RectificationRepositoryImpl` re-fetches via
/// `GET /rectification/sessions` after a successful mutation and returns
/// that instead, so this DTO exists only to prove the envelope succeeded.
@freezed
abstract class RectificationMutationResponse
    with _$RectificationMutationResponse {
  const factory RectificationMutationResponse({
    /// Mutated session id under `sessionId`.
    required String sessionId,

    /// Post-mutation state under `status`; unknown state-machine values fail.
    required RectificationStatus status,
  }) = _RectificationMutationResponse;

  factory RectificationMutationResponse.fromJson(Map<String, dynamic> json) =>
      _$RectificationMutationResponseFromJson(json);
}
