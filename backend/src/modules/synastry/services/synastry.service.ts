import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';

import { JobDispatcher } from '@common/sqs/services';
import { PaginatedResponseDto, PaginationMeta } from '@common/dto';
import type { PaginationQueryDto } from '@common/dto';

import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import type { CustomerChartRef } from '@/modules/identity/interfaces';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import type {
  PartnerGender,
  PartnerSexualOrientation,
} from '@/modules/vedic/interfaces/vedic-rest.interface';

import { SynastryWalletService } from './synastry-wallet.service';
import { SynastryProfile } from '../entities/synastry-profile.entity';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import {
  SynastryAstrologyMode,
  SynastryDashaWindowPreset,
  SynastryProfileGender,
  SynastryTurnStatus,
} from '../enums';
import {
  CreateProfileDto,
  CreateTurnDto,
  SynastryProfileDto,
  SynastryTurnDto,
} from '../dto';

/**
 * F11 "Vedic Partner" — owns the SYNASTRY_PROFILE / SYNASTRY_TURN lifecycle.
 *
 *   - `POST /synastry` returns the partner's existing turn when one already
 *     matches the request shape; otherwise it spends a turn from the wallet
 *     pool, resolves the caller's own chart via `identity.getOrHeal()`,
 *     computes a compatibility pairing with the partner's inline birth data
 *     (F11), persists a `pending` turn, and dispatches the async
 *     `synastry-reply` job. Returns 202 immediately.
 *   - `POST /synastry/profiles` saves a partner profile (no edit/delete).
 *   - `GET /synastry` / `GET /synastry/profiles` list owned rows.
 *   - `POST /synastry/:id/open` opens a sealed answer: every first opening
 *     persists `answered_opened` and its first timestamp; paid tiers get the
 *     full text while Free gets a truncated teaser — never AUTH-003.
 */
@Injectable()
export class SynastryService {
  private readonly logger = new Logger(SynastryService.name);

  constructor(
    private readonly em: EntityManager,
    private readonly identity: CustomerChartResolverService,
    private readonly vedic: VedicRestClient,
    private readonly wallet: SynastryWalletService,
    private readonly jobDispatcher: JobDispatcher,
  ) {}

  /**
   * Return the partner's matching existing turn, or spend a pooled turn,
   * compute the compatibility pairing, persist a `pending` turn and dispatch
   * the reply job. If resolving the caller's own chart
   * (`getOrHeal`) or the core-vedic `createCompatibility` call fails (no turn
   * persisted yet) the spent turn is refunded before rethrowing (HIGH-20 —
   * `getOrHeal` previously ran ungated between spend and the refund-guarded
   * block, leaking a spent turn whenever chart resolution failed); the same
   * happens on a dispatch (infra) failure.
   */
  async sendTurn(userId: string, dto: CreateTurnDto): Promise<SynastryTurnDto> {
    const profile = await this.em.findOne(SynastryProfile, {
      id: dto.profileId,
      userId,
    });
    if (!profile) {
      throw new NotFoundException(`Synastry profile not found`);
    }

    const astrologyMode = dto.astrologyMode ?? SynastryAstrologyMode.WESTERN;
    const dashaWindowPreset =
      dto.dashaWindowPreset ?? SynastryDashaWindowPreset.THREE_YEARS;

    // Re-sending the same request shape against the same partner returns the
    // turn that already exists rather than spending another one: the pairing
    // is the same computation, and the tab reaches a saved partner by
    // re-sending. A `failed` turn is excluded — it has no answer to return,
    // so it must be recomputed (its own turn was already refunded).
    const existing = await this.em.findOne(
      SynastryTurn,
      {
        userId,
        profileId: profile.id,
        relationshipIntent: dto.relationshipIntent,
        astrologyMode,
        dashaWindowPreset,
        status: { $ne: SynastryTurnStatus.FAILED },
      },
      { orderBy: { createdAt: 'desc' } },
    );
    if (existing) {
      // Projected exactly like a fresh turn: content stays hidden until
      // `openTurn`, so this returns nothing a `GET /synastry/:id` would not.
      // Skipping `spend` also skips its AUTH-003 gate, which costs nothing —
      // a content-locked reader is redacted by the projection either way.
      return SynastryTurnDto.fromEntity(existing, { hideResultText: true });
    }

    // Spend first (AUTH-003 / QUOTA-001 thrown here before any external call).
    const wallet = await this.wallet.spend(userId);

    // core-vedic only accepts `sexualOrientation` when `gender === 'other'`
    // (vedic-partner-rest-api.md §3 / SDK proto); forwarding it for any other
    // gender makes the request fail with 400 "Invalid data".
    const wantsOrientation =
      (profile.gender as SynastryProfileGender) ===
        SynastryProfileGender.OTHER && !!profile.sexualOrientation;
    const orientation = wantsOrientation
      ? {
          sexualOrientation:
            profile.sexualOrientation as PartnerSexualOrientation,
        }
      : {};

    let ref: CustomerChartRef;
    let compatibilityId: string;
    let result: unknown;
    try {
      ref = await this.identity.getOrHeal(userId);
      ({ compatibilityId, result } = await this.vedic.createCompatibility({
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
          ...orientation,
        },
        mode: astrologyMode,
      }));
    } catch (e) {
      // Compatibility is the primary payload; chart resolution or the external
      // call failed before the turn was persisted, so refund the spent turn
      // and rethrow.
      wallet.turnsRemaining += 1;
      await this.em.flush();
      throw e;
    }

    // Best-effort dasha timeline: partner B is inline birth (no saved chart),
    // so persist a chart for B first, then request the merged timeline. Any
    // failure here must NOT strand the turn or trigger a wallet refund — the
    // compatibility scores above are the primary payload.
    let dashaTimeline: unknown;
    try {
      const bChart = await this.vedic.createChart({
        customerId: ref.customerId,
        date: profile.birthDate,
        time: profile.birthTime,
        place: profile.birthCity,
        latitude: profile.latitude,
        longitude: profile.longitude,
        timezone: profile.timezone,
        gender: profile.gender as PartnerGender,
        ...orientation,
      });
      dashaTimeline = await this.vedic.getDashaTimeline({
        partnerAChartId: ref.chartId,
        partnerBChartId: bChart.id,
        mode: astrologyMode,
        windowPreset: dashaWindowPreset,
      });
    } catch (e) {
      this.logger.warn(`synastry dasha timeline skipped: ${e}`);
    }

    const turn = this.em.create(
      SynastryTurn,
      {
        userId,
        walletId: wallet.id,
        profileId: profile.id,
        compatibilityId,
        relationshipIntent: dto.relationshipIntent,
        astrologyMode,
        dashaWindowPreset,
        status: SynastryTurnStatus.PENDING,
        result,
        dashaTimeline,
      },
      { partial: true },
    );
    this.em.persist(turn);

    try {
      await this.em.flush();
      // HIGH-24: synastry-reply is a long-running LLM/core-vedic generation
      // job (@SqsJob timeout: 120s) — route it to the 'low' lane so it can
      // never head-of-line-block the latency-sensitive 'notification' push
      // job, which shares the default 'normal' lane. The worker's priority
      // loop still drains 'low' whenever 'high'/'normal' are empty, so this
      // only deprioritizes AI generation behind notification delivery.
      await this.jobDispatcher.dispatch(
        'synastry-reply',
        { turnId: turn.id },
        { lane: 'low' },
      );
    } catch (err) {
      // Infra failure — refund the spent turn and drop the orphan row.
      wallet.turnsRemaining += 1;
      this.em.remove(turn);
      await this.em.flush();
      throw err;
    }

    // A newly-created turn is still pending. Its compatibility payload is
    // protected until the answer is generated and opened.
    return SynastryTurnDto.fromEntity(turn, { hideResultText: true });
  }

  /**
   * Save a partner profile (no edit/delete routes exist). The cap check and
   * the pool increment happen atomically in `reserveProfileSlot` (HIGH-17) —
   * previously a separate check-then-increment let two concurrent requests
   * both pass the cap check and both create a profile.
   */
  async createProfile(
    userId: string,
    dto: CreateProfileDto,
  ): Promise<SynastryProfileDto> {
    await this.wallet.reserveProfileSlot(userId);

    const profile = this.em.create(
      SynastryProfile,
      {
        userId,
        name: dto.name,
        birthDate: dto.birthDate,
        birthTime: dto.birthTime,
        birthCity: dto.birthCity,
        timezone: dto.timezone,
        latitude: dto.latitude,
        longitude: dto.longitude,
        gender: dto.gender,
        sexualOrientation: dto.sexualOrientation,
        astrologyMode: dto.astrologyMode ?? SynastryAstrologyMode.WESTERN,
      },
      { partial: true },
    );
    this.em.persist(profile);
    await this.em.flush();

    return SynastryProfileDto.fromEntity(profile);
  }

  /**
   * List the caller's saved partner profiles (newest first). Intentionally a
   * bare array rather than a paginated response: the pool is capped by
   * `SYNASTRY_FREE_PROFILE_CAP` / `SYNASTRY_PAID_PROFILE_CAP` (1 / 4), so the
   * collection is always tiny and pagination would be noise.
   */
  async getProfiles(userId: string): Promise<SynastryProfileDto[]> {
    const profiles = await this.em.find(
      SynastryProfile,
      { userId },
      { orderBy: { createdAt: 'DESC' } },
    );
    return profiles.map((p) => SynastryProfileDto.fromEntity(p));
  }

  /** List the caller's turns (answer hidden until opened). */
  async getTurns(
    userId: string,
    query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<SynastryTurnDto>> {
    const paid = await this.wallet.isPremiumTier(userId);
    const [turns, total] = await this.em.findAndCount(
      SynastryTurn,
      { userId },
      {
        limit: query.limit,
        offset: query.offset,
        orderBy: { createdAt: 'DESC', id: 'ASC' },
      },
    );
    return new PaginatedResponseDto<SynastryTurnDto>(
      turns.map((t) =>
        SynastryTurnDto.fromEntity(t, {
          // Only an opened Pro reading may include content in a list. Every
          // other state is card/metadata-only and must not leak paid content.
          hideResultText:
            !paid ||
            t.status !== SynastryTurnStatus.ANSWERED_OPENED ||
            t.contentLocked,
          teaser: !paid && t.status === SynastryTurnStatus.ANSWERED_OPENED,
        }),
      ),
      new PaginationMeta(query.page, query.limit, total),
    );
  }

  /**
   * Read one owned turn without opening it — the poll target the pending view
   * uses to learn a queued turn has been answered.
   *
   * Deliberately projects with `hideResultText`: a caller polling for a status
   * transition must never receive reading content, because opening the
   * envelope (and the entitlement decision that rides on it) is what
   * `openTurn` exists for. Without this a poller would read a sealed Pro
   * narrative for free.
   */
  async getTurn(userId: string, turnId: string): Promise<SynastryTurnDto> {
    const turn = await this.em.findOne(SynastryTurn, { id: turnId, userId });
    if (!turn) {
      throw new NotFoundException(`Synastry turn not found`);
    }
    return SynastryTurnDto.fromEntity(turn, { hideResultText: true });
  }

  /**
   * Reveal a sealed answer. Both Free and Pro openings persist the envelope
   * state; Free receives only a narrative teaser, while Pro receives every
   * protected reading field. Locked turns never reveal content.
   */
  async openTurn(userId: string, turnId: string): Promise<SynastryTurnDto> {
    const turn = await this.em.findOne(SynastryTurn, { id: turnId, userId });
    if (!turn) {
      throw new NotFoundException(`Synastry turn not found`);
    }

    if (
      turn.contentLocked ||
      turn.status === SynastryTurnStatus.ANSWERED_LOCKED
    ) {
      return SynastryTurnDto.fromEntity(turn, { hideResultText: true });
    }

    if (
      turn.status !== SynastryTurnStatus.ANSWERED_SEALED &&
      turn.status !== SynastryTurnStatus.ANSWERED_OPENED
    ) {
      return SynastryTurnDto.fromEntity(turn, { hideResultText: true });
    }

    const paid = await this.wallet.isPremiumTier(userId);
    if (turn.status === SynastryTurnStatus.ANSWERED_SEALED) {
      return this.em.transactional(async (tx) => {
        // Re-read the row under a write lock so concurrent first openings
        // cannot overwrite the original envelope timestamp.
        const lockedTurn = await tx.findOne(
          SynastryTurn,
          { id: turnId, userId },
          { lockMode: LockMode.PESSIMISTIC_WRITE },
        );
        if (!lockedTurn) {
          throw new NotFoundException(`Synastry turn not found`);
        }
        if (
          lockedTurn.contentLocked ||
          lockedTurn.status === SynastryTurnStatus.ANSWERED_LOCKED
        ) {
          return SynastryTurnDto.fromEntity(lockedTurn, {
            hideResultText: true,
          });
        }
        if (lockedTurn.status === SynastryTurnStatus.ANSWERED_SEALED) {
          lockedTurn.status = SynastryTurnStatus.ANSWERED_OPENED;
          lockedTurn.envelopeOpenedAt ??= new Date();
          await tx.flush();
        }
        return SynastryTurnDto.fromEntity(lockedTurn, { teaser: !paid });
      });
    }

    return SynastryTurnDto.fromEntity(turn, { teaser: !paid });
  }
}
