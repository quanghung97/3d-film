import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_confidence_tier.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';

/// A recommendation for a subscriber who still has an unused monthly
/// allowance and no applied session — the plain "go rectify" case. Each test
/// overrides only the fields its own scenario turns on.
RectificationRecommendation recommendation({
  PaymentPlan plan = PaymentPlan.pro,
  int quotaRemaining = 1,
  int quotaLimit = 1,
  bool hasAnySession = true,
  DateTime? proResetIn,
  String? appliedSessionId,
  bool isWithinFreeSwapWindow = false,
  List<ProposedTime> proposedTimes = const [],
}) => RectificationRecommendation(
  plan: plan,
  quotaRemaining: quotaRemaining,
  quotaLimit: quotaLimit,
  hasAnySession: hasAnySession,
  proResetIn: proResetIn,
  appliedSessionId: appliedSessionId,
  isWithinFreeSwapWindow: isWithinFreeSwapWindow,
  proposedTimes: proposedTimes,
);

void main() {
  group('RectificationRecommendationX.entryTarget', () {
    test('an open free-swap window sends the user to the swap screen', () {
      expect(
        recommendation(
          appliedSessionId: 'session-1',
          isWithinFreeSwapWindow: true,
        ).entryTarget,
        RectificationEntryTarget.swap,
      );
    });

    test('an open window wins even for a subscriber who has spent the '
        'month — swapping inside the window is free for every tier, so '
        'sending them to the blocked dialog would deny a right they hold', () {
      expect(
        recommendation(
          quotaRemaining: 0,
          appliedSessionId: 'session-1',
          isWithinFreeSwapWindow: true,
          proResetIn: DateTime(2026, 10),
        ).entryTarget,
        RectificationEntryTarget.swap,
      );
    });

    test('an open window wins for a free tier with no allowance at all, for '
        'the same reason', () {
      expect(
        recommendation(
          tier: PaymentPlan.free,
          quotaRemaining: 0,
          quotaLimit: 0,
          appliedSessionId: 'session-1',
          isWithinFreeSwapWindow: true,
        ).entryTarget,
        RectificationEntryTarget.swap,
      );
    });

    test('a caller who has never started a session goes to the intro, even '
        'on a tier with no allowance — the first session of every account '
        'is free', () {
      expect(
        recommendation(
          tier: PaymentPlan.free,
          quotaRemaining: 0,
          quotaLimit: 0,
          hasAnySession: false,
        ).entryTarget,
        RectificationEntryTarget.intro,
      );
    });

    test('remaining allowance sends the user to the intro', () {
      expect(
        recommendation(quotaRemaining: 1).entryTarget,
        RectificationEntryTarget.intro,
      );
    });

    test('a spent free tier is sent to the paywall — only subscribing '
        'unblocks it, waiting never does', () {
      expect(
        recommendation(
          tier: PaymentPlan.free,
          quotaRemaining: 0,
          quotaLimit: 0,
        ).entryTarget,
        RectificationEntryTarget.paywall,
      );
    });

    test('a spent subscriber is blocked in place rather than pushed onward — '
        'the paywall has nothing left to sell them and the swap call would '
        'refuse them outside the window', () {
      expect(
        recommendation(
          quotaRemaining: 0,
          proResetIn: DateTime(2026, 10),
          // An applied session exists, but its window has closed.
          appliedSessionId: 'session-1',
        ).entryTarget,
        RectificationEntryTarget.quotaBlocked,
      );
    });

    test('a window flagged open without an applied session id cannot be '
        'routed to swap, since that screen is addressed by id', () {
      expect(
        recommendation(isWithinFreeSwapWindow: true).entryTarget,
        RectificationEntryTarget.intro,
      );
    });
  });

  group('RectificationRecommendationX.topProposedTime', () {
    test('is the first proposal, for the swap screen', () {
      final first = ProposedTime(
        id: 'p1',
        finalTime: '21:15:00',
        ascSign: 'Leo',
        confidenceTier: RectificationConfidenceTier.high,
        confidenceScore: 65,
        rationale: 'r',
      );
      expect(
        recommendation(proposedTimes: [first]).topProposedTime,
        first,
      );
    });

    test('is null when the caller has no applied session', () {
      expect(recommendation().topProposedTime, isNull);
    });
  });
}
