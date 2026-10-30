// @ts-nocheck
import { jest } from '@jest/globals';
import {
  LifeMapGenerationLeaseService,
  LIFE_MAP_GENERATION_LEASE_MS,
  LIFE_MAP_GENERATION_POLL_MS,
} from '@/modules/life-map/services/life-map-generation-lease.service';

function harness() {
  const leases = new Map();
  let inTransaction = false;
  const em: any = {
    fork: jest.fn(() => em),
    getConnection: () => ({ execute: claim }),
    nativeUpdate: jest.fn(async (_entity, where, data) => {
      const current = leases.get(where.key);
      if (!current || current.owner !== where.owner) return 0;
      Object.assign(current, data);
      return 1;
    }),
    nativeDelete: jest.fn(async (_entity, where) => {
      if (leases.get(where.key)?.owner === where.owner)
        leases.delete(where.key);
    }),
    transactional: jest.fn(async (work) => {
      inTransaction = true;
      try {
        return await work(em);
      } finally {
        inTransaction = false;
      }
    }),
    findOne: jest.fn(async (_entity, where) => leases.get(where.key) ?? null),
  };
  const claim = jest.fn(async (_sql, [key, owner, ttl]) => {
    const current = leases.get(key);
    if (current && current.leaseUntil.getTime() > Date.now()) return [];
    leases.set(key, { key, owner, leaseUntil: new Date(Date.now() + ttl) });
    return [{ key }];
  });
  return { em, leases, claim, inTransaction: () => inTransaction };
}

describe('LifeMapGenerationLeaseService', () => {
  beforeEach(() => jest.useFakeTimers());
  afterEach(() => jest.useRealTimers());

  it('coalesces two replicas and reads the committed cache before starting another provider call', async () => {
    const h = harness();
    const replicaA = new LifeMapGenerationLeaseService(h.em);
    const replicaB = new LifeMapGenerationLeaseService(h.em);
    let row = null;
    let finish;
    const generated = new Promise<string>((resolve) => {
      finish = resolve;
    });
    const generate = jest.fn(() => {
      expect(h.inTransaction()).toBe(false);
      return generated;
    });
    const persist = jest.fn(async (_em, content) => {
      expect(h.inTransaction()).toBe(true);
      row = { id: 'winner', content };
      return row;
    });
    const a = replicaA.run('same-key', async () => row, generate, persist);
    const b = replicaB.run('same-key', async () => row, generate, persist);
    await jest.advanceTimersByTimeAsync(0);
    expect(generate).toHaveBeenCalledTimes(1);
    finish('Shared answer');
    await a;
    await jest.advanceTimersByTimeAsync(LIFE_MAP_GENERATION_POLL_MS);
    expect(await b).toBe(row);
    expect(generate).toHaveBeenCalledTimes(1);
    expect(persist).toHaveBeenCalledTimes(1);
    expect(h.leases.size).toBe(0);
  });

  it('takes over an expired abandoned lease without a transaction during generation', async () => {
    const h = harness();
    h.leases.set('key', {
      owner: 'crashed',
      leaseUntil: new Date(Date.now() - 1),
    });
    const service = new LifeMapGenerationLeaseService(h.em);
    const result = await service.run(
      'key',
      async () => null,
      async () => {
        expect(h.inTransaction()).toBe(false);
        return 'Recovered';
      },
      async (_em, content) => ({ content }),
    );
    expect(result.content).toBe('Recovered');
    expect(h.leases.size).toBe(0);
  });

  it('renews a long generation and cancels the provider when the heartbeat loses ownership', async () => {
    const h = harness();
    const service = new LifeMapGenerationLeaseService(h.em);
    let providerSignal;
    const persist = jest.fn();
    const running = service.run(
      'key',
      async () => null,
      async (signal) => {
        providerSignal = signal;
        return new Promise((_, reject) =>
          signal.addEventListener(
            'abort',
            () => reject(signal.reason as Error),
            {
              once: true,
            },
          ),
        );
      },
      persist,
    );
    const rejected = expect(running).rejects.toMatchObject({ code: 'AI-001' });
    await jest.advanceTimersByTimeAsync(LIFE_MAP_GENERATION_LEASE_MS / 3);
    expect(h.em.nativeUpdate).toHaveBeenCalledTimes(1);
    expect(providerSignal.aborted).toBe(false);
    const newer = {
      owner: 'newer',
      leaseUntil: new Date(Date.now() + LIFE_MAP_GENERATION_LEASE_MS),
    };
    h.leases.set('key', newer);
    await jest.advanceTimersByTimeAsync(LIFE_MAP_GENERATION_LEASE_MS / 3);
    await rejected;
    expect(providerSignal.aborted).toBe(true);
    expect(persist).not.toHaveBeenCalled();
    expect(h.leases.get('key')).toBe(newer);
  });

  it('fences stale publish and preserves a successor lease even before a heartbeat notices', async () => {
    const h = harness();
    const service = new LifeMapGenerationLeaseService(h.em);
    const persist = jest.fn();
    const newer = {
      owner: 'newer',
      leaseUntil: new Date(Date.now() + LIFE_MAP_GENERATION_LEASE_MS),
    };
    await expect(
      service.run(
        'key',
        async () => null,
        async () => {
          h.leases.set('key', newer);
          return 'Stale answer';
        },
        persist,
      ),
    ).rejects.toMatchObject({ code: 'AI-001' });
    expect(persist).not.toHaveBeenCalled();
    expect(h.leases.get('key')).toBe(newer);
  });

  it('aborts the provider when a lease renewal fails in the database', async () => {
    const h = harness();
    h.em.nativeUpdate.mockRejectedValue(new Error('database offline'));
    const service = new LifeMapGenerationLeaseService(h.em);
    let signal;
    const running = service.run(
      'key',
      async () => null,
      async (provided) => {
        signal = provided;
        return new Promise((_, reject) =>
          provided.addEventListener(
            'abort',
            () => reject(provided.reason as Error),
            { once: true },
          ),
        );
      },
      jest.fn(),
    );
    const rejected = expect(running).rejects.toMatchObject({ code: 'AI-001' });
    await jest.advanceTimersByTimeAsync(LIFE_MAP_GENERATION_LEASE_MS / 3);
    await rejected;
    expect(signal.aborted).toBe(true);
    expect(h.leases.size).toBe(0);
  });

  it('refuses publication if the lease expired before the heartbeat could renew it', async () => {
    const h = harness();
    const service = new LifeMapGenerationLeaseService(h.em);
    const persist = jest.fn();
    await expect(
      service.run(
        'key',
        async () => null,
        async () => {
          jest.setSystemTime(Date.now() + LIFE_MAP_GENERATION_LEASE_MS + 1);
          return 'Too late';
        },
        persist,
      ),
    ).rejects.toMatchObject({ code: 'AI-001' });
    expect(persist).not.toHaveBeenCalled();
  });

  it('returns newly committed cache while another replica still owns the lease', async () => {
    const h = harness();
    const owner = {
      owner: 'other-replica',
      leaseUntil: new Date(Date.now() + LIFE_MAP_GENERATION_LEASE_MS),
    };
    h.leases.set('key', owner);
    const service = new LifeMapGenerationLeaseService(h.em);
    const generate = jest.fn();
    const row = { id: 'cached', content: 'Committed' };
    expect(await service.run('key', async () => row, generate, jest.fn())).toBe(
      row,
    );
    expect(generate).not.toHaveBeenCalled();
    expect(h.leases.get('key')).toBe(owner);
    expect(h.em.nativeDelete).not.toHaveBeenCalled();
  });

  it('releases a failed generation so a retry can claim immediately', async () => {
    const h = harness();
    const service = new LifeMapGenerationLeaseService(h.em);
    const failure = new Error('provider down');
    await expect(
      service.run(
        'key',
        async () => null,
        async () => {
          throw failure;
        },
        jest.fn(),
      ),
    ).rejects.toBe(failure);
    expect(h.leases.size).toBe(0);
    expect(
      await service.run(
        'key',
        async () => null,
        async () => 'Retry',
        async (_em, content) => ({ content }),
      ),
    ).toEqual({ content: 'Retry' });
  });
});
