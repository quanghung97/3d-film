import 'package:astara/core/analytics/analytics_value.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';

/// How each closed domain value is named in analytics.
///
/// The reported names match the values Sheet 3 of
/// `docs/srs/10-event-tracking.md` lists for the corresponding property, which
/// are in turn the backend's own `@JsonValue` strings. They are written out
/// here rather than derived because `@JsonValue` is only reachable through
/// generated (private) maps, and a dashboard segment must not silently change
/// name when a Dart member is renamed.
///
/// Every mapping is an exhaustive switch, so adding a domain member is a
/// compile error here instead of an unreported value in production.
/// `analytics_reporting_test.dart` checks each mapping against the SRS.
extension PaymentPlanAnalytics on PaymentPlan {
  /// `free` / `pro`.
  AnalyticsValue get analyticsValue => switch (this) {
    PaymentPlan.free => const AnalyticsValue.text('free'),
    PaymentPlan.pro => const AnalyticsValue.text('pro'),
  };

  /// The same value as a plain string, for the purchase event's `plan`.
  String get analyticsName => switch (this) {
    PaymentPlan.free => 'free',
    PaymentPlan.pro => 'pro',
  };
}

extension SocialAuthProviderAnalytics on SocialAuthProvider {
  /// `apple` / `google` / `facebook` — Sheet 1's `method` parameter.
  AnalyticsValue get analyticsValue => switch (this) {
    SocialAuthProvider.apple => const AnalyticsValue.text('apple'),
    SocialAuthProvider.google => const AnalyticsValue.text('google'),
    SocialAuthProvider.facebook => const AnalyticsValue.text('facebook'),
  };
}

extension ReadingVoiceAnalytics on ReadingVoiceEnum {
  /// Sheet 3's `interpretation_style` values.
  AnalyticsValue get analyticsValue => AnalyticsValue.text(analyticsName);

  String get analyticsName => switch (this) {
    ReadingVoiceEnum.digitalSoulmate => 'digital_soulmate',
    ReadingVoiceEnum.warmFriend => 'warm_friend',
    ReadingVoiceEnum.practicalCoach => 'practical_coach',
    ReadingVoiceEnum.classicJyotishi => 'classic_jyotishi',
    ReadingVoiceEnum.poeticStoryteller => 'poetic_storyteller',
    ReadingVoiceEnum.beginnerFriendly => 'beginner_friendly',
  };
}

extension ReadingDepthAnalytics on ReadingDepthEnum {
  /// Sheet 3's `interpretation_length` values.
  AnalyticsValue get analyticsValue => AnalyticsValue.text(analyticsName);

  String get analyticsName => switch (this) {
    ReadingDepthEnum.brief => 'brief',
    ReadingDepthEnum.balanced => 'balanced',
    ReadingDepthEnum.deep => 'deep',
  };
}

extension AccessModeAnalytics on AccessMode {
  /// Sheet 3's `app_mode` values, and Sheet 1 #4's `mode`.
  AnalyticsValue get analyticsValue => switch (this) {
    AccessMode.journal => const AnalyticsValue.text('journal'),
    AccessMode.lifeMap => const AnalyticsValue.text('life_map'),
  };
}

extension InterpretationDomainAnalytics on InterpretationDomain {
  /// Sheet 1 #19's `domain`, and Sheet 3's `primary_interest`.
  AnalyticsValue get analyticsValue => switch (this) {
    InterpretationDomain.summary => const AnalyticsValue.text('summary'),
    InterpretationDomain.health => const AnalyticsValue.text('health'),
    InterpretationDomain.career => const AnalyticsValue.text('career'),
    InterpretationDomain.finance => const AnalyticsValue.text('finance'),
    InterpretationDomain.love => const AnalyticsValue.text('love'),
    InterpretationDomain.spiritual => const AnalyticsValue.text('spiritual'),
  };
}

extension InterpretationTimeScopeAnalytics on InterpretationTimeScope {
  /// Sheet 1 #19's `period`, including date-independent Chart readings.
  AnalyticsValue get analyticsValue => switch (this) {
    InterpretationTimeScope.day => const AnalyticsValue.text('day'),
    InterpretationTimeScope.week => const AnalyticsValue.text('week'),
    InterpretationTimeScope.month => const AnalyticsValue.text('month'),
    InterpretationTimeScope.year => const AnalyticsValue.text('year'),
    InterpretationTimeScope.allTime => const AnalyticsValue.text('all_time'),
  };
}

extension OnboardingCheckpointAnalytics on OnboardingCheckpoint {
  /// Sheet 1 #3's `step_name`. Snake-cased rather than reusing the backend's
  /// camelCase command values: this is a dashboard dimension, and the other
  /// analytics names in this file are snake_case.
  AnalyticsValue get analyticsValue => switch (this) {
    OnboardingCheckpoint.profile => const AnalyticsValue.text('profile'),
    OnboardingCheckpoint.birthDate => const AnalyticsValue.text('birth_date'),
    OnboardingCheckpoint.birthPlace => const AnalyticsValue.text('birth_place'),
    OnboardingCheckpoint.birthTimeKnowledge => const AnalyticsValue.text(
      'birth_time_knowledge',
    ),
    OnboardingCheckpoint.birthTime => const AnalyticsValue.text('birth_time'),
    OnboardingCheckpoint.preferences => const AnalyticsValue.text(
      'preferences',
    ),
    OnboardingCheckpoint.readingLength => const AnalyticsValue.text(
      'reading_length',
    ),
    OnboardingCheckpoint.consent => const AnalyticsValue.text('consent'),
  };
}

extension SynastryRelationshipIntentAnalytics on SynastryRelationshipIntent {
  AnalyticsValue get analyticsValue => switch (this) {
    SynastryRelationshipIntent.love => const AnalyticsValue.text('love'),
    SynastryRelationshipIntent.friendship => const AnalyticsValue.text(
      'friendship',
    ),
    SynastryRelationshipIntent.partnership => const AnalyticsValue.text(
      'partnership',
    ),
  };
}
