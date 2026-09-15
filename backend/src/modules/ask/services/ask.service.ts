import { Injectable, NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { AppException } from '@common/exceptions';
import { QuotaService } from '@common/quota';
import { JobDispatcher } from '@common/sqs/services';
import { PaginatedResponseDto, PaginationMeta } from '@common/dto';

import { User } from '@/modules/users/entities/user.entity';

import { AskSession } from '../entities/ask-session.entity';
import { AskTurn } from '../entities/ask-turn.entity';
import { AskReport } from '../entities/ask-report.entity';
import { AskTurnStatus } from '../enums';
import { AskTurnDto } from '../dto/ask-turn.dto';
import { AskTurnPreviewDto } from '../dto/ask-turn-preview.dto';
import type { CreateTurnDto, ReportTurnDto, ListTurnsQueryDto } from '../dto';
import { ASK_TURNS_LIST_WINDOW_MS } from '../constants';

// YYYY-MM-DD for `now` rendered in IANA `tz`. Deliberately duplicated from
// QuotaService's private helper (not reused) to avoid an unrequested change to
// that class — see backend-common-conventions (surgical changes).
function dateInTz(now: Date, tz: string): string {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: tz,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(now); // en-CA → "YYYY-MM-DD"
}

/**
 * F06 "Ask the Vedas" — owns the ASK_SESSION / ASK_TURN / ASK_REPORT lifecycle.
 *
 *   - `POST /ask/turns` reserves `ask-daily` quota, appends a `pending` turn to
 *     today's session (creating the session if absent), and dispatches the
 *     `ask-reply` SQS job. Crisis-topic detection is owned by core-vedic
 *     upstream (HIGH-14) — this service no longer short-circuits locally.
 *   - `GET /ask/turns` lists the caller's turns (ownership via session.user_id).
 *   - `open` reveals a turn's answer; `report` files an ASK_REPORT (REQ-ASK-004).
 */
@Injectable()
export class AskService {
  constructor(
    private readonly em: EntityManager,
    private readonly quota: QuotaService,
    private readonly jobDispatcher: JobDispatcher,
  ) {}

  /**
   * Reserve quota, persist a `pending` turn, dispatch the reply job. Quota is
   * reserved BEFORE the row exists so a rejection leaves no orphan; on a
   * dispatch (infra) failure the reservation is rolled back and the turn row
   * removed.
   */
  async sendAsk(userId: string, dto: CreateTurnDto): Promise<AskTurnDto> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} not found`);
    }

    const session = await this.getOrCreateSession(userId, user.timezone);
    const now = new Date();

    await this.quota.checkAndReserve(
      { userId },
      'ask-daily',
      now,
      user.timezone,
    );
    const turn = this.em.create(
      AskTurn,
      {
        sessionId: session.id,
        question: dto.question,
        status: AskTurnStatus.PENDING,
        currentLatitude: dto.currentLatitude,
        currentLongitude: dto.currentLongitude,
        mode: dto.mode ?? 'vedic',
        personaId: dto.personaId,
        language: dto.language,
      },
      { partial: true },
    );
    try {
      // LOW-26: the persist can fail (DB constraint/connectivity) after
      // quota was already reserved above — roll it back so a failed flush
      // doesn't leak a permanent quota slot, mirroring the dispatch-failure
      // rollback just below.
      this.em.persist(turn);
      await this.em.flush();
    } catch (err) {
      await this.quota.rollback({ userId }, 'ask-daily', now, user.timezone);
      throw err;
    }

    try {
      // HIGH-24: ask-reply is a long-running LLM/core-vedic generation job
      // (@SqsJob timeout: 120s) — route it to the 'low' lane so it can never
      // head-of-line-block the latency-sensitive 'notification' push job,
      // which shares the default 'normal' lane. The worker's priority loop
      // still drains 'low' whenever 'high'/'normal' are empty, so this only
      // deprioritizes AI generation behind notification delivery, not behind
      // real-time work.
      await this.jobDispatcher.dispatch(
        'ask-reply',
        { turnId: turn.id },
        { lane: 'low' },
      );
    } catch {
      // Infra failure dispatching — release quota and drop the orphan turn.
      await this.quota.rollback({ userId }, 'ask-daily', now, user.timezone);
      this.em.remove(turn);
      await this.em.flush();
      throw new AppException('JOB-001', 500);
    }

    return AskTurnDto.fromEntity(turn);
  }

  /**
   * Paginated list of the caller's turns from the last 30 days, answer
   * hidden until opened. MEDIUM-23: bounded to a 30-day window and optional
   * `status` filter (SRS `GET /ask/turns?status=pending`).
   */
  async listTurns(
    userId: string,
    query: ListTurnsQueryDto,
  ): Promise<PaginatedResponseDto<AskTurnPreviewDto>> {
    const since = new Date(Date.now() - ASK_TURNS_LIST_WINDOW_MS);
    const sinceDate = since.toISOString().slice(0, 10); // YYYY-MM-DD for the `date` column

    // MEDIUM-25/perf: bound to the same 30-day window instead of the
    // caller's entire AskSession history (one row per calendar day —
    // unbounded over a long-lived account).
    const sessions = await this.em.find(AskSession, {
      userId,
      sessionDate: { $gte: sinceDate },
    });
    const sessionIds = sessions.map((s) => s.id);
    if (sessionIds.length === 0) {
      return new PaginatedResponseDto<AskTurnPreviewDto>(
        [],
        new PaginationMeta(query.page, query.limit, 0),
      );
    }

    const [turns, total] = await this.em.findAndCount(
      AskTurn,
      {
        sessionId: { $in: sessionIds },
        createdAt: { $gte: since },
        ...(query.status ? { status: query.status } : {}),
      },
      {
        limit: query.limit,
        offset: query.offset,
        orderBy: { createdAt: 'DESC', id: 'ASC' },
      },
    );

    return new PaginatedResponseDto<AskTurnPreviewDto>(
      turns.map((t) => AskTurnPreviewDto.fromEntity(t)),
      new PaginationMeta(query.page, query.limit, total),
    );
  }

  /** Reveal a turn's answer ("open the envelope"). 404 if not found/owned. */
  async openEnvelope(userId: string, turnId: string): Promise<AskTurnDto> {
    const turn = await this.em.findOne(AskTurn, { id: turnId });
    await this.assertOwned(userId, turn);
    if (!turn!.envelopeOpenedAt) {
      turn!.envelopeOpenedAt = new Date();
      await this.em.flush();
    }
    return AskTurnDto.fromEntity(turn!);
  }

  /** File a report against a turn (REQ-ASK-004). 404 if not found/owned. */
  async report(
    userId: string,
    turnId: string,
    dto: ReportTurnDto,
  ): Promise<AskReport> {
    const turn = await this.em.findOne(AskTurn, { id: turnId });
    await this.assertOwned(userId, turn);
    const report = this.em.create(
      AskReport,
      { askTurnId: turnId, reason: dto.reason },
      { partial: true },
    );
    this.em.persist(report);
    await this.em.flush();
    return report;
  }

  // --- helpers ---------------------------------------------------------------

  /** Today's session per (user, local day); created if absent. */
  private async getOrCreateSession(
    userId: string,
    tz: string,
  ): Promise<AskSession> {
    const sessionDate = dateInTz(new Date(), tz);
    const existing = await this.em.findOne(AskSession, { userId, sessionDate });
    if (existing) return existing;

    const session = this.em.create(
      AskSession,
      { userId, sessionDate },
      { partial: true },
    );
    this.em.persist(session);
    try {
      await this.em.flush();
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        const again = await this.em.findOne(AskSession, {
          userId,
          sessionDate,
        });
        if (again) return again;
      }
      throw err;
    }
    return session;
  }

  /** Enforce ownership: turn must exist and belong to a session owned by `userId`. */
  private async assertOwned(
    userId: string,
    turn: AskTurn | null,
  ): Promise<void> {
    if (!turn) {
      throw new NotFoundException(`Ask turn not found`);
    }
    const session = await this.em.findOne(AskSession, { id: turn.sessionId });
    if (!session || session.userId !== userId) {
      throw new NotFoundException(`Ask turn not found`);
    }
  }
}
