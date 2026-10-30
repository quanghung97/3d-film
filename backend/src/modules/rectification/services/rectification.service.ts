import {
  Inject,
  Injectable,
  NotFoundException,
  Optional,
  UnauthorizedException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { LockMode } from '@mikro-orm/core';
import { QuotaService } from '@common/quota';
import { randomUUID } from 'node:crypto';
import { JyotishModelError } from 'public-vedic-sdk';
import type {
  RectificationEvent as GrpcRectificationEvent,
  RectifyBirthTimeRequest,
} from 'public-vedic-sdk';

import { AppException } from '@common/exceptions';
import { Language } from '@common/enums';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
  type EntitlementTier,
} from '@common/security/entitlement-reader';
import { advisoryLockKeys } from '@common/sqs/helpers';
import type { PartnerGender } from '@/modules/vedic/interfaces';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { User } from '@/modules/users/entities/user.entity';

import { RectificationSession } from '../entities/rectification-session.entity';
import { RectificationEvent } from '../entities/rectification-event.entity';
import { LifeEvent } from '../entities/life-event.entity';
import {
  RectificationStatus,
  LifeEventSource,
  RectificationEventAuthor,
} from '../enums';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { ConversationMode } from '@/modules/conversation/enums';
import {
  CONFIDENCE_SCORE_BY_TIER,
  FREE_SWAP_WINDOW_DAYS,
  KNOWN_TIME_PADDING_HOURS,
  MAX_QUESTIONS,
  SYNTHETIC_INTERNAL_ERROR_EVENT,
  SYNTHETIC_MODEL_UNAVAILABLE_EVENT,
} from '../constants';
import type { ProposedTime, StartTurnResult, TimeWindow } from '../interfaces';
import { RectificationSessionDto } from '../dto';
import type {
  ApplyRectificationDto,
  ApplyRectificationResponseDto,
  RecommendedRectificationDto,
  RectifyTurnDto,
  SwapRectificationDto,
  SwapRectificationResponseDto,
} from '../dto';

/**
 * `USER.gender` (`male|female|other|prefer_not_to_say`) → the partner API's
 * `PartnerGender` (`male|female|other`) — mirrors
 * `onboarding.service.ts`'s `mapGender` exactly (no lossless mapping for the
 * two extra values).
 */
function mapGender(gender?: string): PartnerGender {
  return gender === 'male' || gender === 'female' ? gender : 'other';
}

/** Case A: `knownTime ± KNOWN_TIME_PADDING_HOURS`, wrapping across midnight. */
function padKnownTime(knownTime: string): TimeWindow {
  const [h, m] = knownTime.split(':').map(Number);
  const totalMinutes = h * 60 + m;
  const pad = KNOWN_TIME_PADDING_HOURS * 60;
  const minutesPerDay = 24 * 60;
  const wrap = (mins: number) =>
    ((mins % minutesPerDay) + minutesPerDay) % minutesPerDay;
  const toHHMM = (mins: number) =>
    `${Math.floor(mins / 60)
      .toString()
      .padStart(2, '0')}:${(mins % 60).toString().padStart(2, '0')}`;
  return {
    start: toHHMM(wrap(totalMinutes - pad)),
    end: toHHMM(wrap(totalMinutes + pad)),
  };
}

// YYYY-MM-DD for `now` rendered in IANA `tz`. Deliberately duplicated from
// QuotaService's private helper (not reused) to avoid an unrequested change
// to that class — see backend-common-conventions (surgical changes).
function dateInTz(now: Date, tz: string): string {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: tz,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(now); // en-CA → "YYYY-MM-DD"
}

const SUPPORTED_LANGUAGES = Object.values(Language) as string[];

/**
 * Narrows any language-ish string to a supported [Language].
 *
 * Accepts a bare code (`vi`) or a full `Accept-Language` header
 * (`vi-VN,vi;q=0.9,en;q=0.8`) by taking the first tag's primary subtag.
 * Anything unsupported yields `undefined` so the caller falls through to
 * the next source rather than forwarding a language the engine cannot use.
 */
function toSupportedLanguage(value?: string): Language | undefined {
  const tag = value?.split(',')[0]?.split(';')[0]?.split('-')[0]?.toLowerCase();
  return tag && SUPPORTED_LANGUAGES.includes(tag)
    ? (tag as Language)
    : undefined;
}

/**
 * The language core-vedic should generate its reply in:
 * explicit body field → live `Accept-Language` → the user's stored
 * preference → `en`. Every source goes through [toSupportedLanguage], so an
 * unsupported value anywhere falls through instead of reaching the engine
 * (`RectifyTurnDto.language` is only `@IsString()`, so the body field is
 * NOT pre-validated to the enum).
 *
 * The header deliberately outranks `user.language`, which is why this does
 * not go through `nestjs-i18n`: that pipeline resolves catalog keys
 * (`errors.*`, `notifications.*`) and its resolver order puts
 * `req.user.language` first — exactly backwards here. `users` exposes no
 * language-write endpoint, so the stored value goes stale the moment the
 * user switches languages in-app, while the header always carries the live
 * choice.
 */
function resolveLanguage(
  dtoLanguage: string | undefined,
  acceptLanguage: string | undefined,
  userLanguage: string | undefined,
): Language {
  return (
    toSupportedLanguage(dtoLanguage) ??
    toSupportedLanguage(acceptLanguage) ??
    toSupportedLanguage(userLanguage) ??
    Language.EN
  );
}

function addDaysToDateString(dateStr: string, days: number): string {
  const [y, m, d] = dateStr.split('-').map(Number);
  return new Date(Date.UTC(y, m - 1, d + days)).toISOString().slice(0, 10);
}

/**
 * F03 birth-time rectification — one SSE-streamed endpoint reused for every
 * Q&A turn (`POST /rectification/sessions`), plus `apply`/`swap`. Mirrors
 * `tmp/backend_demo/src/chat/chat.controller.ts`'s `rectify()` handler,
 * adapted for Astara's persisted `RectificationSession`.
 */
@Injectable()
export class RectificationService {
  constructor(
    private readonly em: EntityManager,
    private readonly grpcClient: VedicGrpcClient,
    private readonly identity: CustomerChartResolverService,
    private readonly lifeMap: LifeMapService,
    // Optional so unit specs and non-API processes stay bootable without the
    // payment module bound — same reasoning as home.service.ts. Only
    // `getRecommended` reads it, and it fails safe to 'free'.
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
    private readonly quota: QuotaService,
  ) {}

  /** Dispatches to `startTurn`/`continueTurn` by presence of `dto.sessionId`. */
  async startOrContinueTurn(
    userId: string,
    dto: RectifyTurnDto,
    acceptLanguage?: string,
  ): Promise<StartTurnResult> {
    return dto.sessionId
      ? this.continueTurn(userId, dto, acceptLanguage)
      : this.startTurn(userId, dto, acceptLanguage);
  }

  /**
   * First turn: resolves `date`/`place`/`timezone`/`gender`/`customerId` from
   * `identity`/`users` (never asks the client), then persists the session row
   * before opening the gRPC stream. The first session is free; repeat
   * sessions reserve monthly quota in the same transaction as the insert.
   */
  private async startTurn(
    userId: string,
    dto: RectifyTurnDto,
    acceptLanguage?: string,
  ): Promise<StartTurnResult> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    const birthData = await this.em.findOne(BirthData, {
      ownerUserId: userId,
    });
    if (!birthData) {
      throw new NotFoundException(`No birth data found for user ${userId}`);
    }
    if (!dto.knownTime && !dto.estimatedWindow) {
      throw new AppException('VAL-001', 400);
    }

    // Resolve coordinates for core-vedic (it requires lat/long, no geocoding).
    // A journal-mode user rectifying for the first time has none on BirthData
    // yet, so they come from the first-turn DTO; a life_map user already has
    // them persisted from onboarding's bootstrap. Persist whichever we get so
    // apply()'s updateBirthTime can read them without re-collecting.
    const latitude = dto.birth_latitude ?? birthData.latitude;
    const longitude = dto.birth_longitude ?? birthData.longitude;
    if (latitude == null || longitude == null) {
      throw new AppException('VAL-001', 400);
    }
    birthData.latitude = latitude;
    birthData.longitude = longitude;

    const timeRangeLimit: TimeWindow = dto.knownTime
      ? padKnownTime(dto.knownTime)
      : (dto.estimatedWindow as TimeWindow);

    // Serialize the session count and insert per user so concurrent starts
    // cannot both record themselves as the first session.
    const session = await this.em.transactional(async (tx) => {
      const [lockA, lockB] = advisoryLockKeys(`rectification-first:${userId}`);
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          [lockA, lockB],
          'all',
          tx.getTransactionContext(),
        );

      const isFirst =
        (await tx.count(RectificationSession, { userId, isFirst: true })) === 0;
      const quotaKey = isFirst
        ? undefined
        : await this.quota.reserve(
            { userId },
            'rectification-monthly',
            tx,
            new Date(),
            user.timezone,
          );
      const created = tx.create(
        RectificationSession,
        {
          userId,
          status: RectificationStatus.COLLECTING,
          isFirst,
          reRectQuotaUsed: quotaKey ? 1 : 0,
          quotaKey,
          timeRangeLimit,
          questionCount: 0,
          proposedTimes: [],
        },
        { partial: true },
      );
      tx.persist(created);
      await tx.flush();
      return created;
    });

    const grpcRequest: RectifyBirthTimeRequest = {
      date: birthData.birthDate,
      place: birthData.birthCity,
      timezone: birthData.timezone,
      gender: mapGender(user.gender),
      // core-vedic's rectifyBirthTime REQUIRES latitude/longitude — persisted on
      // BirthData (confirmed by live integration: it returns INVALID_ARGUMENT
      // "latitude and longitude are required." without them).
      latitude: birthData.latitude,
      longitude: birthData.longitude,
      mode: (dto.mode ??
        user.conversationMode) as RectifyBirthTimeRequest['mode'],
      language: resolveLanguage(dto.language, acceptLanguage, user.language),
      knownTime: dto.knownTime,
      estimatedWindow: dto.estimatedWindow,
      customerId: birthData.customerId,
    };

    return {
      session,
      stream: this.runTurn(session, grpcRequest, user.timezone),
    };
  }

  /**
   * Follow-up turn: resumes the engine's own session
   * (`turn-resumes-engine-session`), rejects once `questionCount >=
   * MAX_QUESTIONS` (`question-count-bounds`), and records the answer as both
   * a `RectificationEvent` (Q&A history) and a `LifeEvent` row.
   */
  private async continueTurn(
    userId: string,
    dto: RectifyTurnDto,
    acceptLanguage?: string,
  ): Promise<StartTurnResult> {
    const session = await this.em.findOne(RectificationSession, {
      id: dto.sessionId,
      userId,
    });
    if (!session) {
      throw new NotFoundException(
        `Rectification session ${dto.sessionId} not found`,
      );
    }
    if (session.status !== RectificationStatus.COLLECTING) {
      throw new AppException('VAL-001', 400);
    }
    if (session.questionCount >= MAX_QUESTIONS) {
      throw new AppException('VAL-001', 400);
    }
    if (!dto.message) {
      throw new AppException('VAL-001', 400);
    }

    const user = await this.em.findOne(User, { id: userId });
    await this.em.transactional(async (tx) => {
      const current = await tx.findOne(
        RectificationSession,
        { id: session.id },
        {
          lockMode: LockMode.PESSIMISTIC_WRITE,
          refresh: true,
        },
      );
      if (
        current &&
        !current.isFirst &&
        current.quotaKey &&
        current.reRectQuotaUsed === 0
      ) {
        current.quotaKey = await this.quota.reserve(
          { userId },
          'rectification-monthly',
          tx,
          new Date(),
          user?.timezone ?? 'UTC',
        );
        current.reRectQuotaUsed = 1;
        await tx.flush();
        session.quotaKey = current.quotaKey;
        session.reRectQuotaUsed = 1;
      }
    });
    const eventDate = dateInTz(new Date(), user?.timezone ?? 'UTC');

    this.em.persist(
      this.em.create(
        RectificationEvent,
        {
          sessionId: session.id,
          eventText: dto.message,
          eventDate,
          author: RectificationEventAuthor.USER,
        },
        { partial: true },
      ),
    );
    this.em.persist(
      this.em.create(
        LifeEvent,
        {
          userId,
          source: LifeEventSource.RECTIFICATION,
          description: dto.message,
          eventDate,
          aiMemoryEligible: true,
        },
        { partial: true },
      ),
    );
    session.questionCount += 1;
    await this.em.flush();

    const grpcRequest: RectifyBirthTimeRequest = {
      sessionId: session.engineSessionId,
      message: dto.message,
      mode: (dto.mode ??
        user?.conversationMode ??
        ConversationMode.WESTERN) as RectifyBirthTimeRequest['mode'],
      language: resolveLanguage(dto.language, acceptLanguage, user?.language),
    };

    return {
      session,
      stream: this.runTurn(session, grpcRequest, user?.timezone ?? 'UTC'),
    };
  }

  /**
   * Relays the gRPC stream, persisting side effects per event
   * (`handleEvent`). A thrown `JyotishError` (`grpc-error-thrown`) and an
   * in-stream `kind:'error'` event (`grpc-error-event`) both abandon the
   * session — the state-machine diagram
   * (docs/biz-flow/07-state-machines.md §3) is silent on an error transition
   * out of Collecting, so `Abandoned` (the closest terminal state) is used
   * rather than leaving the session stuck in `collecting`.
   */
  private async *runTurn(
    session: RectificationSession,
    grpcRequest: RectifyBirthTimeRequest,
    userTimezone: string,
  ): AsyncGenerator<
    | GrpcRectificationEvent
    | (Extract<GrpcRectificationEvent, { kind: 'result' }> & {
        proposedTimeId: string;
        event: Extract<GrpcRectificationEvent, { kind: 'result' }>['event'] & {
          confidenceScore: number;
        };
      })
  > {
    // The Priest's questions stream as `text_delta` chunks, not a whole
    // message — accumulate them per turn and persist ONE assistant
    // RectificationEvent so `GET /rectification/sessions` returns a
    // two-sided transcript (the user's answer is already persisted by
    // startTurn/continueTurn).
    let assistantText = '';
    let assistantPersisted = false;
    // Discard-on-engine-error rule (see the `finally` block below): true
    // once the turn ends via a retryable outage, a thrown error, or an
    // in-stream `kind:'error'` event.
    let turnFailed = false;
    const persistAssistantTurn = async () => {
      if (assistantPersisted || !assistantText) {
        return;
      }
      assistantPersisted = true;
      this.em.persist(
        this.em.create(
          RectificationEvent,
          {
            sessionId: session.id,
            eventText: assistantText,
            eventDate: dateInTz(new Date(), userTimezone),
            author: RectificationEventAuthor.ASSISTANT,
          },
          { partial: true },
        ),
      );
      await this.em.flush();
    };

    try {
      for await (const event of this.grpcClient.rectifyBirthTime(grpcRequest)) {
        if (event.kind === 'text_delta') {
          assistantText += event.event.content;
        }
        // The engine's `result` event carries no id of its own; the proposal
        // `id` is server-generated when we persist it. Surface it on the
        // streamed event so the client can call `apply`/`swap` with the right
        // `selectedTimeId` (there is no GET-session endpoint to fetch it from).
        const proposal = await this.handleEvent(session, event);
        // The engine's `result` event carries no id of its own; the proposal
        // `id` is server-generated when we persist it. Surface it on the
        // streamed event so the client can call `apply`/`swap` with the right
        // `selectedTimeId` (there is no GET-session endpoint to fetch it from).
        if (proposal && event.kind === 'result') {
          // Flush the accumulated assistant turn before the terminal `result`
          // frame — persisting once at stream end would be too late for a
          // Case A known-time short-circuit, where `result` IS the stream end.
          await persistAssistantTurn();
          yield {
            kind: 'result',
            event: {
              ...event.event,
              confidenceScore:
                CONFIDENCE_SCORE_BY_TIER[proposal.confidenceTier],
            },
            proposedTimeId: proposal.id,
          };
        } else {
          if (event.kind === 'error') {
            turnFailed = true;
            await this.refundFailedSession(session, true);
          }
          yield event;
        }
      }
    } catch (err) {
      turnFailed = true;
      // HIGH-05: a transient engine outage (JyotishModelError, mapped by the
      // SDK from gRPC UNAVAILABLE) is retry-able — the session must stay
      // Collecting so the client can resend the same turn, unlike every
      // other failure which abandons the session (grpc-error-thrown above).
      if (err instanceof JyotishModelError) {
        await this.refundFailedSession(session, false);
        yield SYNTHETIC_MODEL_UNAVAILABLE_EVENT;
        return;
      }
      await this.refundFailedSession(session, true);
      yield SYNTHETIC_INTERNAL_ERROR_EVENT;
    } finally {
      // Discard-on-engine-error rule: persist the accumulated assistant
      // text only when the turn did NOT end via an engine error.
      // - JyotishModelError (retryable): the session stays Collecting and
      //   the client resends the same turn, so the engine produces a fresh
      //   question — persisting the partial fragment would leave a broken
      //   half-sentence permanently above the retried question.
      // - A thrown error / in-stream `kind:'error'` event: the session is
      //   Abandoned outright, so there is no transcript worth keeping.
      // - Everything else — clean stream end, the `result` frame (already
      //   flushed above, before this `finally`, for the Case A
      //   short-circuit), and an early consumer disconnect (`for
      //   await...of` `break` in the controller calls the generator's
      //   `.return()`, which resumes here as an implicit return —
      //   `finally` runs but `catch` does not) — persists.
      // A flush failure here must never mask an in-flight exception from
      // the try/catch above, so it is swallowed (best-effort).
      if (!turnFailed) {
        try {
          await persistAssistantTurn();
        } catch {
          // best-effort — see the note above.
        }
      }
    }
  }

  /** Lock the session so repeated failure delivery cannot refund twice. */
  private async refundFailedSession(
    session: RectificationSession,
    abandon: boolean,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      const current = await tx.findOne(
        RectificationSession,
        { id: session.id },
        {
          lockMode: LockMode.PESSIMISTIC_WRITE,
          refresh: true,
        },
      );
      if (!current) return;
      if (current.reRectQuotaUsed > 0 && current.quotaKey) {
        await this.quota.refund(current.quotaKey, tx);
        current.reRectQuotaUsed = 0;
      }
      if (abandon) {
        current.status = RectificationStatus.ABANDONED;
        // A failed first session must not consume the lifetime free attempt.
        current.isFirst = false;
      }
      await tx.flush();
      session.status = current.status;
      session.isFirst = current.isFirst;
      session.reRectQuotaUsed = current.reRectQuotaUsed;
    });
  }

  /** `session_started` caches the engine session id; `result` persists the
   *  proposal and moves the session to Proposed (`terminal-result-persists-proposal`).
   *  Returns the persisted proposal (so `runTurn` can attach its id to the
   *  streamed `result` event) or `null` when nothing was stored. */
  private async handleEvent(
    session: RectificationSession,
    event: GrpcRectificationEvent,
  ): Promise<ProposedTime | null> {
    if (event.kind === 'session_started') {
      session.engineSessionId = event.event.sessionId;
      await this.em.flush();
      return null;
    }
    if (event.kind === 'result') {
      // In core-vedic, `result` is always terminal/authoritative — it is emitted
      // only by the terminal submitRectificationResult tool or the Case A
      // cusp-buffer short-circuit, never prematurely. Persist it as the proposal
      // at any question count (a Case A known-time user may get a result on
      // turn 1), and move the session to PROPOSED.
      const result = event.event;
      const proposed: ProposedTime = {
        id: randomUUID(),
        finalTime: result.finalTime,
        ascSign: result.ascSign,
        narrowedWindow: result.narrowedWindow,
        confidenceTier: result.confidenceTier,
        confidenceScore: CONFIDENCE_SCORE_BY_TIER[result.confidenceTier],
        remainingCandidateCount: result.remainingCandidateCount,
        rationale: result.rationale,
        truncated: result.truncated,
        ascendantPada: result.ascendantPada,
        ascendantQuarter: result.ascendantQuarter,
        ascendantNakshatra: result.ascendantNakshatra,
        ascendantLunarMansion: result.ascendantLunarMansion,
        ascendantResolutionPhase: result.ascendantResolutionPhase,
        proposedAt: new Date().toISOString(),
      };
      session.proposedTimes = [...session.proposedTimes, proposed];
      session.searchWindow = result.narrowedWindow;
      session.status = RectificationStatus.PROPOSED;
      await this.em.flush();
      return proposed;
    }
    return null;
  }

  /**
   * `GET /rectification/recommended` — resolves, in one round-trip, where a
   * "rectify my birth time" tap should land, so the client never walks a
   * user several screens into the flow only for `startTurn` to refuse them.
   *
   * Reports facts, not a destination: entitlement, remaining monthly quota,
   * whether an applied session is still inside its
   * free-swap window, the applied proposals, and the current birth date. The
   * client orders those into a decision; Q&A history belongs only to the
   * sessions-history endpoint and is not returned here.
   */
  async getRecommended(userId: string): Promise<RecommendedRectificationDto> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }

    const now = new Date();
    const todayInTz = dateInTz(now, user.timezone);

    const [tier, sessionCount, birthData, applied] = await Promise.all([
      this.resolveTier(userId),
      // Same count `startTurn` uses for `isFirst`, so the response accurately
      // reports whether the caller has ever started a session.
      this.em.count(RectificationSession, { userId, isFirst: true }),
      this.em.findOne(
        BirthData,
        { ownerUserId: userId },
        { fields: ['birthDate'] },
      ),
      this.em.findOne(
        RectificationSession,
        { userId, status: RectificationStatus.APPLIED },
        // `firstAppliedAt` (set at apply time), not `createdAt`, which
        // orders by when the Q&A started — those differ.
        { orderBy: { firstAppliedAt: 'DESC', id: 'ASC' } },
      ),
    ]);

    const freeSwapUntil = applied?.freeSwapUntil ?? null;
    const allowance = await this.quota.remaining(
      { userId },
      'rectification-monthly',
      now,
      user.timezone,
    );

    return {
      tier,
      quotaRemaining: allowance.remaining,
      quotaLimit: allowance.limit,
      hasAnySession: sessionCount > 0,
      proResetIn:
        tier === 'pro'
          ? this.quota
              .resetsAt('rectification-monthly', now, user.timezone)
              .toISOString()
          : null,
      appliedSessionId: applied?.id ?? null,
      freeSwapUntil,
      birthDate: birthData?.birthDate ?? null,
      // The exact comparison `swap()` enforces (a lexicographic date-string
      // compare), so the client is never told a window is open that the
      // swap call would then reject.
      isWithinFreeSwapWindow: !!freeSwapUntil && todayInTz <= freeSwapUntil,
      proposedTimes: (applied?.proposedTimes ?? []).map((p) => ({
        ...p,
        // Same back-fill `RectificationSessionDto.fromEntity` applies —
        // rows persisted before the score existed would emit `undefined`.
        confidenceScore:
          p.confidenceScore ?? CONFIDENCE_SCORE_BY_TIER[p.confidenceTier],
      })),
    };
  }

  /**
   * Resolve the tier through the entitlement reader; fails safe to 'free'
   * when the reader is unbound or throws (mirrors home.service.ts).
   */
  private async resolveTier(userId: string): Promise<EntitlementTier> {
    return (await this.entitlement?.getTier(userId)) ?? 'free';
  }

  /**
   * `GET /rectification/sessions` — returns the caller's rectification history
   * (all sessions, newest-first), each with its Q&A `events`. No pagination:
   * a user has few rectification sessions, and the user directed that
   * rectification not be paginated.
   */
  async listSessions(userId: string): Promise<RectificationSessionDto[]> {
    const sessions = await this.em.find(
      RectificationSession,
      { userId },
      { orderBy: { createdAt: 'DESC', id: 'ASC' } },
    );
    if (sessions.length === 0) {
      return [];
    }
    const events = await this.em.find(
      RectificationEvent,
      { sessionId: { $in: sessions.map((s) => s.id) } },
      { orderBy: { createdAt: 'ASC', id: 'ASC' } },
    );
    const bySession = new Map<string, RectificationEvent[]>();
    for (const e of events) {
      const arr = bySession.get(e.sessionId);
      if (arr) arr.push(e);
      else bySession.set(e.sessionId, [e]);
    }
    return sessions.map((s) =>
      RectificationSessionDto.fromEntity(s, bySession.get(s.id) ?? []),
    );
  }

  /**
   * `apply-unlocks-life-map` — calls `identity.updateBirthTime` (sets
   * `time_verified=true` internally), then `time_verified=true`,
   * `access_mode='life_map'`, `first_applied_at`=now,
   * `free_swap_until`=end of local day (`user.timezone`) + `FREE_SWAP_WINDOW_DAYS`.
   * A failed `identity.updateBirthTime` call keeps the session `Proposed`
   * ("giữ Proposed" — 08-error-catalog.md) and maps to SRV-001/500.
   */
  async apply(
    userId: string,
    sessionId: string,
    dto: ApplyRectificationDto,
  ): Promise<ApplyRectificationResponseDto> {
    const session = await this.em.findOne(RectificationSession, {
      id: sessionId,
      userId,
    });
    if (!session) {
      throw new NotFoundException(
        `Rectification session ${sessionId} not found`,
      );
    }
    if (session.status !== RectificationStatus.PROPOSED) {
      // HIGH-06: the session exists but isn't in the state apply() requires —
      // a state conflict (RES-002/409), not a malformed request (VAL-001/400).
      throw new AppException('RES-002', 409);
    }
    const proposal = session.proposedTimes.find(
      (p) => p.id === dto.selectedTimeId,
    );
    if (!proposal) {
      throw new NotFoundException(
        `Proposed time ${dto.selectedTimeId} not found`,
      );
    }
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }

    try {
      await this.identity.updateBirthTime(
        userId,
        {
          birthTime: proposal.finalTime,
          gender: mapGender(user.gender),
          mode: user.conversationMode,
        },
        (em) => this.lifeMap.invalidateInterpretations(userId, em),
      );
    } catch {
      throw new AppException('SRV-001', 500);
    }

    const now = new Date();
    session.status = RectificationStatus.APPLIED;
    session.selectedTimeId = proposal.id;
    session.firstAppliedAt = now;
    session.freeSwapUntil = addDaysToDateString(
      dateInTz(now, user.timezone),
      FREE_SWAP_WINDOW_DAYS,
    );
    user.accessMode = 'life_map';
    await this.em.flush();

    // Fire-and-forget AHA_MOMENT generation (F05). Isolated: any failure must
    // NOT roll back or fail rectification-apply, so swallow errors here.
    void this.lifeMap.generateAhaMoment(userId).catch(() => undefined);

    return {
      sessionId: session.id,
      status: session.status,
      appliedTime: proposal.finalTime,
      accessMode: user.accessMode,
      freeSwapUntil: session.freeSwapUntil,
    };
  }

  /**
   * `swap-within-window` — self-loop, stays Applied, no quota deduction.
   * `swap-outside-window` — rejects outright with QUOTA-001/402, no session
   * mutation and no quota interaction here; the client re-rectifies via a new
   * (non-first) `POST /rectification/sessions` call, where quota is deducted
   * through the existing repeat-session-quota-check path.
   */
  async swap(
    userId: string,
    sessionId: string,
    dto: SwapRectificationDto,
  ): Promise<SwapRectificationResponseDto> {
    const session = await this.em.findOne(RectificationSession, {
      id: sessionId,
      userId,
    });
    if (!session) {
      throw new NotFoundException(
        `Rectification session ${sessionId} not found`,
      );
    }
    if (session.status !== RectificationStatus.APPLIED) {
      // HIGH-06: same state-conflict reasoning as apply() above.
      throw new AppException('RES-002', 409);
    }
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }

    const todayInTz = dateInTz(new Date(), user.timezone);
    const withinWindow =
      !!session.freeSwapUntil && todayInTz <= session.freeSwapUntil;
    if (!withinWindow) {
      throw new AppException('QUOTA-001', 402);
    }

    const proposal = session.proposedTimes.find(
      (p) => p.id === dto.selectedTimeId,
    );
    if (!proposal) {
      throw new NotFoundException(
        `Proposed time ${dto.selectedTimeId} not found`,
      );
    }

    try {
      await this.identity.updateBirthTime(
        userId,
        {
          birthTime: proposal.finalTime,
          gender: mapGender(user.gender),
          mode: user.conversationMode,
        },
        (em) => this.lifeMap.invalidateInterpretations(userId, em),
      );
    } catch {
      throw new AppException('SRV-001', 500);
    }

    session.selectedTimeId = proposal.id;
    await this.em.flush();

    return {
      sessionId: session.id,
      status: session.status,
      appliedTime: proposal.finalTime,
      freeSwapUntil: session.freeSwapUntil,
    };
  }
}
