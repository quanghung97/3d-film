import { Subscription } from '../entities/subscription.entity';
import { SubscriptionStatus } from '../enums';

/**
 * Shared active/premium predicate for a subscription row: active or trialing
 * is always premium; past_due is premium only while inside the grace period
 * (updatedAt + gracePeriodDays). Pure function — no I/O.
 */
export function isSubscriptionActive(
  sub: Subscription | null,
  now: Date,
  gracePeriodDays: number,
): boolean {
  if (!sub) return false;

  if (
    sub.status === SubscriptionStatus.ACTIVE ||
    sub.status === SubscriptionStatus.TRIALING
  ) {
    // #53: an ACTIVE/TRIALING row past its own currentPeriodEnd must not
    // read as active at READ time — previously only the 6-hourly
    // SubscriptionExpiryTask cron flipped the stored status, so a user could
    // still be evaluated as premium for up to ~6h after their period
    // actually ended. currentPeriodEnd is null only for a Lifetime
    // (never-expiring) row, which is always still active.
    if (
      sub.currentPeriodEnd &&
      sub.currentPeriodEnd.getTime() <= now.getTime()
    ) {
      return false;
    }
    return true;
  }

  if (sub.status === SubscriptionStatus.PAST_DUE) {
    const graceEnd = new Date(
      sub.updatedAt.getTime() + gracePeriodDays * 24 * 60 * 60 * 1000,
    );
    if (graceEnd > now) return true;
  }

  // A canceled subscription still grants premium until its paid period ends.
  if (sub.status === SubscriptionStatus.CANCELED) {
    if (
      sub.currentPeriodEnd &&
      sub.currentPeriodEnd.getTime() > now.getTime()
    ) {
      return true;
    }
  }

  return false;
}
