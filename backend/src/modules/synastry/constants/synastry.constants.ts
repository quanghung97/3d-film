/**
 * Synastry (F11) module-level limits and schedules.
 *
 * Turn/profile caps are tier-derived (free vs paid). Paid = `pro` or
 * `pro` entitlement. The yearly top-up adds a fixed block with no cap.
 */

/** Base turn allowance: Free tier gets 1; Pro gets 4. */
export const SYNASTRY_FREE_TURN_CAP = 1;
export const SYNASTRY_PAID_TURN_CAP = 4;

/** Base profile allowance (number of saved partner profiles): free 1, paid 4. */
export const SYNASTRY_FREE_PROFILE_CAP = 1;
export const SYNASTRY_PAID_PROFILE_CAP = 4;

/** Turns granted by the yearly subscription anniversary top-up (no cap applied). */
export const SYNASTRY_YEARLY_TOPUP = 4;

/**
 * Leak-guard character ceiling for the free-tier teaser (see
 * `buildSynastryTeaser`). This is NOT the primary truncation rule — it only
 * fires when a narrative has no markdown structure to cut at (no second
 * heading, no second paragraph), so the normal rule would otherwise return
 * the entire paid reading as a "teaser". 600 is sized to plausibly cover a
 * full first section/paragraph of narrative, not a single sentence, while
 * still being far short of a multi-section paid reading.
 */
export const SYNASTRY_TEASER_LEAK_GUARD_MAX = 600;

/** Cron for the subscription→wallet sync sweep (every 6 hours). */
export const SYNASTRY_SUBSCRIPTION_SYNC_CRON = '0 */6 * * *';

/** Outbox wire `type` the relay dispatches when a synastry turn is refunded. */
export const SYNASTRY_REPLY_FAILED_TYPE = 'synastry-reply-failed';

/** Rows the SSE reader pulls per poll, mirroring the conversation reader. */
export const SYNASTRY_STREAM_BATCH_SIZE = 100;

/** Gap between polls while a turn is still generating frames. */
export const SYNASTRY_STREAM_POLL_INTERVAL_MS = 300;

/**
 * Narrative deltas are coalesced to at least this many characters before a
 * frame is persisted. core-vedic emits token-sized chunks; one encrypted row
 * per token would multiply writes and AES operations for no visible gain,
 * since the client renders a typewriter reveal either way.
 */
export const SYNASTRY_STREAM_CHUNK_MIN_CHARS = 120;

/** Engine persona fallback when the user's interpretation style is unmapped
 *  or unresolved — mirrors the engine's own default for unrecognized/empty
 *  `personaId`. */
export const SYNASTRY_DEFAULT_PERSONA_ID = 'digital-soulmate';
