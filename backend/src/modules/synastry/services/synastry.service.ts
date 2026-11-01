import { Injectable, NotFoundException } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';

import type { Language } from '@common/enums';
import { OutboxService } from '@common/outbox';
import { advisoryLockKeys } from '@common/sqs/helpers';
import { PaginatedResponseDto, PaginationMeta } from '@common/dto';
import type { PaginationQueryDto } from '@common/dto';

import { SynastryWalletService } from './synastry-wallet.service';
import { SynastryProfile } from '../entities/synastry-profile.entity';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import {
  SynastryAstrologyMode,
  SynastryDashaWindowPreset,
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
 *   - `POST /synastry` atomically reuses or reserves the request shape,
 *     spends a wallet turn and records an outbox command. The worker prepares
 *     compatibility/timeline and generates the reading after HTTP 202.
 *   - `POST /synastry/profiles` saves a partner profile (no edit/delete).
 *   - `GET /synastry` / `GET /synastry/profiles` list owned rows.
 *   - `POST /synastry/:id/open` opens a sealed answer: every first opening
 *     persists `answered_opened` and its first timestamp, then returns the
 *     complete reading — never AUTH-003.
 */
@Injectable()
export class SynastryService {
  constructor(
    private readonly em: EntityManager,
    private readonly wallet: SynastryWalletService,
    private readonly outbox: OutboxService,
  ) {}

  /** Reserve the request, its spend and durable worker intent in one commit. */
  async sendTurn(
    userId: string,
    dto: CreateTurnDto,
    language: `${Language}` = 'en',
  ): Promise<SynastryTurnDto> {
    const profile = await this.em.findOne(SynastryProfile, {
      id: dto.profileId,
      userId,
    });
    if (!profile) {
      throw new NotFoundException(`Synastry profile not found`);
    }
    const shape = {
      userId,
      profileId: profile.id,
      relationshipIntent: dto.relationshipIntent,
      astrologyMode: dto.astrologyMode ?? SynastryAstrologyMode.WESTERN,
      dashaWindowPreset:
        dto.dashaWindowPreset ?? SynastryDashaWindowPreset.THREE_YEARS,
    };
    const turn = await this.em.transactional(async (tx) => {
      // No row exists to lock yet. A transaction-scoped request-shape lock
      // serializes reservations across replicas, and is released before Core.
      const keys = advisoryLockKeys(
        `synastry-request:${JSON.stringify(shape)}`,
      );
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          keys,
          'all',
          tx.getTransactionContext(),
        );
      const existing = await tx.findOne(
        SynastryTurn,
        { ...shape, status: { $ne: SynastryTurnStatus.FAILED } },
        { orderBy: { createdAt: 'desc', id: 'desc' }, refresh: true },
      );
      if (existing) return existing;
      const { wallet, paidTurn, paidLineageId } = await this.wallet.spendInTransaction(
        tx,
        userId,
      );
      const reserved = tx.create(
        SynastryTurn,
        {
          ...shape,
          walletId: wallet.id,
          // Empty only while durable worker preparation is still owed.
          compatibilityId: '',
          status: SynastryTurnStatus.PENDING,
          paidTurn,
          paidLineageId,
        },
        { partial: true },
      );
      tx.persist(reserved);
      // Obtain the generated turn UUID before recording its recovery command.
      await tx.flush();
      this.outbox.enqueue(
        tx,
        'synastry-reply',
        {
          turnId: reserved.id,
          userId,
          readingVoice: dto.readingVoice,
          language,
        },
        userId,
      );
      await tx.flush();
      return reserved;
    });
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
   * `SYNASTRY_FREE_PROFILE_CAP` / `SYNASTRY_PAID_PROFILE_CAP` (5 / 10), so the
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
    const preview = !(await this.wallet.isPremiumTier(userId));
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
          // Only an opened reading may include content in a list. Every other
          // state is card/metadata-only and must remain redacted.
          preview,
          hideResultText:
            t.status !== SynastryTurnStatus.ANSWERED_OPENED || t.contentLocked,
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
   * envelope is what `openTurn` exists for.
   */
  async getTurn(userId: string, turnId: string): Promise<SynastryTurnDto> {
    const turn = await this.em.findOne(
      SynastryTurn,
      { id: turnId, userId },
      {
        fields: [
          'id',
          'profileId',
          'relationshipIntent',
          'astrologyMode',
          'dashaWindowPreset',
          'status',
          'progressPercent',
          'contentLocked',
          'answeredAt',
          'envelopeOpenedAt',
          'createdAt',
        ],
      },
    );
    if (!turn) {
      throw new NotFoundException(`Synastry turn not found`);
    }
    return SynastryTurnDto.fromEntity(turn, { hideResultText: true });
  }

  /**
   * Reveal a sealed answer. Every successful opening persists the envelope
   * state and returns every protected reading field. Locked turns never reveal
   * content.
   */
  async openTurn(userId: string, turnId: string): Promise<SynastryTurnDto> {
    const preview = !(await this.wallet.isPremiumTier(userId));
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
        return SynastryTurnDto.fromEntity(lockedTurn, { preview });
      });
    }

    return SynastryTurnDto.fromEntity(turn, { preview });
  }
}
