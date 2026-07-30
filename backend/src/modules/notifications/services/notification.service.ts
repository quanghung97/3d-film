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
   * notification PENDING in a transaction, commit, dispatch it to SQS on the
   * `normal` lane, then mark it SENT immediately. The row becomes SENT as soon
   * as it is dispatched — NOT after FCM delivers — so a later FCM failure leaves
   * the row SENT. That tradeoff is accepted (matches lumina, where enqueueing is
   * the end of the producer's responsibility).
   *
   * Command-bus style: the dispatched {@link SendNotificationCommand} carries
   * everything the worker needs (userId, lang, i18n keys/args) so the handler
   * never reads the notification/user rows. `lang` is resolved here from
   * `User.language`.
   *
   * Ordering matters: commit before dispatch (dispatching inside the tx would
   * publish a ghost job on rollback), and dispatch before marking SENT (the
   * worker relies on the job being queued; it does not touch status).
   */
  async sendToUser(payload: NotifyUserPayload): Promise<void> {
    // Resolve the recipient's language up front so the worker handler never has
    // to read the User row — the command carries everything needed to send.
    const user = await this.em.findOne(User, { id: payload.userId });
    const lang = user?.language ?? 'en';

    const { id } = await this.em.transactional(async (tx) => {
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
          status: NotificationStatus.PENDING,
        },
        { partial: true },
      );
      // Flush so the DB-generated id (gen_random_uuid via RETURNING) is populated
      // before we dispatch. The commit at the callback's end makes it durable.
      tx.persist(notification);
      await tx.flush();
      return { id: notification.id };
    });

    // After commit: dispatch the command (full data, not just the id), then mark SENT.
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
    await this.em.nativeUpdate(
      Notification,
      { id },
      { status: NotificationStatus.SENT, sentAt: new Date() },
    );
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
