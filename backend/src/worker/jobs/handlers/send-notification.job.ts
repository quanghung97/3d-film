import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { I18nService } from 'nestjs-i18n';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob, SqsPayloadSchema } from '@common/sqs/decorators';
import { SqsJobHandler, SqsJobExecutionContext } from '@common/sqs/interfaces';
import { JobLockBusyError } from '@common/sqs/helpers';
import { FirebaseService } from '@common/firebase/firebase.service';
import { NotificationType } from '@common/enums';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { NotificationPreferenceService } from '@/modules/notifications/services/notification-preference.service';
import { Notification } from '@/modules/notifications/entities/notification.entity';
import { NotificationStatus } from '@/modules/notifications/enums';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CanonicalEntitlementService } from '@/modules/payment/services/canonical-entitlement.service';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { notificationDeliveryIsStale } from '@/modules/notifications/helpers/notification-delivery.helper';

const DEAD_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-argument',
  'messaging/invalid-registration-token',
]);
const PUSH_TIMEOUT_SECONDS = 60;
const PUSH_LEASE_MS = (PUSH_TIMEOUT_SECONDS + 30) * 1000;

/** Old messages remain consumable during a rolling worker deployment. */
export type LegacySendNotificationCommand = {
  notificationId: string;
  userId: string;
  lang: string;
  titleKey: string;
  bodyKey: string;
  args: Record<string, unknown>;
  data?: Record<string, string>;
};

/** All new producers publish identifiers only; content stays in storage. */
export type SendNotificationCommand =
  | { notificationId: string }
  | LegacySendNotificationCommand;

function isLegacy(
  payload: SendNotificationCommand,
): payload is LegacySendNotificationCommand {
  return 'userId' in payload;
}

const sendNotificationPayloadSchema: SqsPayloadSchema = {
  safeParse(input) {
    if (!input || typeof input !== 'object' || Array.isArray(input)) {
      return {
        success: false,
        error: new Error('Expected notification payload object'),
      };
    }
    const payload = input as Record<string, unknown>;
    if (typeof payload.notificationId !== 'string' || !payload.notificationId) {
      return {
        success: false,
        error: new Error('Invalid notification identifier'),
      };
    }
    if (Object.keys(payload).length === 1)
      return { success: true, data: payload };
    const required = ['userId', 'lang', 'titleKey', 'bodyKey'];
    if (
      !required.every((key) => typeof payload[key] === 'string') ||
      !payload.args ||
      typeof payload.args !== 'object' ||
      Array.isArray(payload.args) ||
      (payload.data !== undefined &&
        (!payload.data ||
          typeof payload.data !== 'object' ||
          Array.isArray(payload.data) ||
          !Object.values(payload.data).every(
            (value) => typeof value === 'string',
          )))
    ) {
      return {
        success: false,
        error: new Error('Invalid notification payload'),
      };
    }
    return { success: true, data: payload };
  },
};

/** The persisted lease serializes delivery without a transaction during FCM I/O.
 * A crash between FCM and the completion write can still deliver twice. */
@Injectable()
@SqsJob({
  type: 'notification',
  queue: 'notification',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: PUSH_TIMEOUT_SECONDS,
  unique: false,
  payloadSchema: sendNotificationPayloadSchema,
})
export class SendNotificationJob implements SqsJobHandler {
  constructor(
    private readonly firebase: FirebaseService,
    private readonly deviceTokenService: DeviceTokenService,
    private readonly notificationPreferenceService: NotificationPreferenceService,
    private readonly i18n: I18nService,
    @InjectPinoLogger(SendNotificationJob.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly canonicalEntitlement: CanonicalEntitlementService,
  ) {}

  async handle(
    payload: SendNotificationCommand,
    context?: SqsJobExecutionContext,
  ): Promise<void> {
    const signal = context?.signal;
    signal?.throwIfAborted();
    const em = this.em.fork();
    // Both legacy and identifier-only producers commit the feed row before SQS publication.
    const row = await em.findOne(Notification, { id: payload.notificationId });
    if (!this.isDeliverable(row, payload)) return;

    signal?.throwIfAborted();
    const now = new Date();
    const leaseToken = randomUUID();
    const leaseUntil = new Date(now.getTime() + PUSH_LEASE_MS);
    const claimed = await em.nativeUpdate(
      Notification,
      {
        id: row.id,
        userId: row.userId,
        status: NotificationStatus.SENT,
        pushDispatchedAt: null,
        $and: [
          { $or: [{ dueAt: null }, { dueAt: { $lte: now } }] },
          {
            $or: [{ pushLeaseUntil: null }, { pushLeaseUntil: { $lte: now } }],
          },
        ],
      },
      { pushLeaseToken: leaseToken, pushLeaseUntil: leaseUntil },
    );
    if (!claimed) {
      const current = await em.findOne(
        Notification,
        { id: row.id },
        { refresh: true },
      );
      if (this.isDeliverable(current, payload)) {
        // Defer the recovery delivery until the current lease expires.
        const remaining = Math.ceil(
          ((current.pushLeaseUntil?.getTime() ?? Date.now()) - Date.now()) /
            1000,
        );
        throw new JobLockBusyError(
          `notification:${row.id}:lease`,
          Math.max(1, remaining + 1),
        );
      }
      return;
    }

    try {
      signal?.throwIfAborted();
      await this.deliver(em, row, payload, leaseToken, leaseUntil, signal);
    } catch (error) {
      try {
        await em.nativeUpdate(
          Notification,
          { id: row.id, pushLeaseToken: leaseToken },
          { pushLeaseToken: null, pushLeaseUntil: null },
        );
      } catch (releaseError) {
        // A failed release remains recoverable when the lease expires.
        this.logger.warn(
          { err: releaseError, notificationId: row.id },
          'Notification delivery lease release failed',
        );
      }
      throw error;
    }
  }

  private isDeliverable(
    row: Notification | null,
    payload: SendNotificationCommand,
  ): row is Notification {
    return (
      !!row &&
      row.status === NotificationStatus.SENT &&
      !row.pushDispatchedAt &&
      (!row.dueAt || row.dueAt.getTime() <= Date.now()) &&
      (!isLegacy(payload) || row.userId === payload.userId)
    );
  }

  private async deliver(
    em: EntityManager,
    row: Notification,
    payload: SendNotificationCommand,
    leaseToken: string,
    leaseUntil: Date,
    signal?: AbortSignal,
  ): Promise<void> {
    const finish = async (
      updates: Partial<Notification> = { pushDispatchedAt: new Date() },
    ) => {
      await em.nativeUpdate(
        Notification,
        { id: row.id, pushLeaseToken: leaseToken },
        {
          ...updates,
          nextDispatchAt: null,
          pushLeaseToken: null,
          pushLeaseUntil: null,
        },
      );
    };
    const user = await em.findOne(User, { id: row.userId });
    if (
      !user ||
      (user.deletionState &&
        user.deletionState !== AccountDeletionState.ACTIVE) ||
      (await this.isStale(em, row, user))
    ) {
      await finish({ status: NotificationStatus.CANCELLED });
      return;
    }

    const data = row.data ?? {};
    const command: LegacySendNotificationCommand = isLegacy(payload)
      ? payload
      : {
          notificationId: row.id,
          userId: row.userId,
          lang: user.language ?? 'en',
          titleKey:
            typeof data.titleKey === 'string' ? data.titleKey : row.title,
          bodyKey: typeof data.bodyKey === 'string' ? data.bodyKey : row.body,
          args:
            data.args &&
            typeof data.args === 'object' &&
            !Array.isArray(data.args)
              ? (data.args as Record<string, unknown>)
              : {},
          data: this.pushData(row),
        };

    const type = isLegacy(payload)
      ? (command.data?.type ?? row.type)
      : row.type;
    const completion =
      type === NotificationType.ASK_ANSWERED ||
      type === NotificationType.SYNASTRY_ANSWERED ||
      type === NotificationType.SYNASTRY_FAILED;
    // Retired content is ineligible even when an old delivery remains queued.
    // The cached EntitlementService is intentionally bypassed at delivery.
    if (
      type === NotificationType.CAREER_UPDATE ||
      (isLegacy(payload) &&
        command.titleKey ===
          `notifications.${NotificationType.CAREER_UPDATE}.title`) ||
      (type === NotificationType.PRO_UPSELL &&
        (await this.canonicalEntitlement.getTier(command.userId)) !== 'free')
    ) {
      await finish({
        status: NotificationStatus.CANCELLED,
        pushDispatchedAt: new Date(),
      });
      return;
    }
    if (
      !completion &&
      !(await this.notificationPreferenceService.canReceivePush(command.userId))
    ) {
      await finish();
      return;
    }

    const deviceTokens = await this.deviceTokenService.findByUser(
      command.userId,
    );
    const tokens = deviceTokens.map((token) => token.token);
    if (tokens.length === 0) {
      await finish();
      return;
    }
    const options = { lang: command.lang, args: command.args };
    const title = this.i18n.translate<string, string>(
      command.titleKey,
      options,
    );
    const body = this.i18n.translate<string, string>(command.bodyKey, options);
    const pushData = {
      ...this.identifiers(command.data),
      recipientUserId: command.userId,
    };
    signal?.throwIfAborted();
    if (leaseUntil.getTime() <= Date.now()) {
      throw new JobLockBusyError(`notification:${row.id}:lease`, 1);
    }
    const result = await this.firebase.messaging().sendEach(
      tokens.map((token) => ({
        token,
        notification: { title, body },
        data: pushData,
      })),
    );
    const dead = result.responses.flatMap((response, index) =>
      !response.success && DEAD_TOKEN_CODES.has(response.error?.code ?? '')
        ? [tokens[index]]
        : [],
    );
    if (dead.length) await this.deviceTokenService.removeDeadTokens(dead);
    if (
      result.responses.some(
        (response) =>
          !response.success &&
          !DEAD_TOKEN_CODES.has(response.error?.code ?? ''),
      )
    ) {
      throw new Error('FCM notification delivery failed');
    }
    // FCM may resolve after the worker deadline. Record a known success only
    // if this attempt still owns the lease; a newer attempt stays untouched.
    await finish();
  }

  private identifiers(data?: Record<string, unknown>): Record<string, string> {
    const result: Record<string, string> = {};
    for (const key of ['type', 'notificationId', 'conversationId', 'turnId']) {
      if (typeof data?.[key] === 'string' && data[key]) result[key] = data[key];
    }
    return result;
  }

  private pushData(row: Notification): Record<string, string> {
    const action = row.data?.action as Record<string, unknown> | undefined;
    const args = row.data?.args as Record<string, unknown> | undefined;
    return this.identifiers({
      type: row.type,
      notificationId: row.id,
      conversationId: action?.conversationId,
      turnId: action?.turnId ?? row.data?.turnId ?? args?.turnId,
    });
  }

  private async isStale(
    em: EntityManager,
    row: Notification,
    user: User,
  ): Promise<boolean> {
    const delivery = row.data?.delivery as
      | { context?: { chartId?: string } }
      | undefined;
    const birth = delivery?.context?.chartId
      ? await em.findOne(
          BirthData,
          { ownerUserId: user.id },
          { fields: ['chartId'] },
        )
      : null;
    return notificationDeliveryIsStale(row.data, user, birth?.chartId);
  }
}
