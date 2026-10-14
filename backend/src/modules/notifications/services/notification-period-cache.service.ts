import { createHash } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import type {
  ComputePratyantardashaInput,
  PratyantardashaResult,
} from '@/modules/vedic/interfaces/pratyantardasha.interface';
import { NotificationPeriodCache } from '../entities/notification-period-cache.entity';

const CACHE_TTL_MS = 7 * 86_400_000;

@Injectable()
export class NotificationPeriodCacheService {
  private readonly inFlight = new Map<string, Promise<PratyantardashaResult>>();

  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicRestClient,
  ) {}

  async computePratyantardasha(
    input: ComputePratyantardashaInput,
  ): Promise<PratyantardashaResult> {
    const normalized: ComputePratyantardashaInput = {
      antarPlanet: input.antarPlanet.trim(),
      antarStartDate: input.antarStartDate.trim(),
      antarEndDate: input.antarEndDate.trim(),
      mode: input.mode ?? 'vedic',
    };
    // Bump this version when the Core calculation contract changes.
    const key = createHash('sha256')
      .update(JSON.stringify({ version: 1, ...normalized }))
      .digest('hex');
    const pending = this.inFlight.get(key);
    if (pending) return pending;
    const request = this.readOrCompute(key, normalized);
    this.inFlight.set(key, request);
    try {
      return await request;
    } finally {
      this.inFlight.delete(key);
    }
  }

  private async readOrCompute(
    cacheKey: string,
    input: ComputePratyantardashaInput,
  ): Promise<PratyantardashaResult> {
    const em = this.em.fork();
    const cached = await em.findOne(
      NotificationPeriodCache,
      { cacheKey, expiresAt: { $gt: new Date() } },
      { fields: ['result'] },
    );
    if (cached) return cached.result;
    const result = await this.vedic.computePratyantardasha(input);
    await em.upsert(
      NotificationPeriodCache,
      { cacheKey, result, expiresAt: new Date(Date.now() + CACHE_TTL_MS) },
      {
        onConflictFields: ['cacheKey'],
        onConflictMergeFields: ['result', 'expiresAt'],
      },
    );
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
