/**
 * How far ahead `GET /home/upcoming-transits` reads: today → +3 months in the
 * user's timezone. One of the partner's accepted horizons (30/60/90/180).
 */
export const UPCOMING_TRANSITS_HORIZON_DAYS = 90;

/** Notification planning reads the smallest supported Core window. */
export const UPCOMING_TRANSITS_PLANNING_HORIZON_DAYS = 30;

/** Most cards `GET /home/upcoming-transits` returns (the orbit's capacity). */
export const UPCOMING_TRANSITS_MAX_CARDS = 20;

/**
 * Hard cap on partner pages read for one request, so a timeline of mostly
 * dropped cards cannot turn one view into an unbounded run of gRPC calls.
 */
export const UPCOMING_TRANSITS_MAX_PAGES = 5;
