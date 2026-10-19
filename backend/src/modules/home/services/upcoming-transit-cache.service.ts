import { createHash } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import type { UpcomingTransitsRequest } from 'public-vedic-sdk';

import { AppException } from '@common/exceptions';
import { advisoryLockKeys } from '@common/sqs/helpers';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { User } from '@/modules/users/entities/user.entity';
import { UPCOMING_TRANSITS_CACHE_TTL_MS } from '../constants';
import type { UpcomingTransitsResponseDto } from '../dto';
import { HomeUpcomingTransitCache } from '../entities/home-upcoming-transit-cache.entity';

@Injectable()
export class UpcomingTransitCacheService {
  private readonly inFlight = new Map<
    string,
    Promise<UpcomingTransitsResponseDto>
  >();

  constructor(private readonly em: EntityManager) {}

  async getOrFetch(
    userId: string,
    sourceVersion: number,
    request: UpcomingTransitsRequest,
    fetch: () => Promise<UpcomingTransitsResponseDto>,
  ): Promise<UpcomingTransitsResponseDto> {
    const cacheKey = createHash('sha256')
      .update(JSON.stringify({ version: 1, userId, sourceVersion, ...request }))
      .digest('hex');
    const pending = this.inFlight.get(cacheKey);
    if (pending) return pending;
    const operation = this.readOrFetch(userId, sourceVersion, cacheKey, fetch);
    this.inFlight.set(cacheKey, operation);
    try {
      return await operation;
    } finally {
      this.inFlight.delete(cacheKey);
    }
  }

  private async readOrFetch(
    userId: string,
    sourceVersion: number,
    cacheKey: string,
    fetch: () => Promise<UpcomingTransitsResponseDto>,
  ): Promise<UpcomingTransitsResponseDto> {
    const em = this.em.fork();
    const cached = await this.readCached(em, userId, cacheKey);
    if (cached) return cached.response;
    return em.transactional(async (tx) => {
      // REASON: transaction advisory locks serialize absent/expired keys across
      // replicas. Bind to this transaction; the unary Core deadline bounds its IO.
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          advisoryLockKeys(`home-upcoming:${cacheKey}`),
          'all',
          tx.getTransactionContext(),
        );
      const existing = await this.readCached(tx, userId, cacheKey);
      if (existing) return existing.response;
      const fetchedAt = new Date();
      const response = await fetch();
      const user = await tx.findOne(
        User,
        { id: userId },
        {
          fields: ['id', 'deletionState', 'notificationPlanVersion'],
          lockMode: LockMode.PESSIMISTIC_WRITE,
          refresh: true,
        },
      );
      if (!user || user.deletionState !== AccountDeletionState.ACTIVE) {
        throw new AppException('AUTH-009', 401);
      }
      if ((user.notificationPlanVersion ?? 0) !== sourceVersion) {
        throw new AppException('RES-002', 409);
      }
      await tx.upsert(
        HomeUpcomingTransitCache,
        {
          userId,
          cacheKey,
          response,
          fetchedAt,
          expiresAt: this.expiresAt(response, fetchedAt),
        },
        {
          onConflictFields: ['cacheKey'],
          onConflictMergeFields: ['response', 'fetchedAt', 'expiresAt'],
        },
      );
      await tx.nativeDelete(HomeUpcomingTransitCache, {
        userId,
        cacheKey: { $ne: cacheKey },
        expiresAt: { $lte: fetchedAt },
      });
      return response;
    });
  }

  private readCached(em: EntityManager, userId: string, cacheKey: string) {
    const now = new Date();
    return em.findOne(
      HomeUpcomingTransitCache,
      { userId, cacheKey, fetchedAt: { $lte: now }, expiresAt: { $gt: now } },
      { fields: ['response'], refresh: true },
    );
  }

  private expiresAt(response: UpcomingTransitsResponseDto, fetchedAt: Date) {
    const start = fetchedAt.getTime();
    let next = start + UPCOMING_TRANSITS_CACHE_TTL_MS;
    const consider = (boundary: number) => {
      if (boundary > start && boundary < next) next = boundary;
    };
    for (const card of response.cards) {
      const window = card.narrativeWindow;
      const from = Date.parse(window?.startAtUtc || card.sortAtUtc);
      const until = Date.parse(window?.endAtUtc || '');
      consider(Number.isNaN(until) ? from + 1_000 : from);
      consider(until);
    }
    return new Date(next);
  }
}
