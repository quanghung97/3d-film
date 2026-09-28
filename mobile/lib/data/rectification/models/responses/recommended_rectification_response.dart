import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/rectification/models/responses/proposed_time_response.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

part 'recommended_rectification_response.freezed.dart';
part 'recommended_rectification_response.g.dart';

/// Wire shape of `RecommendedRectificationDto`
/// (`backend/src/modules/rectification/dto/recommended-rectification.dto.ts`).
@freezed
abstract class RecommendedRectificationResponse
    with _$RecommendedRectificationResponse {
  const factory RecommendedRectificationResponse({
    /// Entitlement plan under `tier`, `'free'` or `'pro'` — the only two the
    /// backend emits. An additive value maps to non-entitling `free`.
    @JsonKey(unknownEnumValue: PaymentPlan.free) required PaymentPlan tier,

    /// Re-rectification slots left this period, under `quotaRemaining`.
    /// Always `0` on a plan whose limit is `0`.
    required int quotaRemaining,

    /// The plan's monthly limit under `quotaLimit`: `0` free, `1` pro.
    required int quotaLimit,

    /// Whether any session exists for the caller, under `hasAnySession`.
    /// `false` means the always-free first session is still unused.
    required bool hasAnySession,

    /// Whether the applied session may still be swapped for free today,
    /// under `isWithinFreeSwapWindow`. Decided server-side so it cannot
    /// disagree with what the swap endpoint would allow.
    required bool isWithinFreeSwapWindow,

    /// The instant the monthly allowance refills, as an ISO-8601 UTC
    /// timestamp under `proResetIn`, or absent when the plan's limit is `0`.
    /// Mapped to the device-local instant, since it is reported to the user
    /// as a wall-clock moment.
    String? proResetIn,

    /// Most recently applied session id under `appliedSessionId`, absent
    /// when nothing has been applied.
    String? appliedSessionId,

    /// End of the free-swap window as a `YYYY-MM-DD` date under
    /// `freeSwapUntil`. Mapped to the entity's device-local end-of-day
    /// instant for the swap screen countdown.
    String? freeSwapUntil,

    /// The caller's current birth date under `birthDate`, as `YYYY-MM-DD`,
    /// or `null` when no birth date has been saved.
    String? birthDate,

    /// Proposals for `appliedSessionId` under `proposedTimes`; empty when
    /// no session has been applied.
    @Default(<ProposedTimeResponse>[]) List<ProposedTimeResponse> proposedTimes,
  }) = _RecommendedRectificationResponse;

  factory RecommendedRectificationResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$RecommendedRectificationResponseFromJson(json);
}

extension RecommendedRectificationResponseMapping
    on RecommendedRectificationResponse {
  RectificationRecommendation toEntity() => RectificationRecommendation(
    plan: tier,
    quotaRemaining: quotaRemaining,
    quotaLimit: quotaLimit,
    hasAnySession: hasAnySession,
    isWithinFreeSwapWindow: isWithinFreeSwapWindow,
    proResetIn: proResetIn == null
        ? null
        : DateTime.parse(proResetIn!).toLocal(),
    appliedSessionId: appliedSessionId,
    freeSwapUntil: freeSwapUntil?.toEndOfLocalDayFromYMD(),
    birthDate: birthDate == null ? null : DateTime.parse(birthDate!),
    proposedTimes: proposedTimes
        .map((proposedTime) => proposedTime.toEntity())
        .toList(growable: false),
  );
}
