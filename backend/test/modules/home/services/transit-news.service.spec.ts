// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { getLoggerToken } from 'nestjs-pino';

import {
  TRANSIT_NEWS_CACHE_TTL_MS,
  TRANSIT_NEWS_STALE_TTL_MS,
} from '@/modules/home/constants';
import { TransitNewsService } from '@/modules/home/services/transit-news.service';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';

function makeUser(overrides: Record<string, unknown> = {}) {
  return { id: 'u1', timezone: 'Asia/Ho_Chi_Minh', ...overrides };
}

/**
 * A realistic `PanchangaAspect` as the partner actually returns it — the
 * derivation under test reads `aspectHouse`, so a `{ id }` stub would silently
 * exercise nothing.
 */
function makeAspect(overrides: Record<string, unknown> = {}) {
  return {
    pairKey: 'Saturn:Venus:7th House',
    aspectingPlanet: 'Saturn',
    aspectedPlanet: 'Venus',
    aspectType: '7th House',
    aspectHouse: 7,
    entryAtUtc: '2026-09-21T00:56:00.000Z',
    entryAtLocal: '2026-09-21T07:56:00+07:00',
    exactAtUtc: '2026-09-21T02:50:00.000Z',
    exactAtLocal: '2026-09-21T09:50:00+07:00',
    exitAtUtc: '2026-09-21T04:45:00.000Z',
    exitAtLocal: '2026-09-21T11:45:00+07:00',
    timezone: 'Asia/Ho_Chi_Minh',
    orb: 0.00005670961417081344,
    aspectingRetrograde: false,
    aspectedRetrograde: true,
    aspectingSign: 'Aries',
    aspectedSign: 'Libra',
    ...overrides,
  };
}

async function setup(user: any, vedicRestOverrides: Record<string, any> = {}) {
  const em: any = {
    findOne: jest.fn().mockResolvedValue(user),
  };
  const vedicRest = {
    getPanchangaEvents: jest.fn().mockResolvedValue([{ id: 'e1' }]),
    getPanchangaAspects: jest.fn().mockResolvedValue([makeAspect()]),
    ...vedicRestOverrides,
  };

  const moduleRef = await Test.createTestingModule({
    providers: [
      TransitNewsService,
      { provide: EntityManager, useValue: em },
      { provide: VedicRestClient, useValue: vedicRest },
      {
        provide: getLoggerToken(TransitNewsService.name),
        useValue: { warn: jest.fn(), error: jest.fn(), info: jest.fn() },
      },
    ],
  }).compile();
  return { service: moduleRef.get(TransitNewsService), em, vedicRest };
}

describe('TransitNewsService.getLatest', () => {
  it('does not append Moon rows when non-Moon event or aspect data is sparse', async () => {
    const moonEvent = { id: 'moon', planet: 'Moon' };
    const getPanchangaEvents = jest
      .fn()
      .mockResolvedValueOnce([
        { id: 'sun', planet: 'Sun' },
        { id: 'mercury', planet: 'Mercury' },
      ])
      .mockResolvedValueOnce([moonEvent]);
    const getPanchangaAspects = jest
      .fn()
      .mockResolvedValueOnce([
        makeAspect({
          pairKey: 'Mars:Venus:7th House',
          aspectingPlanet: 'Mars',
          aspectedPlanet: 'Venus',
        }),
      ])
      .mockResolvedValueOnce([
        makeAspect({
          pairKey: 'Moon:Mercury:7th House',
          aspectingPlanet: 'Moon',
          aspectedPlanet: 'Mercury',
        }),
        makeAspect({
          pairKey: 'Mercury:Moon:7th House',
          aspectingPlanet: 'Mercury',
          aspectedPlanet: 'Moon',
        }),
      ]);
    const { service } = await setup(makeUser(), {
      getPanchangaEvents,
      getPanchangaAspects,
    });

    const res = await service.getLatest('u1');

    expect(res.events.map((event) => event.id)).toEqual(['sun', 'mercury']);
    expect(res.aspects.map((aspect) => aspect.pairKey)).toEqual([
      'Mars:Venus:7th House',
    ]);
    expect(getPanchangaEvents).toHaveBeenCalledTimes(1);
    expect(getPanchangaAspects).toHaveBeenCalledTimes(2);
    expect(getPanchangaAspects.mock.calls[1][0]).toEqual(
      expect.objectContaining({ limit: 6 }),
    );
  });

  it('excludes Moon events and aspects in both directions from the latest response', async () => {
    const { service, vedicRest } = await setup(makeUser(), {
      getPanchangaEvents: jest.fn().mockResolvedValue([
        { id: 'moon', planet: 'Moon' },
        { id: 'sun', planet: 'Sun' },
        { id: 'mercury', planet: 'Mercury' },
        { id: 'venus', planet: 'Venus' },
      ]),
      getPanchangaAspects: jest.fn().mockResolvedValue([
        makeAspect({ aspectingPlanet: 'Moon' }),
        makeAspect({ aspectedPlanet: 'Moon' }),
        makeAspect({ aspectingPlanet: 'Mars', aspectedPlanet: 'Venus' }),
        makeAspect({
          pairKey: 'Jupiter:Saturn:7th House',
          aspectingPlanet: 'Jupiter',
          aspectedPlanet: 'Saturn',
        }),
        makeAspect({
          pairKey: 'Venus:Mars:7th House',
          aspectingPlanet: 'Venus',
          aspectedPlanet: 'Mars',
        }),
      ]),
    });

    const res = await service.getLatest('u1');

    expect(
      vedicRest.getPanchangaEvents.mock.calls[0][0].excludePlanets,
    ).toEqual(['Moon']);
    expect(res.events.map((event) => event.id)).toEqual([
      'sun',
      'mercury',
      'venus',
    ]);
    expect(res.aspects).toHaveLength(3);
    expect(res.aspects[0].aspectingPlanet).toBe('Mars');
    expect(
      res.aspects.every(
        (aspect) =>
          aspect.aspectingPlanet !== 'Moon' && aspect.aspectedPlanet !== 'Moon',
      ),
    ).toBe(true);
    expect(res.empty).toBe(false);
  });

  it('returns an empty feed when Moon is the only available latest data', async () => {
    const { service } = await setup(makeUser(), {
      getPanchangaEvents: jest
        .fn()
        .mockResolvedValue([{ id: 'moon', planet: 'Moon' }]),
      getPanchangaAspects: jest
        .fn()
        .mockResolvedValue([makeAspect({ aspectedPlanet: 'Moon' })]),
    });

    const res = await service.getLatest('u1');

    expect(res.events).toEqual([]);
    expect(res.aspects).toEqual([]);
    expect(res.empty).toBe(true);
  });

  it('returns events + aspects + asOf, empty=false on non-empty', async () => {
    const { service, vedicRest } = await setup(makeUser());

    const res = await service.getLatest('u1');

    expect(res.empty).toBe(false);
    expect(res.events).toHaveLength(1);
    expect(res.aspects).toHaveLength(1);
    expect(typeof res.asOf).toBe('string');
    expect(vedicRest.getPanchangaEvents).toHaveBeenCalledWith(
      expect.objectContaining({ timezone: 'Asia/Ho_Chi_Minh' }),
    );
    expect(vedicRest.getPanchangaAspects).toHaveBeenCalledWith(
      expect.objectContaining({ timezone: 'Asia/Ho_Chi_Minh' }),
    );
  });

  it('empty state returns {empty:true} and does NOT throw (5xx avoided)', async () => {
    const { service } = await setup(makeUser(), {
      getPanchangaEvents: jest.fn().mockResolvedValue([]),
      getPanchangaAspects: jest.fn().mockResolvedValue([]),
    });

    const res = await service.getLatest('u1');
    expect(res.empty).toBe(true);
    expect(res.events).toEqual([]);
    expect(res.aspects).toEqual([]);
  });

  it('uses only today in the user timezone for western latest, including supplemental aspects', async () => {
    jest.useFakeTimers();
    jest.setSystemTime(new Date('2026-09-29T03:35:00.000Z'));
    const { service, vedicRest } = await setup(
      makeUser({ conversationMode: 'vedic' }),
    );

    try {
      await service.getLatest('u1', 'western');

      const expectedRange = {
        from: '2026-09-28T17:00:00.000Z',
        to: '2026-09-29T17:00:00.000Z',
        timezone: 'Asia/Ho_Chi_Minh',
      };
      expect(vedicRest.getPanchangaEvents.mock.calls[0][0]).toEqual(
        expect.objectContaining(expectedRange),
      );
      for (const [query] of vedicRest.getPanchangaAspects.mock.calls) {
        expect(query).toEqual(
          expect.objectContaining({ ...expectedRange, mode: 'western' }),
        );
      }
    } finally {
      jest.useRealTimers();
    }
  });

  it('builds a 14-day window [today-7d, today+7d] for Vedic latest', async () => {
    const { service, vedicRest } = await setup(
      makeUser({ conversationMode: 'vedic' }),
    );
    await service.getLatest('u1');

    const eventsArg = vedicRest.getPanchangaEvents.mock.calls[0][0];
    const from = new Date(eventsArg.from).getTime();
    const to = new Date(eventsArg.to).getTime();
    const spanDays = (to - from) / 86_400_000;
    // Window is [start-of-day - 7d, end-of-day + 7d] ~= 14 days plus a partial
    // day from the in-day offsets. Assert it's tightly around 14 days.
    expect(spanDays).toBeGreaterThanOrEqual(13.9);
    expect(spanDays).toBeLessThanOrEqual(15.1);
    expect(eventsArg.timezone).toBe('Asia/Ho_Chi_Minh');
  });

  it(
    'asks the partner for only the rows the hero renders, rather than a ' +
      'fortnight it discards',
    async () => {
      const { service, vedicRest } = await setup(makeUser());
      await service.getLatest('u1');

      expect(vedicRest.getPanchangaEvents.mock.calls[0][0].limit).toBe(3);
      expect(vedicRest.getPanchangaAspects.mock.calls[0][0].limit).toBe(3);
    },
  );

  it(
    'leaves the filterable reads on their own limit, which the hero cap ' +
      'must not narrow',
    async () => {
      const { service, vedicRest } = await setup(makeUser());
      await service.getEvents('u1');
      await service.getAspects('u1', { limit: 50 });

      expect(vedicRest.getPanchangaEvents.mock.calls[0][0].limit).toBe(100);
      expect(vedicRest.getPanchangaAspects.mock.calls[0][0].limit).toBe(50);
    },
  );

  it('falls back to UTC when the user has no timezone', async () => {
    const { service, vedicRest } = await setup(makeUser({ timezone: null }));
    await service.getLatest('u1');
    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].timezone).toBe('UTC');
  });
});

describe('TransitNewsService — in-day caching', () => {
  it('serves a repeat view from cache instead of hitting the slow partner twice', async () => {
    const { service, vedicRest } = await setup(makeUser());

    const first = await service.getLatest('u1');
    const second = await service.getLatest('u1');

    expect(vedicRest.getPanchangaEvents).toHaveBeenCalledTimes(1);
    expect(vedicRest.getPanchangaAspects).toHaveBeenCalledTimes(2);
    expect(second.events).toEqual(first.events);
    expect(second.aspects).toEqual(first.aspects);
  });

  it('keys the cache by window+timezone, so another timezone is a separate fetch', async () => {
    const { service, vedicRest } = await setup(makeUser());

    await service.getEvents('u1', { timezone: 'Asia/Ho_Chi_Minh' });
    await service.getEvents('u1', { timezone: 'America/New_York' });

    expect(vedicRest.getPanchangaEvents).toHaveBeenCalledTimes(2);
  });

  it('keys the cache by filters, so a different filter set is a separate fetch', async () => {
    const { service, vedicRest } = await setup(makeUser());

    await service.getEvents('u1', { planets: ['sun'] });
    await service.getEvents('u1', { planets: ['moon'] });
    await service.getEvents('u1', { planets: ['sun'] });

    expect(vedicRest.getPanchangaEvents).toHaveBeenCalledTimes(2);
  });

  it('caches events and aspects independently (one kind must not answer for the other)', async () => {
    const { service, vedicRest } = await setup(makeUser());

    await service.getEvents('u1');
    await service.getAspects('u1');

    expect(vedicRest.getPanchangaEvents).toHaveBeenCalledTimes(1);
    expect(vedicRest.getPanchangaAspects).toHaveBeenCalledTimes(1);
  });

  it('does not cache a failure — the next view retries the partner', async () => {
    const getPanchangaEvents = jest
      .fn()
      .mockRejectedValueOnce(new Error('partner timed out'))
      .mockResolvedValue([{ id: 'e1' }]);
    const { service } = await setup(makeUser(), { getPanchangaEvents });

    await expect(service.getEvents('u1')).rejects.toThrow();
    const res = await service.getEvents('u1');

    expect(res.events).toHaveLength(1);
    expect(getPanchangaEvents).toHaveBeenCalledTimes(2);
  });

  it('collapses concurrent views of the same window into ONE partner call', async () => {
    let resolveEvents: (value: unknown) => void = () => {};
    const inFlight = new Promise((resolve) => {
      resolveEvents = resolve;
    });
    const getPanchangaEvents = jest.fn().mockReturnValue(inFlight);
    const { service } = await setup(makeUser(), { getPanchangaEvents });

    const both = Promise.all([
      service.getEvents('u1'),
      service.getEvents('u1'),
    ]);
    resolveEvents([{ id: 'e1' }]);
    const [a, b] = await both;

    expect(getPanchangaEvents).toHaveBeenCalledTimes(1);
    expect(a.events).toEqual(b.events);
  });
});

describe('TransitNewsService — reader mode', () => {
  /**
   * An explicit window so both users request the same key space; the derived
   * 14-day window would still be identical, but pinning it keeps the expected
   * key strings literal.
   */
  const WINDOW = {
    from: '2026-09-14T00:00:00Z',
    to: '2026-09-28T00:00:00Z',
    timezone: 'Asia/Ho_Chi_Minh',
  };

  it(
    'keys the cache by reader mode, so a western view can never be served ' +
      'the vedic payload for the same window',
    async () => {
      const { service, em, vedicRest } = await setup(makeUser());
      em.findOne.mockImplementation(
        (_entity: unknown, filter: { id: string }) =>
          Promise.resolve(
            makeUser({
              id: filter.id,
              conversationMode: filter.id === 'w1' ? 'western' : 'vedic',
            }),
          ),
      );

      await service.getEvents('w1', WINDOW);
      await service.getEvents('v1', WINDOW);

      // One partner call per mode — the second user is NOT answered from the
      // first user's cache entry.
      expect(vedicRest.getPanchangaEvents).toHaveBeenCalledTimes(2);

      const keys = [...(service as any).cache.keys()]
        .filter((key: string) => key.startsWith('events|'))
        .sort();
      expect(keys).toEqual([
        'events|[["from","2026-09-14T00:00:00Z"],["limit",100],["mode","vedic"],["timezone","Asia/Ho_Chi_Minh"],["to","2026-09-28T00:00:00Z"]]',
        'events|[["from","2026-09-14T00:00:00Z"],["limit",100],["mode","western"],["timezone","Asia/Ho_Chi_Minh"],["to","2026-09-28T00:00:00Z"]]',
      ]);
    },
  );

  it('sends the user reader mode on the events partner query', async () => {
    const { service, vedicRest } = await setup(
      makeUser({ conversationMode: 'western' }),
    );

    await service.getEvents('u1', WINDOW);

    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].mode).toBe('western');
  });

  it('sends the user reader mode on the aspects partner query', async () => {
    const { service, vedicRest } = await setup(
      makeUser({ conversationMode: 'vedic' }),
    );

    await service.getAspects('u1', WINDOW);

    expect(vedicRest.getPanchangaAspects.mock.calls[0][0].mode).toBe('vedic');
  });

  it('getLatest inherits the user mode on both reads with no extra code path', async () => {
    const { service, vedicRest } = await setup(
      makeUser({ conversationMode: 'western' }),
    );

    await service.getLatest('u1');

    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].mode).toBe('western');
    expect(vedicRest.getPanchangaAspects.mock.calls[0][0].mode).toBe('western');
  });

  it('getLatest lets the explicitly requested mode override the stored user mode on both partner reads', async () => {
    const { service, vedicRest } = await setup(
      makeUser({ conversationMode: 'vedic' }),
    );

    await service.getLatest('u1', 'western');

    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].mode).toBe('western');
    expect(vedicRest.getPanchangaAspects.mock.calls[0][0].mode).toBe('western');
  });

  it('defaults to western when the user has no saved mode', async () => {
    const { service, vedicRest } = await setup(makeUser());

    await service.getLatest('u1');

    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].mode).toBe('western');
    expect(vedicRest.getPanchangaAspects.mock.calls[0][0].mode).toBe('western');
  });

  it('resolves mode and timezone once for latest and once per filterable read', async () => {
    const { service, em } = await setup(
      makeUser({ conversationMode: 'western' }),
    );

    await service.getEvents('u1');
    expect(em.findOne).toHaveBeenCalledTimes(1);

    await service.getAspects('u1');
    expect(em.findOne).toHaveBeenCalledTimes(2);

    await service.getLatest('u1');
    expect(em.findOne).toHaveBeenCalledTimes(3);
  });

  it('falls back to western when the user row is missing', async () => {
    const { service, vedicRest } = await setup(null);

    await service.getEvents('u1', WINDOW);

    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].mode).toBe('western');
  });
});

describe('TransitNewsService — stale fallback when the partner fails', () => {
  /**
   * An explicit window so the cache key stays identical across the simulated
   * clock jump; the derived 14-day window would shift with the wall-clock date
   * and silently become a different key, testing nothing.
   */
  const PINNED_WINDOW = {
    from: '2026-09-14T00:00:00Z',
    to: '2026-09-28T00:00:00Z',
    timezone: 'Asia/Ho_Chi_Minh',
  };

  it('serves the previous day-old payload rather than failing the request', async () => {
    const getPanchangaEvents = jest
      .fn()
      .mockResolvedValueOnce([{ id: 'cached' }])
      .mockRejectedValue(new Error('core-vedic REST call timed out'));
    const { service } = await setup(makeUser(), { getPanchangaEvents });

    const fresh = await service.getEvents('u1', PINNED_WINDOW);
    expect(fresh.events).toEqual([{ id: 'cached' }]);

    // Expire the freshness window but stay inside the stale-retention window.
    jest.useFakeTimers();
    jest.setSystemTime(Date.now() + TRANSIT_NEWS_CACHE_TTL_MS + 1000);
    try {
      const stale = await service.getEvents('u1', PINNED_WINDOW);
      expect(stale.events).toEqual([{ id: 'cached' }]);
      expect(getPanchangaEvents).toHaveBeenCalledTimes(2);
    } finally {
      jest.useRealTimers();
    }
  });

  it('abandons an entry that has aged past the stale-retention window', async () => {
    const getPanchangaEvents = jest
      .fn()
      .mockResolvedValueOnce([{ id: 'cached' }])
      .mockRejectedValue(new Error('core-vedic REST call timed out'));
    const { service } = await setup(makeUser(), { getPanchangaEvents });

    await service.getEvents('u1', PINNED_WINDOW);

    jest.useFakeTimers();
    jest.setSystemTime(Date.now() + TRANSIT_NEWS_STALE_TTL_MS + 1000);
    try {
      await expect(
        service.getEvents('u1', PINNED_WINDOW),
      ).rejects.toMatchObject({ response: { code: 'AI-001' } });
    } finally {
      jest.useRealTimers();
    }
  });

  it('reports an uncovered partner failure as AI-001/503, not a bare 500', async () => {
    // The partner client throws a plain `VedicRestError`, which the global
    // filter would otherwise scrub to SRV-001/500 — telling the client "we
    // broke" when the truth is "the vedic engine is slow". AI-001 already
    // means exactly that and the mobile client already renders it.
    const { service } = await setup(makeUser(), {
      getPanchangaEvents: jest
        .fn()
        .mockRejectedValue(new Error('core-vedic REST call timed out')),
    });

    await expect(service.getEvents('u1')).rejects.toMatchObject({
      response: { code: 'AI-001' },
      status: 503,
    });
  });

  it('getLatest still answers when only ONE of the two partner calls has stale cover', async () => {
    const getPanchangaEvents = jest
      .fn()
      .mockResolvedValueOnce([{ id: 'cached' }])
      .mockRejectedValue(new Error('timed out'));
    const { service } = await setup(makeUser(), { getPanchangaEvents });

    // Both instants are the same local date in Asia/Ho_Chi_Minh (09:00 then
    // 15:00), so the derived window — and therefore the cache key — is stable
    // across the jump; only the entry's freshness expires.
    jest.useFakeTimers();
    try {
      jest.setSystemTime(new Date('2026-09-21T02:00:00Z'));
      await service.getLatest('u1');

      jest.setSystemTime(
        new Date('2026-09-21T02:00:00Z').getTime() +
          TRANSIT_NEWS_CACHE_TTL_MS +
          1000,
      );
      const res = await service.getLatest('u1');
      expect(res.events).toEqual([{ id: 'cached' }]);
      expect(res.aspects).toHaveLength(1);
    } finally {
      jest.useRealTimers();
    }
  });
});

describe('TransitNewsService.getEvents', () => {
  it('returns { events, asOf, empty } and forwards event filters', async () => {
    const { service, vedicRest } = await setup(makeUser());
    const res = await service.getEvents('u1', {
      planets: ['sun', 'moon'],
      excludePlanets: ['saturn'],
      eventTypes: ['sunrise'],
    });

    expect(res.empty).toBe(false);
    expect(res.events).toHaveLength(1);
    expect(typeof res.asOf).toBe('string');

    const arg = vedicRest.getPanchangaEvents.mock.calls[0][0];
    expect(arg.planets).toEqual(['sun', 'moon']);
    expect(arg.excludePlanets).toEqual(['saturn']);
    expect(arg.eventTypes).toEqual(['sunrise']);
    // aspects endpoint must NOT be called by the events-only read.
    expect(vedicRest.getPanchangaAspects).not.toHaveBeenCalled();
  });

  it('uses from/to/timezone overrides instead of the 14-day window', async () => {
    const { service, vedicRest } = await setup(makeUser());
    await service.getEvents('u1', {
      from: '2026-08-01T00:00:00Z',
      to: '2026-08-31T00:00:00Z',
      timezone: 'America/New_York',
    });

    const arg = vedicRest.getPanchangaEvents.mock.calls[0][0];
    expect(arg.from).toBe('2026-08-01T00:00:00Z');
    expect(arg.to).toBe('2026-08-31T00:00:00Z');
    expect(arg.timezone).toBe('America/New_York');
  });

  it("passes the partner's optional title through on each event", async () => {
    const { service } = await setup(makeUser(), {
      getPanchangaEvents: jest
        .fn()
        .mockResolvedValue([
          { id: 'e1', title: 'A changing rhythm around marriage' },
          { id: 'e2' },
        ]),
    });
    const res = await service.getEvents('u1');

    expect(res.events.map((event) => event.title)).toEqual([
      'A changing rhythm around marriage',
      undefined,
    ]);
  });

  it('empty events yield {empty:true}, no throw', async () => {
    const { service } = await setup(makeUser(), {
      getPanchangaEvents: jest.fn().mockResolvedValue([]),
    });
    const res = await service.getEvents('u1');
    expect(res.empty).toBe(true);
    expect(res.events).toEqual([]);
  });
});

describe('TransitNewsService.getAspects', () => {
  it('returns { aspects, asOf, empty } and forwards aspect filters', async () => {
    const { service, vedicRest } = await setup(makeUser());
    const res = await service.getAspects('u1', {
      aspectingPlanets: ['jupiter'],
      aspectedPlanets: ['saturn'],
      aspectTypes: ['Trine'],
    });

    expect(res.empty).toBe(false);
    expect(res.aspects).toHaveLength(1);
    expect(typeof res.asOf).toBe('string');

    const arg = vedicRest.getPanchangaAspects.mock.calls[0][0];
    expect(arg.aspectingPlanets).toEqual(['jupiter']);
    expect(arg.aspectedPlanets).toEqual(['saturn']);
    expect(arg.aspectTypes).toEqual(['Trine']);
    expect(vedicRest.getPanchangaEvents).not.toHaveBeenCalled();
  });

  it('empty aspects yield {empty:true}, no throw', async () => {
    const { service } = await setup(makeUser(), {
      getPanchangaAspects: jest.fn().mockResolvedValue([]),
    });
    const res = await service.getAspects('u1');
    expect(res.empty).toBe(true);
    expect(res.aspects).toEqual([]);
  });
});

describe('TransitNewsService — westernEquivalentAspectType derivation', () => {
  // Whole-sign Drishti: house N sits (N-1)*30 degrees away. The 8th house
  // lands on 210 degrees, labelled from the 150-degree quincunx family; a
  // house this build does not know falls back to UNKNOWN rather than guessing.
  const cases: Array<[number, string]> = [
    [1, 'CONJUNCTION'],
    [3, 'SEXTILE'],
    [11, 'SEXTILE'],
    [4, 'SQUARE'],
    [10, 'SQUARE'],
    [5, 'TRINE'],
    [9, 'TRINE'],
    [7, 'OPPOSITION'],
    [8, 'QUINCUNX'],
    [2, 'UNKNOWN'],
    [6, 'UNKNOWN'],
    [12, 'UNKNOWN'],
    [0, 'UNKNOWN'],
  ];

  it.each(cases)('aspectHouse %i -> %s', async (aspectHouse, expected) => {
    const { service } = await setup(makeUser(), {
      getPanchangaAspects: jest
        .fn()
        .mockResolvedValue([makeAspect({ aspectHouse })]),
    });

    const res = await service.getAspects('u1');
    expect(res.aspects[0].westernEquivalentAspectType).toBe(expected);
  });

  it('marks every aspect as PARASHARA_DRISHTI so the derived type is never mistaken for engine output', async () => {
    const { service } = await setup(makeUser());
    const res = await service.getAspects('u1');
    expect(res.aspects[0].aspectSource).toBe('PARASHARA_DRISHTI');
  });

  it('passes the partner fields through untouched alongside the derived ones', async () => {
    const { service } = await setup(makeUser());
    const res = await service.getAspects('u1');

    expect(res.aspects[0]).toEqual(
      expect.objectContaining({
        pairKey: 'Saturn:Venus:7th House',
        aspectType: '7th House',
        aspectHouse: 7,
        exactAtUtc: '2026-09-21T02:50:00.000Z',
        orb: 0.00005670961417081344,
        aspectedRetrograde: true,
        aspectingSign: 'Aries',
        aspectedSign: 'Libra',
      }),
    );
  });

  it('getLatest carries the derived fields too (home hero reads this one)', async () => {
    const { service } = await setup(makeUser(), {
      getPanchangaAspects: jest
        .fn()
        .mockResolvedValue([makeAspect({ aspectHouse: 5 })]),
    });

    const res = await service.getLatest('u1');
    expect(res.aspects[0].westernEquivalentAspectType).toBe('TRINE');
    expect(res.aspects[0].aspectSource).toBe('PARASHARA_DRISHTI');
  });
});
