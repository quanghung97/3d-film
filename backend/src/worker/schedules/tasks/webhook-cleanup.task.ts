import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { PAYMENT_CONSTANTS } from '@/modules/payment/constants';
import { SCHEDULE_CONSTANTS } from '../schedule.constants';

@Injectable()
export class WebhookCleanupTask {
  constructor(
    @InjectPinoLogger(WebhookCleanupTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  @Cron(SCHEDULE_CONSTANTS.CLEANUP_CRON)
  async handleCleanup(): Promise<void> {
    await this.em.transactional(async (tx) => {
      // Multi-pod safety: acquire advisory lock so only one pod runs cleanup.
      let locked = false;
      try {
        const lockRows = await tx
          .getConnection()
          .execute(
            'SELECT pg_try_advisory_xact_lock(?, ?) AS locked',
            [
              SCHEDULE_CONSTANTS.CLEANUP_LOCK_KEY_1,
              SCHEDULE_CONSTANTS.CLEANUP_LOCK_KEY_2,
            ],
            'all',
            tx.getTransactionContext(),
          );
        locked = lockRows[0]?.locked ?? false;
      } catch (err) {
        this.logger.warn(`Cleanup lock probe failed: ${String(err)}`);
        locked = false;
      }
      if (!locked) {
        this.logger.info('Cleanup lock held by another pod — skipping');
        return;
      }

      // Run cleanup sub-tasks in parallel within the locked transaction.
      await Promise.all([
        this.cleanupWebhookEvents(tx),
        this.cleanupThrottleHits(tx),
      ]);
    });
  }

  /** Delete webhook_events older than retention days. */
  private async cleanupWebhookEvents(tx: EntityManager): Promise<void> {
    try {
      const cutoff = new Date(
        Date.now() -
          PAYMENT_CONSTANTS.WEBHOOK_RETENTION_DAYS * 24 * 60 * 60 * 1000,
      );

      const result = await tx
        .getConnection()
        .execute(`DELETE FROM "webhook_events" WHERE "received_at" < ?`, [
          cutoff,
        ]);

      const affected = Array.isArray(result)
        ? result.length
        : (result as unknown as number);
      if (affected > 0) {
        this.logger.info(`Cleaned up ${affected} old webhook events`);
      }
    } catch (err) {
      this.logger.error('Webhook cleanup failed', err);
    }
  }

  /** Delete expired throttle_hits and zero-count quota_counters. */
  private async cleanupThrottleHits(tx: EntityManager): Promise<void> {
    try {
      const conn = tx.getConnection();

      const throttleResult = await conn.execute(
        `DELETE FROM "throttle_hits" WHERE "expires_at" < now()`,
      );
      const throttleAffected = Array.isArray(throttleResult)
        ? throttleResult.length
        : (throttleResult as unknown as number);
      if (throttleAffected > 0) {
        this.logger.info(
          `Cleaned up ${throttleAffected} expired throttle hits`,
        );
      }

      // quota_counters rows have no expiry column — they accumulate as best-effort
      // counters; reset rows with zero count that are no longer needed
      await conn.execute(`DELETE FROM "quota_counters" WHERE "count" <= 0`);
    } catch (err) {
      this.logger.error('Throttle/quota cleanup failed', err);
    }
  }
}
