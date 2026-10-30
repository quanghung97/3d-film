export const OUTBOX_CONSTANTS = {
  /** How often the relay sweeps PENDING rows. Every 30s bounds the commit→publish lag. */
  RELAY_CRON: '*/30 * * * * *',
  /** Max PENDING rows published per sweep — bounds the query and one tick's work. */
  RELAY_BATCH_SIZE: 100,
  /** Expired publishing claims are recoverable after a relay crash. */
  RELAY_LEASE_MS: 120_000,
  /**
   * Publish attempts before a row is parked as FAILED. A poison row (e.g. a
   * `type` with no configured queue) throws on every sweep; without this cap it
   * would retry forever and, being oldest-first, block head-of-line publishing.
   */
  RELAY_MAX_ATTEMPTS: 10,
  /** Max stored length of a relay publish error. */
  ERROR_MAX_LENGTH: 2000,
} as const;
