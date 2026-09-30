import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { EntityManager } from '@mikro-orm/postgresql';
import { I18nService } from 'nestjs-i18n';

/**
 * How many notifications to dispatch concurrently per batch. Mirrors
 * OutboxRelayTask.DISPATCH_CONCURRENCY: enough parallelism to avoid head-of-line
 * blocking from a slow/failing send, bounded so we don't overwhelm SQS.
 */
const DISPATCH_CONCURRENCY = 10;

import {
  PaginatedResponseDto,
  PaginationMeta,
  PaginationQueryDto,
} from '@common/dto';
import { JobDispatcher } from '@common/sqs/services';
import { User } from '@/modules/users/entities/user.entity';
import { Notification } from '../entities/notification.entity';
import { NotificationStatus } from '../enums';
import { NotifyUserPayload } from '../interfaces';
import { NotificationBadgeDto, NotificationDto } from '../dto';
import { SendNotificationCommand } from '@/worker/jobs/handlers/send-notification.job';

@Injectable()
export class NotificationService {
  constructor(
    private readonly em: EntityManager,
    private readonly jobDispatcher: JobDispatcher,
    private readonly i18n: I18nService,
    @InjectPinoLogger(NotificationService.name)
    private readonly logger: PinoLogger,
  ) {}

  /**
   * Batched fire-and-forget push: persist every notification in ONE
   * transactional insert (a single fork + a single tx flush) and commit, then
   * dispatch each command to SQS in parallel with bounded concurrency. Replaces
   * the per-candidate fork + transaction + sequential await the reminder sweep
   * used to issue (up to 200 round-trips per page), so the sweep no longer holds
   * a DB connection open for the duration of the fan-out.
   *
   * Ordering is preserved: the SENT rows commit before dispatch (dispatching
   * inside the tx would publish a ghost job on rollback). The worker relies on
   * the job being queued; it does not touch status, so setting SENT up front is
   * correct (matches lumina, where enqueueing is the end of the producer's
   * responsibility).
   */
  async sendBatchToUsers(payloads: NotifyUserPayload[]): Promise<void> {
    if (payloads.length === 0) return;

    // Fork so this method is safe to call outside an HTTP request context
    // (e.g. from the @Cron reminder sweep), where using the global EM for
    // context-specific actions is disallowed.
    const em = this.em.fork();

    // Resolve each recipient's language up front so the worker handler never
    // has to read the User row — the command carries everything needed to send.
    // Callers that already loaded the User (the reminder sweep) pass `lang`
    // directly to skip a redundant lookup.
    const langs = await Promise.all(
      payloads.map(
        async (p) =>
          p.lang ??
          (await em.findOne(User, { id: p.userId }))?.language ??
          'en',
      ),
    );

    const sentAt = new Date();

    // One transaction, one flush: all Notification rows inserted together.
    const notifications = await em.transactional(async (tx) => {
      const created = payloads.map((p) =>
        tx.create(
          Notification,
          {
            userId: p.userId,
            type: p.type,
            title: p.titleKey,
            body: p.bodyKey,
            data: {
              ...(p.data ?? {}),
              titleKey: p.titleKey,
              bodyKey: p.bodyKey,
              args: p.args ?? {},
            },
            status: NotificationStatus.SENT,
            sentAt,
          },
          { partial: true },
        ),
      );
      created.forEach((n) => tx.persist(n));
      // Flush so DB-generated ids (gen_random_uuid via RETURNING) are populated
      // before we dispatch. The commit at the callback's end makes them durable.
      await tx.flush();
      return created;
    });

    // After commit: dispatch each command in parallel (bounded concurrency) so a
    // slow/failing send does not block the rest of the batch. allSettled absorbs
    // individual failures; the worker is idempotent on notificationId.
    for (let i = 0; i < notifications.length; i += DISPATCH_CONCURRENCY) {
      const end = Math.min(i + DISPATCH_CONCURRENCY, notifications.length);
      const batch = notifications.slice(i, end);
      const results = await Promise.allSettled(
        batch.map((n, j) => {
          const p = payloads[i + j];
          const command: SendNotificationCommand = {
            notificationId: n.id,
            userId: p.userId,
            lang: langs[i + j],
            titleKey: p.titleKey,
            bodyKey: p.bodyKey,
            args: p.args ?? {},
            data: this.toPushData(n.id, p),
          };
          return this.jobDispatcher.dispatch('notification', command, {
            lane: 'normal',
          });
        }),
      );
      results.forEach((result, j) => {
        if (result.status === 'rejected') {
          this.logger.error(
            {
              err: result.reason,
              notificationId: batch[j].id,
              userId: payloads[i + j].userId,
            },
            'Notification dispatch rejected',
          );
        }
      });
    }
  }

  /**
   * Single-recipient fire-and-forget push (see {@link sendBatchToUsers} for the
   * full contract and ordering guarantees). Kept as a thin convenience that
   * batches one payload.
   */
  async sendToUser(payload: NotifyUserPayload): Promise<void> {
    return this.sendBatchToUsers([payload]);
  }

  /**
   * One page of the in-app feed, localized into [lang] at READ time.
   *
   * Rows persist the i18n KEYS (see {@link sendBatchToUsers}), not resolved
   * text, so the feed follows the reader's current language instead of the one
   * they had when the notification was sent. [lang] comes from the
   * authenticated user (`req.user.language`); `I18nContext.current()` is
   * deliberately not used — it resolves to `undefined` under the ESM test
   * runner, which would silently pin every spec to the fallback language.
   */
  async listFeed(
    userId: string,
    query: PaginationQueryDto,
    lang?: string,
  ): Promise<PaginatedResponseDto<NotificationDto>> {
    const [rows, total] = await this.em.findAndCount(
      Notification,
      { userId, status: NotificationStatus.SENT },
      {
        limit: query.limit,
        offset: query.offset,
        orderBy: { createdAt: 'DESC', id: 'ASC' },
      },
    );

    return new PaginatedResponseDto<NotificationDto>(
      rows.map((n) => this.toNotificationDto(n, lang)),
      new PaginationMeta(query.page, query.limit, total),
    );
  }

  async getUnreadCount(userId: string): Promise<NotificationBadgeDto> {
    const unreadCount = await this.em.count(Notification, {
      userId,
      status: NotificationStatus.SENT,
      readAt: null,
    });
    return { unread_count: unreadCount };
  }

  async markRead(userId: string, id: string): Promise<void> {
    const n = await this.em.findOne(Notification, { id, userId });
    if (!n) {
      throw new NotFoundException(`Notification ${id} not found`);
    }
    n.readAt = new Date();
    await this.em.flush();
  }

  private toNotificationDto(
    entity: Notification,
    lang?: string,
  ): NotificationDto {
    const dto = new NotificationDto();
    dto.id = entity.id;
    dto.type = entity.type;

    // Strip the internal i18n snapshot (titleKey/bodyKey/args) from the
    // client-facing extras. `args` is the interpolation bag and is not
    // forwarded as-is, but its `turnId` is the deep-link
    // identifier the client needs to route with, so it's merged into the
    // extras (an explicit caller-set `data.turnId` wins). Omit `data` entirely
    // when nothing remains.
    const { titleKey, bodyKey, args, ...extras } = entity.data ?? {};
    const i18nArgs =
      args && typeof args === 'object' ? (args as Record<string, unknown>) : {};

    // Localize from the stored keys; the persisted title/body (which hold the
    // raw keys for rows written by sendBatchToUsers) are the fallback.
    dto.title = this.localize(titleKey, entity.title, lang, i18nArgs);
    dto.body = this.localize(bodyKey, entity.body, lang, i18nArgs);

    const argsTurnId =
      args && typeof args === 'object' && 'turnId' in args
        ? (args as { turnId?: unknown }).turnId
        : undefined;
    const merged =
      typeof argsTurnId === 'string' && argsTurnId.length > 0
        ? { turnId: argsTurnId, ...extras }
        : extras;
    dto.data = Object.keys(merged).length > 0 ? merged : undefined;
    dto.read_at = entity.readAt ?? null;
    dto.sent_at = entity.sentAt ?? null;
    dto.created_at = entity.createdAt;
    return dto;
  }

  /**
   * The FCM `data` block for one outgoing push — what the client routes on
   * when the user taps the notification. Without it a tapped push has no way
   * to know where to go.
   *
   * IDENTIFIERS ONLY. This is durable (SQS) and is copied verbatim into the
   * unencrypted `worker_failed_jobs.payload` on terminal failure, so it must
   * never carry AI/user-generated content — the same rule the `args` doc on
   * {@link SendNotificationCommand} spells out. Only string values survive
   * FCM, and only recognized keys are forwarded: an arbitrary caller `data`
   * bag could otherwise smuggle content into the queue.
   */
  private toPushData(
    notificationId: string,
    payload: NotifyUserPayload,
  ): Record<string, string> {
    const data: Record<string, string> = {
      type: payload.type,
      notificationId,
    };

    // The deep-link id, wherever the producer put it. Mirrors the precedence
    // toNotificationDto applies for the in-app feed: explicit `data` wins.
    const turnId = payload.data?.turnId ?? payload.args?.turnId;
    if (typeof turnId === 'string' && turnId.length > 0) {
      data.turnId = turnId;
    }

    return data;
  }

  /**
   * Resolves one i18n key into [lang], falling back to [stored] text.
   *
   * Two distinct fallback cases, both real:
   * - No key on the row (legacy rows, and the rows the e2e suite seeds) —
   *   `stored` is already human text.
   * - The key resolves to itself, which is how nestjs-i18n reports a missing
   *   translation. Returning that would ship `notifications.x.title` to the
   *   user, which is the bug this method exists to fix.
   */
  private localize(
    key: unknown,
    stored: string,
    lang: string | undefined,
    args: Record<string, unknown>,
  ): string {
    if (typeof key !== 'string' || key.length === 0) return stored;

    const translated = this.i18n.translate<string, string>(key, { lang, args });
    if (typeof translated !== 'string' || translated === key) return stored;
    return translated;
  }
}
