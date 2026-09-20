import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { I18nService } from 'nestjs-i18n';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { FirebaseService } from '@common/firebase/firebase.service';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SYNASTRY_TEASER_MAX } from '@/modules/synastry/constants';

const DEAD_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-argument',
  'messaging/invalid-registration-token',
]);

/**
 * Wire payload for the `notification` SQS job — the "command" the producer dispatches and
 * the worker handler consumes (Laravel command-bus style). It carries everything the
 * handler needs to send FCM, so {@link SendNotificationJob} does NOT re-read the
 * notification/user rows: the producer resolves `lang` from `User.language` and passes the
 * i18n keys + args straight through.
 *
 * `notificationId` is a correlation id + the `@SqsJob({ uniqueBy })` advisory-lock key
 * ONLY — the handler ignores it for DB access.
 *
 * Declared as a type alias to an object literal (not a class/interface): SQS carries JSON
 * and `JobDispatcher.dispatch` takes `payload: Record<string, unknown>`. Only an object-
 * literal type satisfies that contract on both the producer (dispatch) and handler
 * (`SqsJobHandler.handle`) sides — a class instance or interface fails the index-signature
 * check. This matches the existing `handle(payload: { … })` pattern in the codebase.
 */
export type SendNotificationCommand = {
  /** Correlation id + `@SqsJob({ uniqueBy })` key. The handler does NOT load this row. */
  notificationId: string;
  userId: string;
  /** Resolved by the producer from `User.language`; the handler localizes with it. */
  lang: string;
  titleKey: string;
  bodyKey: string;
  /**
   * IDENTIFIERS + PRIMITIVES ONLY — never AI/user-generated content. This
   * payload is durable (SQS) and a terminal failure copies it verbatim into
   * the unencrypted `worker_failed_jobs.payload` column, so content must be
   * loaded by the handler at send time instead. `turnId` (a synastry turn id)
   * is the one recognized content-bearing identifier today: when present,
   * `handle()` resolves the narrative preview from `synastry_turns.result_text`
   * (encrypted at rest) and merges it into `args` before localizing.
   */
  args: Record<string, unknown>;
  /**
   * FCM `data` payload — what the CLIENT receives alongside the notification
   * and routes on when the user taps it. Carries `type` and `notificationId`
   * plus any deep-link identifier (e.g. `turnId`).
   *
   * Values are strings because FCM rejects anything else in `data`. The same
   * IDENTIFIERS-ONLY rule as `args` applies, and for the same reason: this
   * travels through SQS and lands verbatim in `worker_failed_jobs.payload` on
   * terminal failure. Never put AI/user-generated content here.
   */
  data?: Record<string, string>;
};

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
  timeout: 60,
  // Never let two workers push the same notification concurrently.
  unique: true,
  uniqueBy: ['notificationId'],
})
export class SendNotificationJob implements SqsJobHandler {
  constructor(
    private readonly firebase: FirebaseService,
    private readonly deviceTokenService: DeviceTokenService,
    private readonly i18n: I18nService,
    private readonly em: EntityManager,
    @InjectPinoLogger(SendNotificationJob.name)
    private readonly logger: PinoLogger,
  ) {}

  async handle(payload: SendNotificationCommand): Promise<void> {
    const { firebase, deviceTokenService, i18n, em, logger } = this;
    const { userId, lang, titleKey, bodyKey, data } = payload;
    let { args } = payload;

    // Synastry notifications carry only `turnId` (an identifier) in the
    // durable payload — resolve the narrative preview from its encrypted
    // source HERE, at send time, so the content never sits in SQS / DLQ.
    if (typeof args.turnId === 'string') {
      const turn = await em.findOne(SynastryTurn, { id: args.turnId });
      if (!turn) {
        // Source row missing/deleted by send time: terminal no-op — log and
        // ack (return normally), do NOT throw (would retry → DLQ).
        logger.warn(
          `notification: synastry turn ${args.turnId} not found — skipping send`,
        );
        return;
      }
      args = {
        ...args,
        preview: (turn.resultText ?? '').slice(0, SYNASTRY_TEASER_MAX),
      };
    }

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
    //    `data` rides along so a tap can be routed client-side; omitted entirely
    //    when empty rather than sent as `{}`.
    const hasData = data !== undefined && Object.keys(data).length > 0;
    const messages = tokens.map((token) => ({
      token,
      notification: { title, body },
      ...(hasData ? { data } : {}),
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
