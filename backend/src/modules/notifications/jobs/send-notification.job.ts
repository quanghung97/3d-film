import { Injectable } from '@nestjs/common';
import { I18nService } from 'nestjs-i18n';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { FirebaseService } from '@common/firebase/firebase.service';
import { SendNotificationCommand } from './send-notification.command';
import { DeviceTokenService } from '../services/device-token.service';

const DEAD_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-argument',
  'messaging/invalid-registration-token',
]);

/**
 * Deliver a queued push notification via FCM.
 *
 * Command-bus style (Laravel/lumina): the producer dispatches a {@link
 * SendNotificationCommand} carrying everything needed to send — `userId`, `lang`,
 * and the i18n keys/args — so this handler does NOT read the notification or user
 * rows. The only DB access is the device-token "address book" (`findByUser` +
 * dead-token pruning). The producer already marked the notification SENT when it
 * dispatched, so this job is FCM-delivery ONLY and never touches status.
 *
 * Idempotency rests on `@SqsJob({ unique, uniqueBy })` (advisory lock prevents two
 * workers pushing the same notification concurrently) + SQS at-least-once. FCM
 * `sendEach` is not idempotent, so a redelivered message can double-push — accepted
 * under fire-and-forget.
 *
 * - Permanent (no device tokens): return normally → message is deleted from SQS.
 * - Transient (FCM network/timeout): throw → SQS retries → DLQ.
 */
@Injectable()
@SqsJob({
  type: 'notification',
  queue: 'notification',
  tries: 3,
  // Exponential-style backoff between retries (FCM/network blips back off).
  backoff: [10, 30, 60],
  // FCM multicast can hang; abort and retry rather than hold the message.
  timeout: 30,
  // Never let two workers push the same notification concurrently.
  unique: true,
  uniqueBy: ['notificationId'],
})
export class SendNotificationJob implements SqsJobHandler {
  constructor(
    private readonly firebase: FirebaseService,
    private readonly deviceTokenService: DeviceTokenService,
    private readonly i18n: I18nService,
  ) {}

  async handle(payload: SendNotificationCommand): Promise<void> {
    const { firebase, deviceTokenService, i18n } = this;
    const { userId, lang, titleKey, bodyKey, args } = payload;

    // 1. Localize title/body from the i18n keys carried in the command (in-memory).
    const title = i18n.translate<string, string>(titleKey, { lang, args });
    const body = i18n.translate<string, string>(bodyKey, { lang, args });

    // 2. Load device tokens — the only DB access (the delivery "address book").
    const deviceTokens = await deviceTokenService.findByUser(userId);
    const tokens = deviceTokens.map((t) => t.token);

    if (tokens.length === 0) {
      // Permanent: no tokens to deliver to. No status write (fire-and-forget).
      return;
    }

    // 3. Send multicast and prune dead tokens (index-aligned: responses[i] ↔ tokens[i]).
    const messages = tokens.map((token) => ({
      token,
      notification: { title, body },
    }));
    const res = await firebase.messaging().sendEach(messages);

    const dead = res.responses
      .map((r, i) => ({ r, token: tokens[i] }))
      .filter(
        (x) => !x.r.success && DEAD_TOKEN_CODES.has(x.r.error?.code ?? ''),
      )
      .map((x) => x.token);

    if (dead.length) {
      await deviceTokenService.removeDeadTokens(dead);
    }
  }
}
