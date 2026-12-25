import { createHash } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { CoalescedRequests } from '@common/helpers';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { NotificationPeriodCache } from '@/modules/notifications/entities/notification-period-cache.entity';
import { User } from '@/modules/users/entities/user.entity';
import { VEDIC_PERIOD_CACHE_TTL_MS } from '../constants';
import {
  localizePeriodMeaning,
  resolvePeriodLanguage,
} from '../helpers/period-meanings.helper';
import type {
  ComputePratyantardashaInput,
  PeriodCacheContext,
  PratyantardashaResult,
} from '../interfaces';
import { VedicRestClient } from './vedic-rest-client.service';

@Injectable()
export class VedicPeriodCacheService {
  private readonly inFlight = new CoalescedRequests<PratyantardashaResult>();

  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicRestClient,
  ) {}

  async computePratyantardasha(
    input: ComputePratyantardashaInput,
    context?: PeriodCacheContext,
    signal?: AbortSignal,
  ): Promise<PratyantardashaResult> {
    if ((input.chartId && !context?.userId) || (context && !input.chartId)) {
      throw new AppException('RES-002', 409);
    }
    const normalized: ComputePratyantardashaInput = {
      antarPlanet: input.antarPlanet.trim(),
      antarStartDate: input.antarStartDate.trim(),
      antarEndDate: input.antarEndDate.trim(),
      ...(input.chartId ? { chartId: input.chartId } : {}),
      ...(input.mode === undefined && input.chartId
        ? {}
        : { mode: input.mode ?? 'vedic' }),
    };
    // Bump this version when the Core calculation contract changes.
    const key = createHash('sha256')
      .update(
        JSON.stringify({
          version: 4,
          userId: context?.userId ?? null,
          sourceSnapshot: context?.chartResultExpiresAt?.getTime() ?? null,
          ...normalized,
        }),
      )
      .digest('hex');
    const inFlightKey = `${key}:${context?.language ?? ''}:${context?.accountLanguage ?? ''}`;
    return this.inFlight.run(
      inFlightKey,
      (sharedSignal) =>
        this.readOrCompute(key, normalized, context, sharedSignal),
      signal,
    );
  }

  private async readOrCompute(
    cacheKey: string,
    input: ComputePratyantardashaInput,
    context: PeriodCacheContext | undefined,
    signal: AbortSignal,
  ): Promise<PratyantardashaResult> {
    const em = this.em.fork();
    const cached = await em.findOne(
      NotificationPeriodCache,
      {
        cacheKey,
        userId: context?.userId ?? null,
        language: context?.language ?? null,
        expiresAt: { $gt: new Date() },
      },
      { fields: ['result'] },
    );
    if (cached) return cached.result;
    // Core runs outside locks; only the final ownership check and write lock.
    signal.throwIfAborted();
    const computed = await this.vedic.computePratyantardasha(input, signal);
    signal.throwIfAborted();
    const result = context
      ? {
          ...computed,
          pratyantardasas: computed.pratyantardasas.map((period) =>
            localizePeriodMeaning(period, context.language),
          ),
        }
      : computed;
    const save = (tx: EntityManager) =>
      tx.upsert(
        NotificationPeriodCache,
        {
          cacheKey,
          userId: context?.userId ?? null,
          language: context?.language ?? null,
          result,
          expiresAt: new Date(Date.now() + VEDIC_PERIOD_CACHE_TTL_MS),
        },
        {
          onConflictFields: ['cacheKey'],
          onConflictMergeFields: ['result', 'expiresAt', 'language'],
        },
      );
    if (context) {
      await em.transactional(async (tx) => {
        const user = await tx.findOne(
          User,
          { id: context.userId },
          {
            fields: ['id', 'deletionState', 'language'],
            lockMode: LockMode.PESSIMISTIC_WRITE,
            refresh: true,
          },
        );
        if (!user || user.deletionState !== AccountDeletionState.ACTIVE) {
          throw new AppException('AUTH-009', 401);
        }
        if (resolvePeriodLanguage(user.language) !== context.accountLanguage) {
          throw new AppException('RES-002', 409);
        }
        // A chart flush locks BirthData before its subscriber updates User.
        // Read committed values without a second lock to avoid reversing that
        // order. A concurrent refresh commits a new token after this account
        // lock releases, so later requests cannot reuse the old cache key.
        const birth = await tx.findOne(
          BirthData,
          { ownerUserId: context.userId },
          {
            fields: ['chartId', 'chartResultExpiresAt'],
            refresh: true,
          },
        );
        if (
          !birth ||
          birth.chartId !== input.chartId ||
          (birth.chartResultExpiresAt?.getTime() ?? null) !==
            (context.chartResultExpiresAt?.getTime() ?? null)
        ) {
          throw new AppException('RES-002', 409);
        }
        signal.throwIfAborted();
        await save(tx);
        await tx.nativeDelete(NotificationPeriodCache, {
          userId: context.userId,
          $or: [{ language: { $ne: context.language } }, { language: null }],
        });
      });
    } else {
      signal.throwIfAborted();
      await save(em);
    }
    return result;
  }

  /** A bounded sweep avoids a long delete transaction when workers scale. */
  async cleanup(now = new Date()): Promise<void> {
    const em = this.em.fork();
    let deleted: { id: string }[];
    do {
      deleted = await em.execute<{ id: string }[]>(
        `delete from notification_period_caches where id in (
        select id from notification_period_caches where expires_at <= ?
        order by expires_at, id limit 1000
        ) returning id`,
        [now],
      );
    } while (deleted.length);
  }
}
