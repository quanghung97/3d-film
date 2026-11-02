import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { I18nService } from 'nestjs-i18n';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob, SqsPayloadSchema } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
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

/** Durable retry state prevents ordinary redelivery after a completed send.
 * A crash between FCM and the completion write can still deliver twice. */
@Injectable()
@SqsJob({
  type: 'notification',
  queue: 'notification',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 60,
  unique: true,
  uniqueBy: ['notificationId'],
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

  async handle(payload: SendNotificationCommand): Promise<void> {
    let command: LegacySendNotificationCommand;
    let stored: Notification | undefined;
    const em = this.em.fork();
    if (isLegacy(payload)) {
      const user = await em.findOne(
        User,
        { id: payload.userId },
        { fields: ['id', 'deletionState'] },
      );
      if (
        !user ||
        (user.deletionState &&
          user.deletionState !== AccountDeletionState.ACTIVE)
      )
        return;
      command = payload;
    } else {
      const row = await em.findOne(Notification, {
        id: payload.notificationId,
      });
      if (
        !row ||
        row.status !== NotificationStatus.SENT ||
        row.pushDispatchedAt ||
        (row.dueAt && row.dueAt.getTime() > Date.now())
      )
        return;
      const user = await em.findOne(User, { id: row.userId });
      if (
        !user ||
        (user.deletionState &&
          user.deletionState !== AccountDeletionState.ACTIVE) ||
        (await this.isStale(em, row, user))
      ) {
        await em.nativeUpdate(
          Notification,
          { id: row.id },
          {
            status: NotificationStatus.CANCELLED,
            nextDispatchAt: null,
          },
        );
        return;
      }
      stored = row;
      const data = row.data ?? {};
      command = {
        notificationId: row.id,
        userId: row.userId,
        lang: user.language ?? 'en',
        titleKey: typeof data.titleKey === 'string' ? data.titleKey : row.title,
        bodyKey: typeof data.bodyKey === 'string' ? data.bodyKey : row.body,
        args:
          data.args &&
          typeof data.args === 'object' &&
          !Array.isArray(data.args)
            ? (data.args as Record<string, unknown>)
            : {},
        data: this.pushData(row),
      };
    }

    const type = stored?.type ?? command.data?.type;
    const completion =
      type === NotificationType.ASK_ANSWERED ||
      type === NotificationType.SYNASTRY_ANSWERED ||
      type === NotificationType.SYNASTRY_FAILED;
    const finish = async () => {
      if (stored)
        await em.nativeUpdate(
          Notification,
          { id: stored.id },
          {
            pushDispatchedAt: new Date(),
            nextDispatchAt: null,
          },
        );
    };
    // Retired content is ineligible even when an old delivery remains queued.
    // The cached EntitlementService is intentionally bypassed at delivery.
    if (
      type === NotificationType.CAREER_UPDATE ||
      (!type &&
        command.titleKey ===
          `notifications.${NotificationType.CAREER_UPDATE}.title`) ||
      (type === NotificationType.PRO_UPSELL &&
        (await this.canonicalEntitlement.getTier(command.userId)) !== 'free')
    ) {
      if (stored)
        await em.nativeUpdate(
          Notification,
          { id: stored.id },
          {
            status: NotificationStatus.CANCELLED,
          },
        );
      await finish();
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
    const data = {
      ...this.identifiers(command.data),
      recipientUserId: command.userId,
    };
    const result = await this.firebase.messaging().sendEach(
      tokens.map((token) => ({
        token,
        notification: { title, body },
        data,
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
