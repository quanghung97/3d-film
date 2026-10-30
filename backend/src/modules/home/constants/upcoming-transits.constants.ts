/**
 * How far ahead `GET /home/upcoming-transits` reads: today → +30 days in the
 * user's timezone. One of the partner's accepted horizons (30/60/90/180).
 */
export const UPCOMING_TRANSITS_HORIZON_DAYS = 30;

/** Notification planning reads the smallest supported Core window. */
export const UPCOMING_TRANSITS_PLANNING_HORIZON_DAYS = 30;

/** Most cards `GET /home/upcoming-transits` returns (the orbit's capacity). */
export const UPCOMING_TRANSITS_MAX_CARDS = 20;

/** Upper bound on Home response freshness; event transitions expire sooner. */
export const UPCOMING_TRANSITS_CACHE_TTL_MS = 24 * 60 * 60_000;
