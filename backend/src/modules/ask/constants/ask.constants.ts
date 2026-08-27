/** Max question length accepted by POST /ask/turns. */
export const ASK_QUESTION_MAX = 500;

/** Memory window used by the ask-reply job to build the 30-day context. */
export const ASK_MEMORY_WINDOW_DAYS = 30;

/** Default lookback window for `GET /ask/turns` (MEDIUM-23). */
export const ASK_TURNS_LIST_WINDOW_MS = 30 * 24 * 60 * 60 * 1000;

/** Length of the answer preview sent in the ASK_ANSWERED notification. */
export const ASK_PREVIEW_MAX = 80;
