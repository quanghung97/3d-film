import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import type { PersonaId } from 'public-vedic-sdk';

import { JobLockBusyError } from '@common/sqs/helpers';
import { SqsJob } from '@common/sqs/decorators';
import {
  SqsJobHandler,
  type SqsJobExecutionContext,
} from '@common/sqs/interfaces';
import { AppException } from '@common/exceptions';
import { OutboxService } from '@common/outbox';
import { NotificationType } from '@common/enums/notification-type.enum';

import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import type { PartnerGender } from '@/modules/vedic/interfaces/vedic-rest.interface';
import { SynastryProfile } from '@/modules/synastry/entities/synastry-profile.entity';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { User } from '@/modules/users/entities/user.entity';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';

import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryWallet } from '@/modules/synastry/entities/synastry-wallet.entity';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SynastryStreamEvent } from '@/modules/synastry/entities/synastry-stream-event.entity';
import {
  SynastryStreamEventKind,
  SynastryTurnStatus,
} from '@/modules/synastry/enums';
import {
  SYNASTRY_DEFAULT_PERSONA_ID,
  SYNASTRY_REPLY_FAILED_TYPE,
  SYNASTRY_STREAM_CHUNK_MIN_CHARS,
} from '@/modules/synastry/constants';

/** Wire payload for the `synastry-reply` SQS job. */
export type SynastryReplyCommand = {
  turnId: string;
  /** Absent on jobs queued before the reading-voice contract change. */
  readingVoice?: InterpretationStyle;
  userId?: string;
  language?: 'vi' | 'en';
};

/** Preparation and narrative run outside transactions, fenced by a short claim. */
const GENERATION_LEASE_MS = 150_000; // Longer than the 120-second job deadline.
class SynastryOwnershipLost extends Error {}

@Injectable()
@SqsJob({
  type: 'synastry-reply',
  queue: 'synastry-reply',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 120,
  unique: false,
})
export class SynastryReplyJob implements SqsJobHandler {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly wallet: SynastryWalletService,
    private readonly notifications: NotificationService,
    private readonly outbox: OutboxService,
    @InjectPinoLogger(SynastryReplyJob.name)
    private readonly logger: PinoLogger,
    private readonly identity: CustomerChartResolverService,
    private readonly rest: VedicRestClient,
  ) {}

  /**
   * Maps the onboarding `InterpretationStyle` (underscore-separated) to the
   * engine's `PersonaId` (hyphen-separated) — NOT a pure underscore→hyphen
   * swap (`classic_jyotishi` -> `classical-jyotishi`). Mirrors
   * `ConversationService.personaIdFor`'s exhaustive switch. Falls back to the
   * engine's own default (`digital-soulmate`) for an unmapped or missing
   * preference.
   */
  private mapPersonaId(style?: InterpretationStyle): PersonaId {
    switch (style) {
      case InterpretationStyle.DIGITAL_SOULMATE:
        return 'digital-soulmate';
      case InterpretationStyle.BEGINNER_FRIENDLY:
        return 'beginner-friendly';
      case InterpretationStyle.POETIC_STORYTELLER:
        return 'poetic-storyteller';
      case InterpretationStyle.CLASSIC_JYOTISHI:
        return 'classical-jyotishi';
      case InterpretationStyle.PRACTICAL_COACH:
        return 'practical-coach';
      case InterpretationStyle.WARM_FRIEND:
        return 'warm-friend';
      default:
        return SYNASTRY_DEFAULT_PERSONA_ID;
    }
  }

  async handle(
    payload: SynastryReplyCommand,
    context?: SqsJobExecutionContext,
  ): Promise<void> {
    const signal = context?.signal;
    signal?.throwIfAborted();
    const em = this.em.fork();
    const ownerId = randomUUID();
    const turn = await em.transactional(async (tx) => {
      const current = await tx.findOne(
        SynastryTurn,
        { id: payload.turnId },
        { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
      );
      signal?.throwIfAborted();
      if (!current) {
        this.logger.warn(`synastry-reply: turn ${payload.turnId} not found`);
        return null;
      }
      if (current.status !== SynastryTurnStatus.PENDING) return null;
      if (
        current.generationOwnerId &&
        current.generationLeaseExpiresAt &&
        current.generationLeaseExpiresAt.getTime() > Date.now()
      ) {
        // Retry rather than acknowledge the only durable recovery delivery.
        throw new JobLockBusyError(
          `synastry-turn:${current.id}:lease`,
          Math.max(
            1,
            Math.ceil(
              (current.generationLeaseExpiresAt.getTime() - Date.now()) / 1000,
            ),
          ) + 1,
        );
      }
      current.generationOwnerId = ownerId;
      current.generationLeaseExpiresAt = new Date(
        Date.now() + GENERATION_LEASE_MS,
      );
      // Pending turns cannot be opened. Discard an abandoned attempt's partial
      // replay so a later opened turn contains exactly its successful answer.
      await tx.nativeDelete(SynastryStreamEvent, { turnId: current.id });
      await tx.flush();
      return current;
    });
    if (!turn) return;

    let sequence = 0;
    const owned = async <T>(
      work: (tx: EntityManager, current: SynastryTurn) => Promise<T>,
    ): Promise<T> =>
      em.fork().transactional(async (tx) => {
        signal?.throwIfAborted();
        const current = await tx.findOne(
          SynastryTurn,
          { id: turn.id },
          { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
        );
        signal?.throwIfAborted();
        if (
          !current ||
          current.status !== SynastryTurnStatus.PENDING ||
          current.generationOwnerId !== ownerId ||
          !current.generationLeaseExpiresAt ||
          current.generationLeaseExpiresAt.getTime() <= Date.now()
        ) {
          throw new SynastryOwnershipLost(
            `Synastry ownership lost for ${turn.id}`,
          );
        }
        const result = await work(tx, current);
        signal?.throwIfAborted();
        await tx.flush();
        return result;
      });
    const frame = (
      tx: EntityManager,
      kind: SynastryStreamEventKind,
      data: { content?: string; payload?: Record<string, unknown> } = {},
    ) => {
      tx.persist(
        tx.create(
          SynastryStreamEvent,
          {
            turnId: turn.id,
            sequence: ++sequence,
            kind,
            ...data,
          },
          { partial: true },
        ),
      );
    };

    try {
      const user = await em.findOne(User, { id: turn.userId });
      const language = payload.language ?? user?.language ?? 'en';
      let answer = '';
      let pending = '';
      const flushPending = async () => {
        if (!pending) return;
        const content = pending;
        await owned(async (tx) => {
          frame(tx, SynastryStreamEventKind.TEXT_DELTA, { content });
        });
        pending = '';
      };
      try {
        if (!turn.compatibilityId) {
          const profile = await em.findOne(SynastryProfile, {
            id: turn.profileId,
            userId: turn.userId,
          });
          if (!profile) throw new AppException('AI-001', 503);
          const ref = await this.identity.getOrHeal(turn.userId);
          signal?.throwIfAborted();
          const prepared = await this.rest.createCompatibility({
            customerId: ref.customerId,
            partnerA: { chartId: ref.chartId },
            partnerB: {
              date: profile.birthDate,
              time: profile.birthTime,
              place: profile.birthCity,
              latitude: profile.latitude,
              longitude: profile.longitude,
              timezone: profile.timezone,
              gender: profile.gender as PartnerGender,
            },
            mode: turn.astrologyMode,
            language,
          });
          await owned(async (_tx, current) => {
            current.compatibilityId = prepared.compatibilityId;
            current.result = prepared.result;
          });
          turn.compatibilityId = prepared.compatibilityId;
          // Timeline is best effort. Core already persisted inline partner B;
          // never create a second chart merely to obtain this identifier.
          if (prepared.partnerBChartId) {
            try {
              const timeline = await this.rest.getDashaTimeline({
                partnerAChartId: ref.chartId,
                partnerBChartId: prepared.partnerBChartId,
                mode: turn.astrologyMode,
                language,
                windowPreset: turn.dashaWindowPreset,
              });
              await owned(async (_tx, current) => {
                current.dashaTimeline = timeline;
              });
            } catch (error) {
              if (signal?.aborted || error instanceof SynastryOwnershipLost)
                throw error;
              this.logger.warn(`synastry dasha timeline skipped: ${error}`);
            }
          }
        }
        await owned(async (_tx, current) => {
          current.progressPercent = Math.max(current.progressPercent ?? 0, 45);
        });
        signal?.throwIfAborted();
        const request = {
          compatibilityId: turn.compatibilityId,
          mode: turn.astrologyMode as 'vedic' | 'western',
          language,
          windowPreset: turn.dashaWindowPreset,
          personaId: this.mapPersonaId(
            payload.readingVoice ?? user?.preferredInterpretationStyle,
          ),
        };
        const stream = signal
          ? this.vedic.compatibilityNarrative(request, { signal })
          : this.vedic.compatibilityNarrative(request);
        for await (const ev of stream) {
          signal?.throwIfAborted();
          if (ev.kind === 'text_delta') {
            answer += ev.event.content;
            pending += ev.event.content;
            if (pending.length >= SYNASTRY_STREAM_CHUNK_MIN_CHARS)
              await flushPending();
          } else if (ev.kind === 'error') {
            throw new AppException('AI-001', 503);
          }
        }
        await flushPending();
        await owned(async (_tx, current) => {
          current.progressPercent = 90;
        });
      } catch (error) {
        if (signal?.aborted || error instanceof SynastryOwnershipLost)
          throw error;
        this.logger.error(
          `synastry-reply: generation failed for ${turn.id}: ${error}`,
        );
        await owned(async (tx, current) => {
          const refundApplied = await this.wallet.refundInTransaction(
            tx,
            current,
          );
          frame(tx, SynastryStreamEventKind.ERROR, {
            payload: { code: 'AI-001' },
          });
          current.generationOwnerId = undefined;
          current.generationLeaseExpiresAt = undefined;
          this.outbox.enqueue(
            tx,
            SYNASTRY_REPLY_FAILED_TYPE,
            { turnId: current.id, userId: current.userId, refundApplied },
            current.userId,
          );
        });
        return;
      }
      const isPremium = await this.wallet.isPremiumTier(turn.userId);
      const notificationId = await owned(async (tx, current) => {
        const wallet = await tx.findOne(SynastryWallet, {
          id: current.walletId,
        });
        current.resultText = answer;
        current.interpretationLength =
          user?.preferredInterpretationLength !== InterpretationLength.BRIEF &&
          !isPremium
            ? InterpretationLength.BRIEF
            : user?.preferredInterpretationLength;
        current.contentLocked =
          current.contentLocked || !!wallet?.contentLocked;
        current.status = SynastryTurnStatus.ANSWERED_SEALED;
        current.progressPercent = 100;
        current.answeredAt = new Date();
        current.generationOwnerId = undefined;
        current.generationLeaseExpiresAt = undefined;
        frame(tx, SynastryStreamEventKind.DONE);
        return this.notifications.recordIntent(tx, current.userId, {
          dedupKey: `synastry-answered:${current.id}`,
          dueAt: new Date(),
          payload: {
            userId: current.userId,
            type: NotificationType.SYNASTRY_ANSWERED,
            titleKey: 'notifications.synastry-answered.title',
            bodyKey: 'notifications.synastry-answered.body',
            data: {
              action: {
                version: 1,
                type: 'synastry_letters',
                turnId: current.id,
              },
            },
          },
        });
      });
      try {
        if (notificationId)
          await this.notifications.dispatchPending([notificationId]);
      } catch (error) {
        this.logger.warn(
          `synastry-reply: notification for ${turn.id} failed: ${error}`,
        );
      }
    } finally {
      // Timeout/persistence failures leave the spent reservation retryable.
      // A stale worker can only clear its own token, never a replacement owner.
      await em.fork().nativeUpdate(
        SynastryTurn,
        {
          id: turn.id,
          status: SynastryTurnStatus.PENDING,
          generationOwnerId: ownerId,
        },
        { generationOwnerId: null, generationLeaseExpiresAt: null },
      );
    }
  }
}
