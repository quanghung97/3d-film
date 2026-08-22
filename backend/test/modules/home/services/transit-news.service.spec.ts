// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { TransitNewsService } from '@/modules/home/services/transit-news.service';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';

function makeUser(overrides: Record<string, unknown> = {}) {
  return { id: 'u1', timezone: 'Asia/Ho_Chi_Minh', ...overrides };
}

async function setup(user: any, vedicRestOverrides: Record<string, any> = {}) {
  const em: any = {
    findOne: jest.fn().mockResolvedValue(user),
  };
  const vedicRest = {
    getPanchangaEvents: jest.fn().mockResolvedValue([{ id: 'e1' }]),
    getPanchangaAspects: jest.fn().mockResolvedValue([{ id: 'a1' }]),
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

  it('falls back to UTC when the user has no timezone', async () => {
    const { service, vedicRest } = await setup(makeUser({ timezone: null }));
    await service.getLatest('u1');
    expect(vedicRest.getPanchangaEvents.mock.calls[0][0].timezone).toBe('UTC');
  });
});
