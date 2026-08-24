import { Injectable, NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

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
import { NotificationDto } from '../dto';
import { SendNotificationCommand } from '@/worker/jobs/handlers/send-notification.job';

@Injectable()
export class NotificationService {
  constructor(
    private readonly em: EntityManager,
    private readonly jobDispatcher: JobDispatcher,
  ) {}

  /**
   * Fire-and-forget push (laravel/lumina priority-lane model): persist the
   * notification SENT in a single transactional insert, commit, then dispatch it
   * to SQS on the `normal` lane. The row becomes SENT as soon as it is
   * dispatched — NOT after FCM delivers — so a later FCM failure leaves the row
   * SENT. That tradeoff is accepted (matches lumina, where enqueueing is the end
   * of the producer's responsibility).
   *
   * Command-bus style: the dispatched {@link SendNotificationCommand} carries
   * everything the worker needs (userId, lang, i18n keys/args) so the handler
   * never reads the notification/user rows. `lang` is resolved here from
   * `User.language`.
   *
   * Ordering matters: commit the SENT row before dispatch (dispatching inside
   * the tx would publish a ghost job on rollback). The worker relies on the job
   * being queued; it does not touch status, so setting SENT up front is correct.
   */
  async sendToUser(payload: NotifyUserPayload): Promise<void> {
    // Fork so this method is safe to call outside an HTTP request context
    // (e.g. from the @Cron reminder sweep), where using the global EM for
    // context-specific actions is disallowed.
    const em = this.em.fork();

    // Resolve the recipient's language up front so the worker handler never has
    // to read the User row — the command carries everything needed to send.
    // Callers that already loaded the User (the reminder sweep) pass `lang`
    // directly to skip a redundant lookup.
    const lang =
      payload.lang ??
      (await em.findOne(User, { id: payload.userId }))?.language ??
      'en';

    const sentAt = new Date();
    const { id } = await em.transactional(async (tx) => {
      const notification = tx.create(
        Notification,
        {
          userId: payload.userId,
          type: payload.type,
          title: payload.titleKey,
          body: payload.bodyKey,
          data: {
            ...(payload.data ?? {}),
            titleKey: payload.titleKey,
            bodyKey: payload.bodyKey,
            args: payload.args ?? {},
          },
          status: NotificationStatus.SENT,
          sentAt,
        },
        { partial: true },
      );
      // Flush so the DB-generated id (gen_random_uuid via RETURNING) is populated
      // before we dispatch. The commit at the callback's end makes it durable.
      tx.persist(notification);
      await tx.flush();
      return { id: notification.id };
    });

    // After commit: dispatch the command (full data, not just the id).
    const command: SendNotificationCommand = {
      notificationId: id,
      userId: payload.userId,
      lang,
      titleKey: payload.titleKey,
      bodyKey: payload.bodyKey,
      args: payload.args ?? {},
    };
    await this.jobDispatcher.dispatch('notification', command, {
      lane: 'normal',
    });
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
    // Strip the internal i18n snapshot (titleKey/bodyKey/args) — the localized
    // title/body are already on the row; only caller extras (e.g. deep-link)
    // are client-facing. Omit `data` entirely when nothing remains.
    const { titleKey, bodyKey, args, ...extras } = entity.data ?? {};
    void titleKey;
    void bodyKey;
    void args;
    dto.data = Object.keys(extras).length > 0 ? extras : undefined;
    dto.read_at = entity.readAt ?? null;
    dto.sent_at = entity.sentAt ?? null;
    dto.created_at = entity.createdAt;
    return dto;
  }
}
