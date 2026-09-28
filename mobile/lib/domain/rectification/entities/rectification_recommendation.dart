import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';

part 'rectification_recommendation.freezed.dart';

/// Where a rectification entry point (e.g. Home's CTA) should lead.
enum RectificationEntryTarget {
  /// Screen E1 — start a new session.
  intro,

  /// Screen E8 — change the applied time, free inside the swap window.
  swap,

  /// The paywall: the caller's tier grants no rectification at all, so only
  /// subscribing unblocks it.
  paywall,

  /// Nowhere. The caller already subscribes but has spent this month's
  /// allowance, so there is nothing to sell them and nothing to swap —
  /// only a date to report.
  quotaBlocked,
}

/// Everything needed to decide where a rectification entry point leads,
/// resolved in one call before the user leaves the entry screen.
///
/// Mirrors the backend's `RecommendedRectificationDto`
/// (`backend/src/modules/rectification/dto/recommended-rectification.dto.ts`).
/// It carries facts, not a destination — [RectificationRecommendationX]
/// orders them into one.
@freezed
abstract class RectificationRecommendation with _$RectificationRecommendation {
  const factory RectificationRecommendation({
    /// The caller's entitlement plan. Only `free` and `pro` exist.
    required PaymentPlan plan,

    /// Re-rectification slots left this month; `0` for a free plan, whose
    /// limit is `0` outright.
    required int quotaRemaining,

    /// The plan's monthly limit: `0` for free, `1` for pro.
    required int quotaLimit,

    /// Whether the caller has ever started a session. `false` means their
    /// always-free first session is still unused, so quota does not apply.
    required bool hasAnySession,

    /// Whether [appliedSessionId]'s free-swap window is still open today.
    /// Decided by the backend with the same comparison its swap endpoint
    /// enforces, so this never disagrees with what that call would allow.
    required bool isWithinFreeSwapWindow,

    /// First day the monthly allowance refills, device-local midnight of the
    /// 1st. `null` when the plan's limit is `0`, since waiting never grants
    /// a slot — only subscribing does.
    DateTime? proResetIn,

    /// The caller's most recently applied session, or `null` when none has
    /// been applied. Addresses the swap screen.
    String? appliedSessionId,

    /// End of the free-swap window from the recommended response, mapped to
    /// the device-local end of the reported calendar day.
    DateTime? freeSwapUntil,

    /// The caller's current birth date, or `null` when it is not available.
    DateTime? birthDate,

    /// Proposals belonging to [appliedSessionId], for the swap screen.
    @Default(<ProposedTime>[]) List<ProposedTime> proposedTimes,
  }) = _RectificationRecommendation;
}

extension RectificationRecommendationX on RectificationRecommendation {
  /// Where this recommendation says to go.
  ///
  /// The free-swap window is tested first and deliberately outranks quota:
  /// swapping inside the window costs nothing on any plan
  /// (permission-matrix row 8b), so letting a quota check pre-empt it would
  /// deny a right the caller holds — and, for a spent subscriber, would
  /// block them out of a screen they may still use.
  RectificationEntryTarget get entryTarget {
    // The applied session id is required for the subsequent swap mutation, so
    // an open window without one cannot be routed there.
    if (isWithinFreeSwapWindow && appliedSessionId != null) {
      return RectificationEntryTarget.swap;
    }
    // The first session of every account is free regardless of plan, so it
    // is never measured against the monthly allowance.
    if (!hasAnySession || quotaRemaining > 0) {
      return RectificationEntryTarget.intro;
    }
    // Out of allowance. A plan that grants none can buy its way out; one
    // that grants some has already spent it and can only wait.
    return plan == PaymentPlan.free
        ? RectificationEntryTarget.paywall
        : RectificationEntryTarget.quotaBlocked;
  }

  /// The highest-confidence proposal, or `null` when no session is applied.
  ProposedTime? get topProposedTime => proposedTimes.firstOrNull;

  /// Day-only free-swap countdown for the recommendation/swap screen.
  Duration? freeSwapRemaining(DateTime now) {
    final until = freeSwapUntil;
    if (until == null) return null;

    final remaining = until.difference(now);

    if (remaining.isNegative) {
      return Duration.zero;
    }

    return remaining;
  }
}
