/**
 * Local mirror of `public-vedic-sdk`'s `TimeWindow` ("HH:MM local" bounds) —
 * the shape persisted in `RectificationSession.timeRangeLimit`/`searchWindow`
 * (jsonb columns). Kept as our own type (not imported from the SDK) so the
 * persisted shape doesn't silently change if the SDK's type does.
 */
export interface TimeWindow {
  /** HH:MM local. */
  start: string;
  /** HH:MM local. */
  end: string;
}
