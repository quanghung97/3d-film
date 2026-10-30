import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager, QueryResult } from '@mikro-orm/postgresql';
import { Subscription } from '../../payment/entities/subscription.entity';
import { SubscriptionStatus } from '../../payment/enums';
import { SOFT_DELETE_WINDOW_MS } from '@/modules/auth/constants';

/**
 * Daily sweep that permanently anonymizes soft-deleted accounts once they fall
 * outside the undelete window. A returning user whose `deleted_at` is still
 * within SOFT_DELETE_WINDOW_MS is undeleted on sign-in (USER_DELETION_CANCELLED);
 * past that window the identity is stripped so the provider subject can never be
 * re-bound to the original account. Idempotent: `provider_user_id` actually lives
 * on `user_oauth_identities` (not `users` — HIGH-01), so a user is still pending
 * as long as at least one of their identity rows lacks the `del_` prefix.
 */
@Injectable()
export class AccountAnonymizeTask {
  constructor(
    @InjectPinoLogger(AccountAnonymizeTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  @Cron('37 4 * * *') // every day at 04:37 UTC
  async handleAnonymize(): Promise<void> {
    const em = this.em.fork();
    await this.anonymizeDeletedAccounts(em);
  }

  private async anonymizeDeletedAccounts(em: EntityManager): Promise<void> {
    const cutoff = new Date(Date.now() - SOFT_DELETE_WINDOW_MS);

    try {
      // Run all writes in one transaction so a partial failure can't leave a
      // sentinel'd identity with their device tokens or still-live subscription
      // intact. The "pending" subqueries (EXISTS a non-`del_`-prefixed identity)
      // must run BEFORE the user_oauth_identities UPDATE below rewrites
      // provider_user_id to the 'del_' sentinel, which would exclude those rows
      // from the same EXISTS check.
      await em.transactional(async (tx) => {
        const conn = tx.getConnection();

        await conn.execute(
          `DELETE FROM "device_tokens"
           WHERE "user_id" IN (
             SELECT "id" FROM "users" u
             WHERE u."deleted_at" IS NOT NULL
               AND u."deleted_at" < ?
               AND (u."deletion_state" = 'active' OR u."deletion_state" IS NULL)
               AND EXISTS (
                 SELECT 1 FROM "user_oauth_identities" oi
                 WHERE oi."user_id" = u."id"
                   AND oi."provider_user_id" NOT LIKE 'del_%'
               )
           )`,
          [cutoff],
          'run',
        );

        // Expire only legacy projections. Canonical Store entitlement is owned
        // by the lineage aggregate, so this task must not mutate it. Read the
        // target user ids before the user_oauth_identities
        // UPDATE below rewrites provider_user_id to the 'del_' sentinel.
        const anonUsers = await conn.execute<{ id: string }[]>(
          `SELECT "id" FROM "users" u
             WHERE u."deleted_at" IS NOT NULL
               AND u."deleted_at" < ?
               AND (u."deletion_state" = 'active' OR u."deletion_state" IS NULL)
               AND EXISTS (
                 SELECT 1 FROM "user_oauth_identities" oi
                 WHERE oi."user_id" = u."id"
                   AND oi."provider_user_id" NOT LIKE 'del_%'
               )`,
          [cutoff],
          'all',
        );
        if (anonUsers.length > 0) {
          await tx.nativeUpdate(
            Subscription,
            {
              userId: { $in: anonUsers.map((u) => u.id) },
              lineageId: null,
              status: {
                $in: [
                  SubscriptionStatus.ACTIVE,
                  SubscriptionStatus.CANCELED,
                  SubscriptionStatus.PAST_DUE,
                  SubscriptionStatus.TRIALING,
                ],
              },
            },
            { status: SubscriptionStatus.EXPIRED },
          );
        }

        // The actual anonymization: scrub provider_user_id on the table that
        // owns it (user_oauth_identities), not on `users` — that column never
        // existed there (HIGH-01), so this previously threw on every run and
        // rolled back the whole transaction, silently disabling the sweep.
        const res = await conn.execute<QueryResult>(
          `UPDATE "user_oauth_identities" oi
             SET "provider_user_id" = 'del_' || oi."id"::text
            FROM "users" u
           WHERE oi."user_id" = u."id"
             AND u."deleted_at" IS NOT NULL
             AND u."deleted_at" < ?
             AND (u."deletion_state" = 'active' OR u."deletion_state" IS NULL)
             AND oi."provider_user_id" NOT LIKE 'del_%'`,
          [cutoff],
          'run',
        );

        // Null the account's email too so it can be reused by a new signup
        // (identities stay sentinel'd forever). Harmless/idempotent to re-run.
        await conn.execute(
          `UPDATE "users"
             SET "email" = NULL
           WHERE "deleted_at" IS NOT NULL
             AND "deleted_at" < ?
             AND ("deletion_state" = 'active' OR "deletion_state" IS NULL)
             AND "email" IS NOT NULL`,
          [cutoff],
          'run',
        );

        const affected = res.affectedRows ?? 0;
        if (affected > 0) {
          this.logger.info(`Anonymized ${affected} deleted account identities`);
        }
      });
    } catch (err) {
      this.logger.error('Account anonymize failed', err);
    }
  }
}
