import { Injectable, Logger } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { PAYMENT_CONSTANTS } from '../constants';

@Injectable()
export class WebhookEventCleanupTask {
  private readonly logger = new Logger(WebhookEventCleanupTask.name);

  constructor(private readonly em: EntityManager) {}

  @Cron(PAYMENT_CONSTANTS.CLEANUP_CRON)
  async handleCleanup(): Promise<void> {
    await Promise.all([
      this.handleWebhookCleanup(),
      this.handleThrottleCleanup(),
    ]);
  }

  private async handleWebhookCleanup(): Promise<void> {
    try {
      const cutoff = new Date(
        Date.now() -
          PAYMENT_CONSTANTS.WEBHOOK_RETENTION_DAYS * 24 * 60 * 60 * 1000,
      );

      const result = await this.em
        .getConnection()
        .execute(`DELETE FROM "webhook_events" WHERE "received_at" < ?`, [
          cutoff,
        ]);

      const affected = Array.isArray(result)
        ? result.length
        : (result as unknown as number);
      if (affected > 0) {
        this.logger.log(`Cleaned up ${affected} old webhook events`);
      }
    } catch (err) {
      this.logger.error('Webhook cleanup failed', err);
    }
  }

  private async handleThrottleCleanup(): Promise<void> {
    try {
      const conn = this.em.getConnection();

      const throttleResult = await conn.execute(
        `DELETE FROM "throttle_hits" WHERE "expires_at" < now()`,
      );
      const throttleAffected = Array.isArray(throttleResult)
        ? throttleResult.length
        : (throttleResult as unknown as number);
      if (throttleAffected > 0) {
        this.logger.log(`Cleaned up ${throttleAffected} expired throttle hits`);
      }

      // quota_counters rows have no expiry column — they accumulate as best-effort
      // counters; reset rows with zero count that are no longer needed
      await conn.execute(`DELETE FROM "quota_counters" WHERE "count" <= 0`);
    } catch (err) {
      this.logger.error('Throttle/quota cleanup failed', err);
    }
  }
}
