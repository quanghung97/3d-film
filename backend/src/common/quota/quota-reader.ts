/** DI token for the QuotaReader port */
export const QUOTA_READER = 'QUOTA_READER';

/** Read-only view of how much of a period's quota a user has left. */
export interface QuotaRemaining {
  /** Slots still available in the current period; never negative. */
  remaining: number;
  /** The user's tier limit for this task type in the current period. */
  limit: number;
}

/**
 * Port: answers "how much quota does this user have left?" for display.
 *
 * Implementation is `QuotaService` in this same folder. It is provided under
 * this token so a feature module can show a remaining count without importing
 * QuotaModule — QuotaModule already imports PaymentModule (for
 * ENTITLEMENT_READER), so the reverse import would close a cycle.
 *
 * Reading never reserves. A caller must still go through the owning endpoint's
 * `checkAndReserve`/`reserve`, which stays authoritative.
 */
export interface QuotaReader {
  remaining(
    user: { userId: string },
    taskType: 'conversation-daily',
    now?: Date,
    tz?: string,
  ): Promise<QuotaRemaining>;
}
