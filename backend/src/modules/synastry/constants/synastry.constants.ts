/**
 * Synastry (F11) module-level limits and schedules.
 *
 * Turn/profile caps are tier-derived (free vs paid). Paid = `pro` or
 * `lifetime` entitlement. The yearly top-up adds a fixed block with no cap.
 */

/** Base turn allowance: free tier gets 1, paid (pro/lifetime) gets 4. */
export const SYNASTRY_FREE_TURN_CAP = 1;
export const SYNASTRY_PAID_TURN_CAP = 4;

/** Base profile allowance (number of saved partner profiles): free 1, paid 4. */
export const SYNASTRY_FREE_PROFILE_CAP = 1;
export const SYNASTRY_PAID_PROFILE_CAP = 4;

/** Turns granted by the yearly subscription anniversary top-up (no cap applied). */
export const SYNASTRY_YEARLY_TOPUP = 4;

/** Character length of the free-tier teaser returned by `openTurn`. */
export const SYNASTRY_TEASER_MAX = 140;

/** Cron for the subscription→wallet sync sweep (every 6 hours). */
export const SYNASTRY_SUBSCRIPTION_SYNC_CRON = '0 */6 * * *';

/** Outbox wire `type` the relay dispatches when a synastry turn is refunded. */
export const SYNASTRY_REPLY_FAILED_TYPE = 'synastry-reply-failed';
