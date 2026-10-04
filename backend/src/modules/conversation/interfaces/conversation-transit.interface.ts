/**
 * The Home transit a conversation was started from, persisted as given in
 * `conversations.transit_context` (jsonb). The server cannot resolve it: the
 * partner has no get-by-id and transit events are not stored.
 */
export interface ConversationTransit {
  /** The transit feed's event id. Opaque. */
  eventId: string;
  /** The headline the user saw. */
  title: string;
  /** The transiting body in the feed's wire spelling, e.g. `Mars`. */
  planet: string;
  /** ISO-8601; the feed's `occursAtUtc`. */
  occursAt: string;
  /** The reading the user saw (Markdown). */
  description?: string;
  /** The upcoming-transit card's technical note. */
  astroNote?: string;
  /** ISO-8601; when the transit's influence begins. */
  entryAt?: string;
  /** ISO-8601; when the transit's influence ends. */
  exitAt?: string;
}
