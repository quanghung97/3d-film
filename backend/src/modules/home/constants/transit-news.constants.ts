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
