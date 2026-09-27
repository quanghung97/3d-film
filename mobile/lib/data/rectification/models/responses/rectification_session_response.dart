import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/rectification/models/responses/proposed_time_response.dart';
import 'package:lifelight/data/rectification/models/responses/rectification_event_response.dart';
import 'package:lifelight/data/rectification/models/responses/time_window_response.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

part 'rectification_session_response.freezed.dart';
part 'rectification_session_response.g.dart';

/// Wire shape of `RectificationSessionDto`
/// (`backend/src/modules/rectification/dto/rectification-session.dto.ts`).
///
/// `reRectQuotaUsed` is intentionally not modelled: no Figma screen or SRS
/// requirement in this phase reads it, and unknown wire keys are ignored.
@freezed
abstract class RectificationSessionResponse
    with _$RectificationSessionResponse {
  const factory RectificationSessionResponse({
    /// Stable backend session identifier under `id`.
    required String id,

    /// Current state-machine value under `status`; unknown values fail fast.
    required RectificationStatus status,

    /// Whether this is the user's first-ever session, under `isFirst`.
    required bool isFirst,

    /// The outer search range under `timeRangeLimit`.
    required TimeWindowResponse timeRangeLimit,

    /// Follow-up turns forwarded so far, under `questionCount`.
    required int questionCount,

    /// Proposed candidates under `proposedTimes`.
    @Default(<ProposedTimeResponse>[]) List<ProposedTimeResponse> proposedTimes,

    /// Full Q&A transcript under `events` — mapped into the domain's
    /// `messages` in [RectificationSessionResponseMapping.toEntity].
    @Default(<RectificationEventResponse>[])
    List<RectificationEventResponse> events,

    /// Current narrowed search window under `searchWindow`, once Q&A has
    /// started.
    TimeWindowResponse? searchWindow,

    /// Id of the currently applied candidate under `selectedTimeId`.
    String? selectedTimeId,

    /// When the first proposal was applied, under `firstAppliedAt`.
    DateTime? firstAppliedAt,

    /// End of the free-swap window as a `YYYY-MM-DD` date under
    /// `freeSwapUntil`; mapped to the last instant of that day, device-local,
    /// in [RectificationSessionResponseMapping.toEntity].
    String? freeSwapUntil,
  }) = _RectificationSessionResponse;

  factory RectificationSessionResponse.fromJson(Map<String, dynamic> json) =>
      _$RectificationSessionResponseFromJson(json);
}

extension RectificationSessionResponseMapping on RectificationSessionResponse {
  RectificationSession toEntity() => RectificationSession(
    id: id,
    status: status,
    isFirst: isFirst,
    timeRangeLimit: timeRangeLimit.toEntity(),
    questionCount: questionCount,
    proposedTimes: proposedTimes
        .map((proposedTime) => proposedTime.toEntity())
        .toList(growable: false),
    messages: events.map((event) => event.toEntity()).toList(growable: false),
    searchWindow: searchWindow?.toEntity(),
    selectedTimeId: selectedTimeId,
    firstAppliedAt: firstAppliedAt,
    freeSwapUntil: freeSwapUntil?.toEndOfLocalDayFromYMD(),
  );
}
