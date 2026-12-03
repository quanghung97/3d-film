/// Every analytics event parameter name the app may attach.
///
/// Typed for the same reason [AnalyticsEvent] is: a misspelled parameter key
/// is not an error, it is a dashboard column that never appears. The names are
/// the `Key parameters` column of Sheet 1 in `docs/srs/10-event-tracking.md`.
///
/// Parameter *values* are constructed through [AnalyticsValue], never passed
/// as raw `Object` — see the bool note there.
enum AnalyticsParam {
  /// Opaque backend conversion identity, used for local dedupe and tracing.
  eventId('event_id'),

  /// Identity provider used to sign up or sign in (`apple`/`google`/`email`).
  method('method'),

  /// Onboarding checkpoint just accepted by the backend.
  stepName('step_name'),

  /// Whether the user supplied an exact birth time.
  hasBirthTime('has_birth_time'),

  /// Post-onboarding entry mode (`journal`/`life_map`).
  mode('mode'),

  /// The user's single selected interest domain.
  interest('interest'),

  /// Version string of the accepted consent text.
  consentVersion('consent_version'),

  /// Backend account uuid.
  accountId('account_id'),

  /// Whether the measured attempt succeeded.
  success('success'),

  /// How many wrong attempts preceded this one, derived from the backend's
  /// `attemptsLeft` — the counter is server-side, so a client-local tally
  /// would reset on restart and under-report.
  failCount('fail_count'),

  /// Journal entry uuid. Identifies the row, never its contents.
  entryId('entry_id'),

  /// Whether the user opted in.
  optIn('opt_in'),

  /// Which rectification attempt this is (`1` or `2+`).
  attempt('attempt'),

  /// What the operation was billed against, e.g. `quota_only`.
  billedBy('billed_by'),

  /// How many birth-time candidates the engine returned.
  optionCount('option_count'),

  /// Rectification session uuid.
  sessionId('session_id'),

  /// End of the free-swap window, as a date-only wire value.
  freeSwapUntil('free_swap_until'),

  /// Whether the action happened inside the free-swap window.
  withinWindow('within_window'),

  /// What triggered the change or transition.
  source('source'),

  /// Life-map interpretation domain.
  domain('domain'),

  /// Interpretation time horizon (`day`/`week`/`month`/`year`).
  period('period'),

  /// Interpretation voice in effect.
  style('style'),

  /// Interpretation voice before the change.
  fromStyle('from_style'),

  /// Interpretation voice after the change.
  toStyle('to_style'),

  /// Interpretation length before the change.
  fromLength('from_length'),

  /// Interpretation length after the change.
  toLength('to_length'),

  /// Character count of a submitted question — a size, never the text.
  length('length'),

  /// Whether a submitted question passed structure validation.
  structureOk('structure_ok'),

  /// Why a question was rejected.
  reason('reason'),

  /// Wall-clock milliseconds the backend took to answer.
  latencyMs('latency_ms'),

  /// Conversation turn uuid.
  turnId('turn_id'),

  /// Delivery channel of a notification (`push`).
  channel('channel'),

  /// How many sealed letters are waiting.
  sealedCount('sealed_count'),

  /// Entitlement tier (`free`/`pro`).
  plan('plan'),

  /// Backend-verified UTC ISO-8601 end of the new free trial.
  trialEndsAt('trial_ends_at'),

  /// Entitlement tier held before a downgrade.
  previousPlan('previous_plan'),

  /// Period quota limit.
  quota('quota'),

  /// Turn a refund was issued against.
  refTurnId('ref_turn_id'),

  /// Kind of refund issued.
  refundType('refund_type'),

  /// Profile slots in use.
  slotUsed('slot_used'),

  /// Profile slots the plan allows.
  slotLimit('slot_limit'),

  /// Relationship label attached to an added profile.
  relationTag('relation_tag'),

  /// Purchased quantity.
  amount('amount'),

  /// Balance after a purchase.
  balanceAfter('balance_after'),

  /// Whether a synastry request fit inside the quota.
  withinQuota('within_quota'),

  /// Kind of transit alert generated.
  alertType('alert_type'),

  /// Who the alert is about (`self`/`profile`).
  target('target'),

  /// How many alerts were pushed this week.
  weekCount('week_count'),

  /// Transit alert uuid.
  alertId('alert_id'),

  /// Whether lifestyle content was personalized.
  personalized('personalized'),

  /// Approved Store product identifier.
  productId('product_id'),

  /// Backend or Store error code.
  errorCode('error_code'),

  /// How many plans a restore recovered.
  plansRestored('plans_restored');

  const AnalyticsParam(this.wireName);

  /// Exact parameter key sent to the analytics backend.
  final String wireName;
}
