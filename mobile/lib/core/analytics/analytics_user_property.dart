/// Every analytics user property the app may set — Sheet 3 of
/// `docs/srs/10-event-tracking.md`.
///
/// Firebase's `setUserProperty` *throws* on a name longer than 24 characters
/// or containing anything but alphanumerics and underscores. Because the
/// analytics seam swallows its own errors, such a property would simply never
/// be set, silently. A closed enum plus the length test in
/// `analytics_event_test.dart` keeps that unreachable.
enum AnalyticsUserProperty {
  /// Backend account uuid. Routed to Firebase's dedicated `setUserId` by
  /// [IAnalyticsService.setUserProperty]; see that method.
  userId('user_id'),

  /// Identity provider of the current session (`apple`/`google`/`email`).
  authMethod('auth_method'),

  /// Entitlement tier (`free`/`pro`).
  plan('plan'),

  /// Interpretation voice currently in effect.
  interpretationStyle('interpretation_style'),

  /// Interpretation length currently in effect.
  interpretationLength('interpretation_length'),

  /// Post-onboarding entry mode (`journal`/`life_map`).
  appMode('app_mode'),

  /// Whether the user supplied an exact birth time.
  hasBirthTime('has_birth_time'),

  /// The user's single selected interest domain.
  primaryInterest('primary_interest'),

  /// Whether the one free aha moment has been consumed.
  ahaMomentConsumed('aha_moment_consumed'),

  /// Latest verified entitlement snapshot marker.
  entitlementSnapshot('entitlement_snapshot'),

  /// Daily ask allowance granted by the current plan.
  chatQuotaDaily('chat_quota_daily'),

  /// Asks spent so far today.
  askQuotaUsedToday('ask_quota_used_today'),

  /// Profile slots in use.
  profileSlotUsed('profile_slot_used'),

  /// Profile slots the current plan allows.
  profileSlotLimit('profile_slot_limit'),

  /// Whether The Priest may read journal entries.
  aiJournalOptIn('ai_journal_opt_in'),

  /// Version string of the accepted consent text.
  consentVersion('consent_version'),

  /// End of the free-swap window, or unset when none is open.
  freeSwapUntil('free_swap_until');

  const AnalyticsUserProperty(this.wireName);

  /// Exact property name sent to the analytics backend.
  final String wireName;
}
