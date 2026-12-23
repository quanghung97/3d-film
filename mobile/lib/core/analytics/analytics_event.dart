/// Every product-analytics event the app may record.
///
/// A closed enum, not loose strings: Firebase silently drops events whose
/// names do not match `[a-z_][a-z0-9_]*` and truncates past 40 characters, so
/// a typo becomes missing data rather than an error. Because a call site can
/// only pass a member of this enum, an unregistered or misspelled event cannot
/// be invented at a call site at all.
///
/// The members are exactly the `log_event` rows of Sheet 1 in
/// `docs/srs/10-event-tracking.md`, including rows this phase does not
/// instrument yet, so the registry and the spec are compared mechanically by
/// `test/core/analytics/analytics_event_test.dart`.
///
/// Sheet 1 #37 `subscription_purchase` is deliberately **absent**: that row is
/// typed `purchase`, Firebase's own revenue reporting, and is reached through
/// [IAnalyticsService.logPurchase] or [IAnalyticsService.logAppStoreTransaction]
/// instead of a plain log.
///
/// **Never** attach journal content, a PIN, a question, or anything derived
/// from one. Identifiers such as `entry_id` and `turn_id` are uuids and carry
/// nothing about content.
enum AnalyticsEvent {
  // ── Epic 1 · account and access ─────────────────────────────────────────
  /// #1 — registration succeeded. Param: [AnalyticsParam.method].
  signUp('sign_up'),

  /// #2 — sign-in succeeded. Param: [AnalyticsParam.method].
  login('login'),

  /// #18 — mode moved Journal → Life map. Param: [AnalyticsParam.source].
  lifeMapUnlock('life_map_unlock'),

  /// #42 — account deletion confirmed.
  accountDelete('account_delete'),

  /// #43 — an IAP restore succeeded.
  /// Param: [AnalyticsParam.plansRestored].
  restorePurchase('restore_purchase'),

  // ── Epic 2 · onboarding ─────────────────────────────────────────────────
  /// #3 — one onboarding checkpoint was accepted by the backend.
  /// Params: [AnalyticsParam.stepName], [AnalyticsParam.hasBirthTime].
  onboardingStepComplete('onboarding_step_complete'),

  /// #4 — onboarding finished into Home.
  /// Params: [AnalyticsParam.mode], [AnalyticsParam.interest].
  onboardingComplete('onboarding_complete'),

  /// #5 — terms and the calculation disclaimer were accepted.
  /// Param: [AnalyticsParam.consentVersion].
  consentAccepted('consent_accepted'),

  /// #6 — the one free aha moment was viewed.
  /// Params: [AnalyticsParam.interest], [AnalyticsParam.accountId].
  ahaMomentViewed('aha_moment_viewed'),

  // ── Epic 4 · journal ────────────────────────────────────────────────────
  /// #7 — a journal PIN was created for the first time. KPI Activation.
  journalPinSet('journal_pin_set'),

  /// #8 — an unlock attempt resolved, successfully or not.
  /// Params: [AnalyticsParam.success], [AnalyticsParam.failCount].
  journalUnlock('journal_unlock'),

  /// #9 — three wrong attempts locked the journal for 3 hours.
  journalLocked3h('journal_locked_3h'),

  /// #10 — a new entry was saved. Param: [AnalyticsParam.entryId].
  journalEntryCreate('journal_entry_create'),

  /// #11 — an existing entry was saved. Param: [AnalyticsParam.entryId].
  journalEntryUpdate('journal_entry_update'),

  /// #12 — an entry was hard-deleted. Param: [AnalyticsParam.entryId].
  journalEntryDelete('journal_entry_delete'),

  /// #13 — the AI journal-read consent changed.
  /// Param: [AnalyticsParam.optIn].
  aiJournalOptInChange('ai_journal_opt_in_change'),

  // ── Epic 3 · rectification ──────────────────────────────────────────────
  /// #14 — a rectification session was started.
  /// Params: [AnalyticsParam.attempt], [AnalyticsParam.billedBy].
  rectificationStart('rectification_start'),

  /// #15 — the engine returned birth-time candidates.
  /// Params: [AnalyticsParam.optionCount], [AnalyticsParam.sessionId].
  rectificationOptionsReady('rectification_options_ready'),

  /// #16 — a candidate was applied, unlocking the life map.
  /// Params: [AnalyticsParam.sessionId], [AnalyticsParam.freeSwapUntil].
  rectificationApply('rectification_apply'),

  /// #17 — the applied candidate was swapped inside the free window.
  /// Params: [AnalyticsParam.sessionId], [AnalyticsParam.withinWindow].
  rectificationSwap('rectification_swap'),

  // ── Epic 3b · life-map interpretation ───────────────────────────────────
  /// #19 — a life-map interpretation was viewed.
  /// Params: [AnalyticsParam.domain], [AnalyticsParam.period],
  /// [AnalyticsParam.style].
  interpretationView('interpretation_view'),

  /// #38 — the interpretation voice changed.
  /// Params: [AnalyticsParam.fromStyle], [AnalyticsParam.toStyle],
  /// [AnalyticsParam.source].
  interpretationStyleChange('interpretation_style_change'),

  /// #39 — the interpretation length changed.
  /// Params: [AnalyticsParam.fromLength], [AnalyticsParam.toLength],
  /// [AnalyticsParam.source].
  interpretationLengthChange('interpretation_length_change'),

  // ── Epic 5 · The Priest ─────────────────────────────────────────────────
  /// #20 — a question was submitted.
  /// Params: [AnalyticsParam.length], [AnalyticsParam.structureOk].
  askQuestionSubmit('ask_question_submit'),

  /// #21 — a malformed question was refused without spending quota.
  /// Param: [AnalyticsParam.reason].
  askQuestionRejected('ask_question_rejected'),

  /// #22 — one answer turn finished generating.
  /// Params: [AnalyticsParam.billedBy], [AnalyticsParam.latencyMs],
  /// [AnalyticsParam.turnId].
  askAnswerReceived('ask_answer_received'),

  /// #22b — the letter-ready push was sent.
  /// Params: [AnalyticsParam.turnId], [AnalyticsParam.channel].
  askLetterPushSent('ask_letter_push_sent'),

  /// #22c — the in-app letter notice or bell badge was shown.
  /// Params: [AnalyticsParam.turnId], [AnalyticsParam.sealedCount].
  askLetterInappShown('ask_letter_inapp_shown'),

  /// #22d — the user opened the sealed envelope.
  /// Param: [AnalyticsParam.turnId].
  askEnvelopeOpened('ask_envelope_opened'),

  /// #23 — the daily ask quota ran out.
  /// Params: [AnalyticsParam.plan], [AnalyticsParam.quota].
  askQuotaExhausted('ask_quota_exhausted'),

  /// #24 — the paywall opened because the ask quota ran out.
  /// Params: [AnalyticsParam.plan], [AnalyticsParam.quota].
  askQuotaExhaustedPaywall('ask_quota_exhausted_paywall'),

  /// #25 — a quota turn was refunded after an AI fault.
  /// Params: [AnalyticsParam.refTurnId], [AnalyticsParam.refundType].
  askRefund('ask_refund'),

  /// #26 — the user reported an answer. Param: [AnalyticsParam.turnId].
  askReport('ask_report'),

  // ── Epic 6 · multi-profile and synastry (Phase 2) ───────────────────────
  /// #27 — an additional profile was added.
  /// Params: [AnalyticsParam.slotUsed], [AnalyticsParam.slotLimit],
  /// [AnalyticsParam.relationTag].
  profileAdd('profile_add'),

  /// #28 — extra profile slots were bought.
  /// Params: [AnalyticsParam.amount], [AnalyticsParam.balanceAfter].
  profileSlotPurchase('profile_slot_purchase'),

  /// #29 — a synastry reading was requested.
  /// Param: [AnalyticsParam.withinQuota].
  synastryRequest('synastry_request'),

  /// #30 — a synastry reading beyond the quota was bought.
  /// Param: [AnalyticsParam.amount].
  synastryPurchaseExtra('synastry_purchase_extra'),

  // ── Epic 7 · transit alerts ─────────────────────────────────────────────
  /// #31 — the system generated a transit alert.
  /// Params: [AnalyticsParam.alertType], [AnalyticsParam.target].
  alertGenerated('alert_generated'),

  /// #32 — an alert push was sent. Param: [AnalyticsParam.weekCount].
  alertPushSent('alert_push_sent'),

  /// #33 — an alert detail was opened. Param: [AnalyticsParam.alertId].
  alertDetailView('alert_detail_view'),

  // ── Epic 8 · lifestyle, career and finance ──────────────────────────────
  /// #34 — lifestyle suggestions were viewed (Phase 2).
  /// Param: [AnalyticsParam.personalized].
  lifestyleView('lifestyle_view'),

  /// #35 — the career and finance screen was opened.
  careerFinanceView('career_finance_view'),

  // ── Epic 9 · monetization ───────────────────────────────────────────────
  /// #36 — the paywall opened. Param: [AnalyticsParam.reason].
  paywallView('paywall_view'),

  /// #44 — a new Store purchase was verified as an active free trial.
  /// Params: [AnalyticsParam.productId], [AnalyticsParam.plan],
  /// [AnalyticsParam.trialEndsAt].
  startTrial('start_trial'),

  /// Provider-verified test conversions, never revenue events.
  purchaseSandbox('purchase_sandbox'),
  startTrialSandbox('trial_start_sandbox'),

  /// #40 — a paid plan expired down to Free.
  /// Param: [AnalyticsParam.previousPlan].
  subscriptionDrop('subscription_drop'),

  /// #41 — receipt verification failed.
  /// Params: [AnalyticsParam.productId], [AnalyticsParam.errorCode].
  iapVerifyFail('iap_verify_fail');

  const AnalyticsEvent(this.wireName);

  /// Exact event name sent to the analytics backend.
  final String wireName;
}
