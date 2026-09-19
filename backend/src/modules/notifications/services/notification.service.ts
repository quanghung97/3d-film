import { Injectable, NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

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
      await Promise.allSettled(
        batch.map((n, j) => {
          const p = payloads[i + j];
          const command: SendNotificationCommand = {
            notificationId: n.id,
            userId: p.userId,
            lang: langs[i + j],
            titleKey: p.titleKey,
            bodyKey: p.bodyKey,
            args: p.args ?? {},
          };
          return this.jobDispatcher.dispatch('notification', command, {
            lane: 'normal',
          });
        }),
      );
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

  async listFeed(
    userId: string,
    query: PaginationQueryDto,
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
      rows.map((n) => this.toNotificationDto(n)),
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

  private toNotificationDto(entity: Notification): NotificationDto {
    const dto = new NotificationDto();
    dto.id = entity.id;
    dto.type = entity.type;
    dto.title = entity.title;
    dto.body = entity.body;
    // Strip the internal i18n snapshot (titleKey/bodyKey) — the localized
    // title/body are already on the row. `args` is the i18n interpolation bag
    // (may carry preview text etc.) and is not forwarded as-is, but its
    // `turnId` is the deep-link identifier the client needs to route with, so
    // it's merged into the client-facing extras (an explicit caller-set
    // `data.turnId` wins). Omit `data` entirely when nothing remains.
    const { titleKey, bodyKey, args, ...extras } = entity.data ?? {};
    void titleKey;
    void bodyKey;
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
}
