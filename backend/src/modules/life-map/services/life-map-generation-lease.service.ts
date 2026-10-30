import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { Interpretation } from '../entities/interpretation.entity';
import { LifeMapGenerationLease } from '../entities/life-map-generation-lease.entity';

export const LIFE_MAP_GENERATION_LEASE_MS = 120_000;
export const LIFE_MAP_GENERATION_POLL_MS = 250;

@Injectable()
export class LifeMapGenerationLeaseService {
  constructor(private readonly em: EntityManager) {}

  async run(
    key: string,
    cached: (em: EntityManager) => Promise<Interpretation | null>,
    generate: (signal: AbortSignal) => Promise<string>,
    persist: (em: EntityManager, content: string) => Promise<Interpretation>,
  ): Promise<Interpretation> {
    const owner = randomUUID();
    const em = this.em.fork();
    for (;;) {
      // REASON: conditional INSERT ... ON CONFLICT with RETURNING is needed to
      // claim an absent key or steal an expired lease in one atomic statement.
      const claimed = await em.getConnection().execute<{ key: string }[]>(
        `insert into life_map_generation_leases (key, owner, lease_until)
         values (?, ?, statement_timestamp() + ? * interval '1 millisecond')
         on conflict (key) do update set owner = excluded.owner, lease_until = excluded.lease_until
         where life_map_generation_leases.lease_until <= statement_timestamp()
         returning key`,
        [key, owner, LIFE_MAP_GENERATION_LEASE_MS],
      );
      if (claimed.length) break;
      const existing = await cached(em.fork());
      if (existing) return existing;
      await new Promise((resolve) =>
        setTimeout(resolve, LIFE_MAP_GENERATION_POLL_MS),
      );
    }

    const controller = new AbortController();
    let renewing = Promise.resolve();
    const heartbeat = setInterval(() => {
      renewing = renewing
        .then(async () => {
          const updated = await em.nativeUpdate(
            LifeMapGenerationLease,
            { key, owner },
            { leaseUntil: new Date(Date.now() + LIFE_MAP_GENERATION_LEASE_MS) },
          );
          if (!updated) controller.abort(new AppException('AI-001', 503));
        })
        .catch(() => controller.abort(new AppException('AI-001', 503)));
    }, LIFE_MAP_GENERATION_LEASE_MS / 3);
    heartbeat.unref?.();
    try {
      // The previous owner may have committed just before this claim.
      const existing = await cached(em.fork());
      if (existing) return existing;
      const content = await generate(controller.signal);
      controller.signal.throwIfAborted();
      return await em.transactional(async (tx) => {
        const lease = await tx.findOne(
          LifeMapGenerationLease,
          { key },
          {
            lockMode: LockMode.PESSIMISTIC_WRITE,
            refresh: true,
          },
        );
        if (
          !lease ||
          lease.owner !== owner ||
          lease.leaseUntil.getTime() <= Date.now()
        ) {
          throw new AppException('AI-001', 503);
        }
        controller.signal.throwIfAborted();
        return persist(tx, content);
      });
    } finally {
      clearInterval(heartbeat);
      await renewing;
      // A late owner must never delete a newer replica's lease.
      await em.nativeDelete(LifeMapGenerationLease, { key, owner });
    }
  }
}
