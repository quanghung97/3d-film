// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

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
    ],
  }).compile();
  return { service: moduleRef.get(TransitNewsService), em, vedicRest };
}

describe('TransitNewsService.getLatest', () => {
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

  it('builds a 14-day window [today-7d, today+7d] in the user timezone', async () => {
    const { service, vedicRest } = await setup(makeUser());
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

  it('asks the partner for only the rows the hero renders, rather than a '
    + 'fortnight it discards', async () => {
    const { service, vedicRest } = await setup(makeUser());
    await service.getLatest('u1');

    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].limit).toBe(3);
    expect(vedicRest.getPanchangaAspects.mock.calls[0][0].limit).toBe(3);
  });

  it('leaves the filterable reads on their own limit, which the hero cap '
    + 'must not narrow', async () => {
    const { service, vedicRest } = await setup(makeUser());
    await service.getEvents('u1');
    await service.getAspects('u1', { limit: 50 });

    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].limit).toBe(100);
    expect(vedicRest.getPanchangaAspects.mock.calls[0][0].limit).toBe(50);
  });

  it('falls back to UTC when the user has no timezone', async () => {
    const { service, vedicRest } = await setup(makeUser({ timezone: null }));
    await service.getLatest('u1');
    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].timezone).toBe('UTC');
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
