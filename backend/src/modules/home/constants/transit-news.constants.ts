/**
 * Rows of each kind (events, aspects) `GET /transit-news/latest` returns.
 *
 * The home hero renders a fixed, small number of rows and discards the rest,
 * so fetching a fortnight of them wastes partner quota, payload, and parse
 * time on every view. Matches `ITransitRepository.homeOverviewLimit` on the
 * client — if that cap changes, this must change with it.
 *
 * Only `getLatest` is capped. `GET /transit-news/{events,aspects}` are the
 * filterable browse reads and keep their own caller-supplied `limit`.
 */
export const TRANSIT_NEWS_LATEST_LIMIT = 3;

/**
 * How long a cached partner read stays FRESH, in milliseconds.
 *
 * Panchanga facts for a `[from, to]` window are deterministic — the partner
 * recomputes the same ephemeris every time — so within one local day the
 * answer cannot change. The window itself is derived from the caller's
 * wall-clock date, so a day rollover produces a different cache key and
 * naturally invalidates yesterday's entry; this TTL only bounds how long we
 * trust an entry in case a partner backfills within the day.
 */
export const TRANSIT_NEWS_CACHE_TTL_MS = 6 * 60 * 60 * 1000;

/**
 * How long an EXPIRED entry is still retained as a stale fallback.
 *
 * The partner REST surface is slow and erratic (observed: the same `aspects`
 * query answering in 1.5s and in 23.7s minutes apart), and every call is
 * bounded by `VEDIC_REST_TIMEOUT_MS`. Serving day-old panchanga beats showing
 * the user an error, because these facts barely move — so a stale entry is
 * kept well past its freshness and used only when the live call fails.
 */
export const TRANSIT_NEWS_STALE_TTL_MS = 48 * 60 * 60 * 1000;

/**
 * Hard cap on distinct cache keys held in memory.
 *
 * Keys are `(kind, from, to, timezone, filters)`. The hero read collapses to
 * one key per (timezone, day), but the filterable browse reads are
 * caller-driven and unbounded, so the map is capped and evicts oldest-first.
 */
export const TRANSIT_NEWS_CACHE_MAX_ENTRIES = 500;
