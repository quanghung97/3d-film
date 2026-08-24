import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';

@Injectable()
export class WebhookCleanupTask {
  constructor(
    @InjectPinoLogger(WebhookCleanupTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  @Cron('17 3 * * *') // every day at 03:17 UTC
  async handleCleanup(): Promise<void> {
    // Fork a contextual EM for this tick. Each sub-task swallows its own errors
    // (see below) so there is no atomicity to gain from a shared transaction —
    // run them independently in parallel instead.
    const em = this.em.fork();

    await Promise.all([
      this.cleanupWebhookEvents(em),
      // Throttling disabled — throttle_hits no longer written to, skip cleanup.
      // this.cleanupThrottleHits(em),
    ]);
  }

  /**
   * Intentionally a no-op — webhook_events is the idempotency/dedup table and
   * must NOT be purged.
   *
   * webhook_events enforces UNIQUE (provider, event_id) and is the dedup log for
   * SubscriptionService.processWebhook(): an old event re-applied would otherwise
   * fail the unique violation and be skipped. Deleting rows older than N days
   * drops that protection, so a provider replaying an old event (e.g. after 60
   * days) would no longer hit the unique violation, get re-applied, and could
   * re-grant premium. Retain it permanently as the dedup log.
   *
   * Any future volume-based cleanup must only target already-settled rows and
   * must never touch the (provider, event_id) dedup key.
   */
  private async cleanupWebhookEvents(_em: EntityManager): Promise<void> {
    return;
  }

  // /** Delete expired throttle_hits and zero-count quota_counters. */
  // private async cleanupThrottleHits(em: EntityManager): Promise<void> {
  //   try {
  //     const conn = em.getConnection();

  //     const throttleResult = await conn.execute<QueryResult>(
  //       `DELETE FROM "throttle_hits" WHERE "expires_at" < now()`,
  //       [],
  //       'run',
  //     );
  //     const throttleAffected = throttleResult.affectedRows;
  //     if (throttleAffected > 0) {
  //       this.logger.info(
  //         `Cleaned up ${throttleAffected} expired throttle hits`,
  //       );
  //     }

  //     // quota_counters rows have no expiry column — they accumulate as best-effort
  //     // counters; reset rows with zero count that are no longer needed
  //     await conn.execute(`DELETE FROM "quota_counters" WHERE "count" <= 0`);
  //   } catch (err) {
  //     this.logger.error('Throttle/quota cleanup failed', err);
  //   }
  // }
}
