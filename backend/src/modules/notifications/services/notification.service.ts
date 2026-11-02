import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { EntityManager, LockMode, QueryOrder } from '@mikro-orm/postgresql';
import { I18nService } from 'nestjs-i18n';
import { isUUID } from 'class-validator';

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
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { notificationDeliveryIsStale } from '../helpers/notification-delivery.helper';
import { Notification } from '../entities/notification.entity';
import { NotificationStatus } from '../enums';
import type {
  NotifyUserPayload,
  NotificationIntentInput,
  NotificationScheduleContext,
  NotificationPlanningCommand,
} from '../interfaces';
import { NotificationType } from '@common/enums';
import { NotificationBadgeDto, NotificationDto } from '../dto';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';

@Injectable()
export class NotificationService {
  constructor(
    private readonly em: EntityManager,
    private readonly jobDispatcher: JobDispatcher,
    private readonly i18n: I18nService,
    @InjectPinoLogger(NotificationService.name)
    private readonly logger: PinoLogger,
  ) {}

  /** Persist feed items before one best-effort SQS publication. */
  async sendBatchToUsers(payloads: NotifyUserPayload[]): Promise<void> {
    if (payloads.length === 0) return;
    const now = new Date();
    const notifications = await this.em.fork().transactional(async (tx) => {
      const rows = payloads.map((payload) =>
        tx.create(
          Notification,
          {
            userId: payload.userId,
            type: payload.type,
            title: payload.titleKey,
            body: payload.bodyKey,
            data: this.snapshot(payload),
            status: NotificationStatus.SENT,
            sentAt: now,
            dueAt: now,
            nextDispatchAt: null,
          },
          { partial: true },
        ),
      );
      rows.forEach((row) => tx.persist(row));
      await tx.flush();
      return rows;
    });
    await this.publish(notifications);
  }

  async sendToUser(payload: NotifyUserPayload): Promise<void> {
    return this.sendBatchToUsers([payload]);
  }

  /** The business mutation and this intent commit or roll back together. */
  async recordIntent(
    tx: EntityManager,
    userId: string,
    input: NotificationIntentInput,
  ): Promise<string | null> {
    // Serializes upserts for an account, including a concurrent reconciliation.
    const user = await tx.findOne(
      User,
      { id: userId },
      {
        lockMode: LockMode.PESSIMISTIC_WRITE,
        fields: ['id'],
      },
    );
    if (!user) return null;
    const existing = await tx.findOne(Notification, {
      userId,
      dedupKey: input.dedupKey,
    });
    const row = this.upsertIntent(tx, userId, input, existing);
    if (!row) return null;
    await tx.flush();
    return row.id;
  }

  /** Replace an account's future schedule; legacy rows have no scheduling keys. */
  async reconcileScheduled(
    userId: string,
    types: NotificationType[],
    intents: NotificationIntentInput[],
    expectedContext?: NotificationScheduleContext,
    lease?: NotificationPlanningCommand,
  ): Promise<boolean> {
    if (types.length === 0) return true;
    return this.em.fork().transactional(async (tx) => {
      const user = await tx.findOne(
        User,
        { id: userId },
        {
          lockMode: LockMode.PESSIMISTIC_WRITE,
          fields: [
            'id',
            'timezone',
            'language',
            'conversationMode',
            'deletionState',
            'notificationPlanVersion',
            'notificationPlanLeaseToken',
            'notificationPlanLeaseUntil',
            'notificationPlanStartedAt',
          ],
          refresh: true,
        },
      );
      if (!user || user.deletionState !== AccountDeletionState.ACTIVE)
        return false;
      if (
        lease &&
        (lease.userId !== userId ||
          user.notificationPlanVersion !== lease.version ||
          user.notificationPlanLeaseToken !== lease.leaseToken ||
          !user.notificationPlanStartedAt ||
          !user.notificationPlanLeaseUntil ||
          user.notificationPlanLeaseUntil.getTime() <= Date.now())
      )
        return false;
      if (expectedContext) {
        const birth = await tx.findOne(
          BirthData,
          { ownerUserId: userId },
          { fields: ['chartId'], refresh: true },
        );
        if (
          (birth?.chartId ?? null) !== expectedContext.chartId ||
          notificationDeliveryIsStale(
            {
              delivery: {
                context: {
                  timezone: expectedContext.timezone,
                  mode: expectedContext.mode,
                  language: expectedContext.language,
                  planningVersion: expectedContext.planningVersion,
                },
              },
            },
            user,
          )
        )
          return false;
      }
      const desired = intents.filter((input) =>
        types.includes(input.payload.type),
      );
      const keys = [...new Set(desired.map((input) => input.dedupKey))];
      const rows =
        keys.length === 0
          ? []
          : await tx.find(
              Notification,
              {
                userId,
                dedupKey: { $in: keys },
              },
              { limit: keys.length },
            );
      const byKey = new Map(rows.map((row) => [row.dedupKey, row]));
      await tx.nativeUpdate(
        Notification,
        {
          userId,
          type: { $in: types },
          status: NotificationStatus.PENDING,
          dueAt: { $gt: new Date() },
          dedupKey: { $ne: null, ...(keys.length ? { $nin: keys } : {}) },
        },
        { status: NotificationStatus.CANCELLED, nextDispatchAt: null },
      );
      for (const input of desired) {
        const row = this.upsertIntent(
          tx,
          userId,
          input,
          byKey.get(input.dedupKey),
        );
        if (row) byKey.set(input.dedupKey, row);
      }
      await tx.flush();
      return true;
    });
  }

  /** Commit each due release once; completions can target their own IDs. */
  async dispatchPending(notificationIds?: string[]): Promise<void> {
    if (notificationIds?.length === 0) return;
    const cutoff = new Date();
    let claimed: number;
    do {
      const now = new Date();
      const batch = await this.em.fork().transactional(async (tx) => {
        const due = await tx.find(
          Notification,
          {
            ...(notificationIds ? { id: { $in: notificationIds } } : {}),
            status: NotificationStatus.PENDING,
            dueAt: { $lte: cutoff },
            pushDispatchedAt: null,
          },
          {
            limit: 100,
            fields: [
              'id',
              'userId',
              'type',
              'status',
              'sentAt',
              'nextDispatchAt',
              'data',
            ],
            orderBy: { dueAt: 'ASC', id: 'ASC' },
            lockMode: LockMode.PESSIMISTIC_PARTIAL_WRITE,
          },
        );
        if (!due.length) return { ready: [], claimed: 0 };
        const userIds = [...new Set(due.map((row) => row.userId))];
        const users = await tx.find(
          User,
          { id: { $in: userIds } },
          {
            fields: [
              'id',
              'timezone',
              'language',
              'conversationMode',
              'deletionState',
              'notificationPlanVersion',
            ],
            limit: userIds.length,
          },
        );
        const usersById = new Map(users.map((user) => [user.id, user]));
        const chartUserIds = [
          ...new Set(
            due
              .filter((row) => {
                const data: Record<string, unknown> | undefined = row.data;
                const delivery = data?.delivery as
                  | { context?: { chartId?: string } }
                  | undefined;
                return !!delivery?.context?.chartId;
              })
              .map((row) => row.userId),
          ),
        ];
        const births = chartUserIds.length
          ? await tx.find(
              BirthData,
              { ownerUserId: { $in: chartUserIds } },
              {
                fields: ['ownerUserId', 'chartId'],
                limit: chartUserIds.length,
              },
            )
          : [];
        const chartsByUser = new Map(
          births.map((birth) => [birth.ownerUserId, birth.chartId]),
        );
        const ready: Pick<Notification, 'id' | 'userId'>[] = [];
        for (const row of due) {
          const user = usersById.get(row.userId);
          if (
            row.type === NotificationType.CAREER_UPDATE ||
            !user ||
            (user.deletionState &&
              user.deletionState !== AccountDeletionState.ACTIVE) ||
            notificationDeliveryIsStale(
              row.data,
              user,
              chartsByUser.get(row.userId),
              now.getTime(),
            )
          ) {
            row.status = NotificationStatus.CANCELLED;
            row.nextDispatchAt = null;
            continue;
          }
          row.status = NotificationStatus.SENT;
          row.sentAt ??= now;
          row.nextDispatchAt = null;
          ready.push(row);
        }
        await tx.flush();
        return { ready, claimed: due.length };
      });
      claimed = batch.claimed;
      // No queue write can escape a rolled-back business/sweep transaction.
      await this.publish(batch.ready);
    } while (claimed === 100);
  }

  private upsertIntent(
    tx: EntityManager,
    userId: string,
    input: NotificationIntentInput,
    existing?: Notification | null,
  ): Notification | null {
    if (
      existing?.status === NotificationStatus.SENT ||
      existing?.pushDispatchedAt
    )
      return null;
    const data = this.snapshot(input.payload);
    if (input.expiresAt) {
      data.delivery = {
        ...(data.delivery ?? {}),
        expiresAt: input.expiresAt.toISOString(),
      };
    }
    const values = {
      userId,
      type: input.payload.type,
      dedupKey: input.dedupKey,
      dueAt: input.dueAt,
      nextDispatchAt: null,
      title: input.payload.titleKey,
      body: input.payload.bodyKey,
      data,
      status: NotificationStatus.PENDING,
    };
    if (existing) {
      Object.assign(existing, values);
      return existing;
    }
    const row = tx.create(Notification, values, { partial: true });
    tx.persist(row);
    return row;
  }

  private snapshot(payload: NotifyUserPayload): Record<string, unknown> {
    return {
      ...(payload.data ?? {}),
      titleKey: payload.titleKey,
      bodyKey: payload.bodyKey,
      args: payload.args ?? {},
    };
  }

  private async publish(
    rows: Pick<Notification, 'id' | 'userId'>[],
  ): Promise<void> {
    for (let i = 0; i < rows.length; i += DISPATCH_CONCURRENCY) {
      const batch = rows.slice(i, i + DISPATCH_CONCURRENCY);
      const results = await Promise.allSettled(
        batch.map((row) =>
          this.jobDispatcher.dispatch(
            'notification',
            { notificationId: row.id },
            { lane: 'normal' },
          ),
        ),
      );
      results.forEach((result, j) => {
        if (result.status === 'rejected')
          this.logger.error(
            {
              err: result.reason,
              notificationId: batch[j].id,
              userId: batch[j].userId,
            },
            'Notification dispatch rejected',
          );
      });
    }
  }

  async getById(
    userId: string,
    id: string,
    lang?: string,
  ): Promise<NotificationDto> {
    const row = await this.em.findOne(Notification, {
      id,
      userId,
      status: NotificationStatus.SENT,
    });
    if (!row) throw new NotFoundException();
    const [dto] = await this.withCurrentSynastryStatus(userId, [
      this.toNotificationDto(row, lang),
    ]);
    return dto;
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
      {
        userId,
        status: NotificationStatus.SENT,
      },
      {
        limit: query.limit,
        offset: query.offset,
        orderBy: {
          sentAt: QueryOrder.DESC_NULLS_LAST,
          createdAt: 'DESC',
          id: 'ASC',
        },
      },
    );

    const notifications = await this.withCurrentSynastryStatus(
      userId,
      rows.map((n) => this.toNotificationDto(n, lang)),
    );

    return new PaginatedResponseDto<NotificationDto>(
      notifications,
      new PaginationMeta(query.page, query.limit, total),
    );
  }

  /**
   * Adds the current, owner-scoped Synastry lifecycle to synastry-answered notices.
   * The id is read from `data.action.turnId`, falling back to the legacy
   * `data.turnId` (also where `args.turnId` is merged). Any stored status is
   * dropped; it is only re-added from a SynastryTurn owned by the caller.
   */
  private async withCurrentSynastryStatus(
    userId: string,
    notifications: NotificationDto[],
  ): Promise<NotificationDto[]> {
    const turnIdOf = (n: NotificationDto): string | undefined => {
      if (!this.isSynastryNotice(n)) return undefined;
      const action = n.data?.action;
      const fromAction =
        action && typeof action === 'object'
          ? (action as { turnId?: unknown }).turnId
          : undefined;
      for (const id of [fromAction, n.data?.turnId]) {
        if (typeof id === 'string' && isUUID(id)) return id.toLowerCase();
      }
      return undefined;
    };
    const turnIds = [
      ...new Set(
        notifications
          .map(turnIdOf)
          .filter((id): id is string => id !== undefined),
      ),
    ];
    const statusByTurnId = new Map<string, string>();
    if (turnIds.length > 0) {
      const turns = await this.em.find(
        SynastryTurn,
        { id: { $in: turnIds }, userId },
        { fields: ['id', 'status'] },
      );
      for (const turn of turns) statusByTurnId.set(turn.id, turn.status);
    }

    return notifications.map((notification) => {
      if (!this.isSynastryNotice(notification)) return notification;
      const data = { ...(notification.data ?? {}) };
      delete data.status;
      const turnId = turnIdOf(notification);
      const status = turnId ? statusByTurnId.get(turnId) : undefined;
      if (status != null) data.status = status;
      notification.data = Object.keys(data).length > 0 ? data : undefined;
      return notification;
    });
  }

  private isSynastryNotice(notification: NotificationDto): boolean {
    return notification.type === NotificationType.SYNASTRY_ANSWERED;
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
      throw new NotFoundException();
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
    const {
      titleKey,
      bodyKey,
      args,
      delivery: _delivery,
      ...extras
    } = entity.data ?? {};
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
