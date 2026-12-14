/**
 * DATA DISPOSITION REGISTRY — the single source of truth for what happens to
 * every user-linked table when an account is permanently deleted.
 *
 * This is DATA, not code branches: the future purge executor (Task 5) and the
 * residue checker (Task 5) both read this exact structure, so they cannot
 * disagree about what "deleted" means for a given table. A future engineer who
 * adds a table without adding an entry here fails the completeness test in
 * `test/modules/account-deletion/registry/data-disposition.registry.spec.ts`,
 * not silently orphaning user data.
 *
 * Source of truth for dispositions and the exact purge order:
 * `docs/specs/planning/account-deletion/permanent-deletion-2026-09-19-plan.md`,
 * Task 5 ("Exact purge order" table + the RETAIN set).
 *
 * Building the executor/residue-checker themselves is Task 5 — BLOCKED, out of
 * scope here. This file only declares the data they will read.
 */

/** What happens to a table's rows for the deleted account. */
export enum DataDisposition {
  /** Rows are hard-deleted. */
  DELETE = 'DELETE',
  /** Rows are left untouched — bounded by their own independent lifecycle. */
  RETAIN = 'RETAIN',
  /** The user-identifying column is nulled/rewritten; the row survives. */
  RE_KEY = 'RE_KEY',
  /** The row survives with identifying fields stripped (e.g. a tombstone). */
  PSEUDONYMIZE = 'PSEUDONYMIZE',
}

/** How the executor/residue-checker finds this table's rows for a given user. */
export enum LocatedByKind {
  /** A column on the table itself holds the user id (e.g. `user_id`). */
  DIRECT_COLUMN = 'direct_column',
  /** Reached only by following one or more FK-shaped columns to another table. */
  JOIN_PATH = 'join_path',
  /** Located via the infrastructure `subject_user_id` targetability column. */
  SUBJECT_COLUMN = 'subject_column',
  /** Located by a prefix/segment inside a non-relational key (e.g. quota keys). */
  KEY_PREFIX = 'key_prefix',
  /** The table's own primary key IS the user id (the `users` row itself). */
  SELF = 'self',
  /** RETAIN table — no location step runs against it during purge. */
  NOT_APPLICABLE = 'not_applicable',
}

/**
 * The ordered phases of the account-purge job, per the plan's "Exact purge
 * order" table (steps 0-15). `SYNCHRONOUS_PRE_PURGE` is not one of those
 * numbered steps — it covers rows deleted synchronously inside the deletion
 * -request transaction (Task 4), before the async purge job ever runs.
 * `NOT_PURGED` is not a purge-job phase at all — it is the phase value for
 * every RETAIN table, which the purge job never touches.
 */
export enum PurgePhase {
  SYNCHRONOUS_PRE_PURGE = 'synchronous_pre_purge',
  QUIESCE = 'quiesce',
  STAMP_INFRASTRUCTURE_ATTRIBUTION = 'stamp_infrastructure_attribution',
  CONVERSATION_SUBTREE = 'conversation_subtree',
  RECTIFICATION = 'rectification',
  JOURNAL = 'journal',
  SYNASTRY = 'synastry',
  LIFE_MAP = 'life_map',
  PROFILE_SETTINGS = 'profile_settings',
  INFRASTRUCTURE_DELETION = 'infrastructure_deletion',
  QUOTA_MERGE_LEDGER = 'quota_merge_ledger',
  PAYMENT_REKEY = 'payment_rekey',
  PROVIDER_REVOCATION = 'provider_revocation',
  SESSIONS_AND_IDENTITY = 'sessions_and_identity',
  RESIDUE_CHECK = 'residue_check',
  USERS = 'users',
  TOMBSTONE_AND_SELF_CLEANUP = 'tombstone_and_self_cleanup',
  NOT_PURGED = 'not_purged',
}

/**
 * The exact execution order of the purge job, step 0 through step 15 of the
 * plan's table, plus the synchronous pre-purge step that precedes all of them.
 * `NOT_PURGED` is deliberately excluded — RETAIN tables are never walked.
 */
export const PURGE_PHASE_ORDER: readonly PurgePhase[] = [
  PurgePhase.SYNCHRONOUS_PRE_PURGE,
  PurgePhase.QUIESCE,
  PurgePhase.STAMP_INFRASTRUCTURE_ATTRIBUTION,
  PurgePhase.CONVERSATION_SUBTREE,
  PurgePhase.RECTIFICATION,
  PurgePhase.JOURNAL,
  PurgePhase.SYNASTRY,
  PurgePhase.LIFE_MAP,
  PurgePhase.PROFILE_SETTINGS,
  PurgePhase.INFRASTRUCTURE_DELETION,
  PurgePhase.QUOTA_MERGE_LEDGER,
  PurgePhase.PAYMENT_REKEY,
  PurgePhase.PROVIDER_REVOCATION,
  PurgePhase.SESSIONS_AND_IDENTITY,
  PurgePhase.RESIDUE_CHECK,
  PurgePhase.USERS,
  PurgePhase.TOMBSTONE_AND_SELF_CLEANUP,
];

export interface DataDispositionEntry {
  /** Must match the entity's `tableName:` exactly (snake_case, plural). */
  readonly table: string;
  readonly disposition: DataDisposition;
  readonly locatedBy: {
    readonly kind: LocatedByKind;
    /** Column name, join path, or key-prefix description. */
    readonly detail: string;
  };
  readonly phase: PurgePhase;
  /**
   * 1-based order among sibling tables in the same `phase` — lower runs first
   * (children before parents). Omit when the phase has one table, or when the
   * plan states no FK/ordering dependency exists between the phase's tables.
   */
  readonly phaseOrder?: number;
  readonly notes?: string;
}

export const DATA_DISPOSITION_REGISTRY: readonly DataDispositionEntry[] = [
  // ── Synchronous pre-purge (Task 4, inside the deletion-request transaction) ──
  {
    table: 'device_tokens',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.SYNCHRONOUS_PRE_PURGE,
    notes:
      'Hard-deleted synchronously in the deletion-request transaction (plan Task 4, ' +
      'step 7) so no push can reach the device post-deletion — not part of the async ' +
      'purge-job walk.',
  },

  // ── Step 2: conversation subtree — children before parents ──
  {
    table: 'stream_events',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.JOIN_PATH,
      detail:
        'assistant_message_id -> messages.id -> messages.conversation_id -> conversations.user_id',
    },
    phase: PurgePhase.CONVERSATION_SUBTREE,
    phaseOrder: 1,
    notes:
      'Replicates the entire AI reply chunk-by-chunk; purging messages alone leaves a ' +
      'reconstructable transcript.',
  },
  {
    table: 'message_reports',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.JOIN_PATH,
      detail:
        'assistant_message_id -> messages.id -> messages.conversation_id -> conversations.user_id',
    },
    phase: PurgePhase.CONVERSATION_SUBTREE,
    phaseOrder: 2,
  },
  {
    table: 'messages',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.JOIN_PATH,
      detail: 'conversation_id -> conversations.user_id',
    },
    phase: PurgePhase.CONVERSATION_SUBTREE,
    phaseOrder: 3,
  },
  {
    table: 'conversations',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.CONVERSATION_SUBTREE,
    phaseOrder: 4,
  },

  // ── Step 3: rectification ──
  {
    table: 'rectification_events',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.JOIN_PATH,
      detail: 'session_id -> rectification_sessions.user_id',
    },
    phase: PurgePhase.RECTIFICATION,
    phaseOrder: 1,
  },
  {
    table: 'rectification_sessions',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.RECTIFICATION,
    phaseOrder: 2,
  },

  // ── Step 4: journal ──
  {
    table: 'journal_leases',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.JOURNAL,
    phaseOrder: 0,
  },
  {
    table: 'journal_entries',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.JOURNAL,
    phaseOrder: 1,
  },
  {
    table: 'life_events',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.JOURNAL,
    phaseOrder: 2,
  },
  {
    table: 'calendar_days',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.JOURNAL,
    phaseOrder: 3,
  },

  // ── Step 5: synastry — user_id direct; profiles hold third-party PII ──
  {
    table: 'synastry_stream_events',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.JOIN_PATH,
      detail: 'turn_id -> synastry_turns.user_id',
    },
    phase: PurgePhase.SYNASTRY,
    phaseOrder: 1,
    notes:
      'The replayable narrative frames behind the SSE reader. Together they ' +
      'reconstruct the whole reading, so they are deleted like the turn itself ' +
      'and must go BEFORE `synastry_turns`, whose `user_id` locates them.',
  },
  {
    table: 'synastry_turns',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.SYNASTRY,
    phaseOrder: 2,
  },
  {
    table: 'synastry_profiles',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.SYNASTRY,
    phaseOrder: 3,
  },
  {
    table: 'synastry_wallets',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.SYNASTRY,
    phaseOrder: 4,
    notes:
      'A purchased balance being forfeited writes minimum evidence to the retained ' +
      "`wallet_forfeiture_events` table (payment domain, entity out of this task's " +
      'scope) before the wallet row itself is deleted here — see plan Task 5, "Wallet".',
  },

  // ── Step 6: life map ──
  {
    table: 'interpretations',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.LIFE_MAP,
    phaseOrder: 1,
  },
  {
    table: 'aha_moments',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.LIFE_MAP,
    phaseOrder: 2,
  },

  // ── Step 7: profile/settings — no FK between these six, order is unconstrained ──
  {
    table: 'birth_data',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'owner_user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
  },
  {
    table: 'user_onboardings',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
  },
  {
    table: 'interests',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
  },
  {
    table: 'notification_settings',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
  },
  {
    table: 'notifications',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
  },
  {
    table: 'home_upcoming_transit_caches',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
    notes:
      'Owned Home event snapshots; delete before certifying account erasure.',
  },
  {
    table: 'apple_ads_attributions',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
  },
  {
    table: 'calendar_month_caches',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
    notes:
      'Owned personalized calendar snapshots and pending preparation requests.',
  },
  {
    table: 'notification_upcoming_caches',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
    notes:
      'Owned Core event snapshots; delete before certifying account erasure.',
  },
  {
    table: 'notification_period_caches',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
    notes:
      'Delete owned natal period results before certifying account erasure; ' +
      'shared calculations have a null owner and expire independently after seven days.',
  },
  {
    table: 'reminder_sends',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.PROFILE_SETTINGS,
    notes:
      'Not soft-deletable — must be a real DELETE, not a soft-delete stamp.',
  },

  // ── Step 8: infrastructure deletion — subject_user_id only, stamped at step 1 ──
  {
    table: 'outbox_messages',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.SUBJECT_COLUMN,
      detail: 'subject_user_id',
    },
    phase: PurgePhase.INFRASTRUCTURE_DELETION,
    notes:
      'subject_user_id is resolved/stamped at step 1 (STAMP_INFRASTRUCTURE_ATTRIBUTION), ' +
      'before any domain deletion, while the join targets (turnId/assistantMessageId) ' +
      'still exist. Rows with subject_unresolved = true block residue certification ' +
      '(Task 3b/M3) until triaged.',
  },
  {
    table: 'worker_failed_jobs',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.SUBJECT_COLUMN,
      detail: 'subject_user_id',
    },
    phase: PurgePhase.INFRASTRUCTURE_DELETION,
    notes: 'Same as outbox_messages — see that entry.',
  },

  // ── Step 9: quota merge ledger ──
  {
    table: 'quota_subject_merges',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.JOIN_PATH,
      detail:
        "losing_subject_id IN (user's quota subjects) OR surviving_subject_id IN (user's quota subjects)",
    },
    phase: PurgePhase.QUOTA_MERGE_LEDGER,
    notes:
      'No FK cascades this — an explicit step, per the database reference "Merge ledger ' +
      'lifecycle". Also swept independently at expires_at by the retention sweep.',
  },

  // ── Step 10: payment re-key ──
  {
    table: 'subscriptions',
    disposition: DataDisposition.RE_KEY,
    locatedBy: {
      kind: LocatedByKind.DIRECT_COLUMN,
      detail: 'user_id',
    },
    phase: PurgePhase.PAYMENT_REKEY,
    notes:
      'user_id set to NULL. Denormalized legacy column — entitlement resolves through ' +
      'lineageId.currentOwnerUserId, already detached in Task 4 step 8.',
  },

  // ── Step 11: provider revocation — continues independently, does not block the purge ──
  {
    table: 'provider_revocation_jobs',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail:
        'deletion_request_id -> account_deletion_requests; no direct user_id',
    },
    phase: PurgePhase.PROVIDER_REVOCATION,
    notes:
      'Not deleted by the account-purge job itself — created before purge (Task 4) and ' +
      'processed independently by its own retry loop until it reaches a terminal state, ' +
      'then swept at expires_at. Carries no user_id/provider_user_id.',
  },

  // ── Step 12: sessions and identity ──
  {
    table: 'legacy_refresh_consumptions',
    disposition: DataDisposition.DELETE,
    locatedBy: {
      kind: LocatedByKind.JOIN_PATH,
      detail: 'session_id -> auth_sessions.user_id',
    },
    phase: PurgePhase.SESSIONS_AND_IDENTITY,
    phaseOrder: 1,
    notes:
      "Not enumerated as its own row in the plan's Task 5 purge-order table (only " +
      '"auth_sessions, then user_oauth_identities" is listed) — added here so the bridge ' +
      'ledger does not outlive the session it references. Deleted before its parent ' +
      'auth_sessions row (children before parents, matching every other phase). The ' +
      'whole table is dropped at the end of the bridge window regardless (Task 13/M4).',
  },
  {
    table: 'auth_sessions',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.SESSIONS_AND_IDENTITY,
    phaseOrder: 2,
    notes:
      'Residue check additionally asserts zero auth_sessions rows remain (plan #2).',
  },
  {
    table: 'user_oauth_identities',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
    phase: PurgePhase.SESSIONS_AND_IDENTITY,
    phaseOrder: 3,
    notes:
      'Quota subject already persisted (Task 4); provider credential already copied to ' +
      'the provider_revocation_jobs row before this table is purged.',
  },

  // ── Step 14: users — last ──
  {
    table: 'users',
    disposition: DataDisposition.DELETE,
    locatedBy: { kind: LocatedByKind.SELF, detail: 'id' },
    phase: PurgePhase.USERS,
    notes:
      'Never issued directly relying on cascades — only after every other DELETE/RE_KEY ' +
      'table has been walked and the residue check (step 13) has passed.',
  },

  // ── Step 15: tombstone + self-cleanup ──
  {
    table: 'account_deletion_requests',
    disposition: DataDisposition.PSEUDONYMIZE,
    locatedBy: {
      kind: LocatedByKind.DIRECT_COLUMN,
      detail: 'user_id',
    },
    phase: PurgePhase.TOMBSTONE_AND_SELF_CLEANUP,
    notes:
      'Reduced to a tombstone: user_id set to NULL, response_body cleared. What remains ' +
      "is id, idempotency_key_hash, state = 'purged', completed_at, expires_at — no " +
      'profile/provider/content data, nothing joins back to a user. Swept at expires_at.',
  },

  // ── RETAIN — never touched by the purge (plan Task 5, "RETAIN set") ──
  {
    table: 'consents',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'user_id (retained whole)',
    },
    phase: PurgePhase.NOT_PURGED,
    notes:
      'Row stays, keyed by a user_id that resolves to nothing. Not itself a compliance ' +
      'decision — legal must define the retained field set/duration before rollout; ' +
      'until then the executor retains the row whole.',
  },
  {
    table: 'subscription_lineages',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'current_owner_user_id (already nulled in Task 4)',
    },
    phase: PurgePhase.NOT_PURGED,
  },
  {
    table: 'subscription_transaction_events',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'lineage_id only, no user_id',
    },
    phase: PurgePhase.NOT_PURGED,
  },
  {
    table: 'subscription_google_token_aliases',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'lineage_id only, no user_id',
    },
    phase: PurgePhase.NOT_PURGED,
  },
  {
    table: 'synastry_entitlement_balances',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'lineage_id only, no user_id',
    },
    phase: PurgePhase.NOT_PURGED,
    notes:
      'Paid-turn grants, consumption, and top-up history keyed to the entitlement ' +
      '(subscription_lineages.id), not the user — two ints and two timestamps, no ' +
      'personal data. RETAIN so a restored purchase never regains turns already ' +
      'consumed and a new account cannot re-farm the paid grant by deleting and ' +
      're-claiming the same lineage (C2). `synastry_wallets` above keeps the DELETE ' +
      'disposition — it now holds only the user-scoped free turn.',
  },
  {
    table: 'webhook_events',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'lineage_id only, no user_id',
    },
    phase: PurgePhase.NOT_PURGED,
  },
  {
    table: 'subscription_ownership_events',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'to_user_id/from_user_id (immutable audit trail)',
    },
    phase: PurgePhase.NOT_PURGED,
  },
  {
    table: 'subscription_ownership_logs',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'immutable audit trail',
    },
    phase: PurgePhase.NOT_PURGED,
  },
  {
    table: 'plans',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'no user linkage — catalog data',
    },
    phase: PurgePhase.NOT_PURGED,
  },
  {
    table: 'throttle_hits',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'expires naturally; not targetable',
    },
    phase: PurgePhase.NOT_PURGED,
    notes:
      'architecture §A.5 — expires naturally, deliberately not made targetable.',
  },

  {
    table: 'life_map_generation_leases',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail:
        'SHA-256 generation key, random owner UUID and lease_until only; no source identity columns',
    },
    phase: PurgePhase.NOT_PURGED,
    notes:
      'Coordination metadata only: no source user/chart columns or narrative payload. ' +
      'The owner removes its lease on normal completion or failure; an expired ' +
      'crash lease is atomically reclaimed on reuse of the same key. There is no ' +
      'global expiry sweep: abandoned keys remain inert metadata until reused.',
  },

  // ── RETAIN — quota subject/alias survive the account purge; swept independently ──
  {
    table: 'quota_subjects',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail:
        'joined via users.quota_subject_id; not deleted by the account-purge job',
    },
    phase: PurgePhase.NOT_PURGED,
    notes:
      'Deliberately survives account purge — purge_after is set (not deleted) so quota ' +
      'carries over on re-registration. Removed later, independently, by the quota ' +
      'subject retention sweep (Task 3) once purge_after has passed and no active owner ' +
      'exists — see the database reference, "Quota subject lifetime".',
  },
  {
    table: 'quota_identity_aliases',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.NOT_APPLICABLE,
      detail: 'joined via quota_subject_id -> quota_subjects',
    },
    phase: PurgePhase.NOT_PURGED,
    notes:
      'Cascades (ON DELETE CASCADE) only when its parent quota_subjects row is later ' +
      'swept by the independent quota subject retention sweep — not touched by the ' +
      'account-purge job itself.',
  },

  // ── RETAIN — legacy quota counters; governed by their own bucket-expiry sweep ──
  {
    table: 'quota_counters',
    disposition: DataDisposition.RETAIN,
    locatedBy: {
      kind: LocatedByKind.KEY_PREFIX,
      detail:
        "key LIKE 'quota:{quotaSubjectId}:%' (post-M2); legacy 'quota:{userId}:%' until M4 contraction",
    },
    phase: PurgePhase.NOT_PURGED,
    notes:
      'Counters are subject-keyed (post-M2), and the subject itself is retained across ' +
      'account purge (see quota_subjects above) — so counters are not deleted by the ' +
      'account-purge job. Governed instead by QuotaCleanupTask bucket-expiry and the ' +
      'quota subject retention sweep. The legacy user-keyed format is eliminated by the ' +
      'M4 contraction, not the account purge.',
  },
];

export const DATA_DISPOSITION_BY_TABLE: ReadonlyMap<
  string,
  DataDispositionEntry
> = new Map(DATA_DISPOSITION_REGISTRY.map((entry) => [entry.table, entry]));
