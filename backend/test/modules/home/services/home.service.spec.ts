// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import { HomeService } from '@/modules/home/services/home.service';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { TransitNewsService } from '@/modules/home/services/transit-news.service';
import { UpcomingTransitsService } from '@/modules/home/services/upcoming-transits.service';
import { InterpretationDomain } from '@/modules/life-map/enums';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';

const chartResolver = { syncChart: jest.fn() };

function makeUser(overrides: Record<string, unknown> = {}) {
  return {
    id: 'u1',
    lifeMapHomeVisited: false,
    timezone: 'Asia/Ho_Chi_Minh',
    ...overrides,
  };
}

describe('HomeService.getHero', () => {
  let service: HomeService;
  let em: any;
  let lifeMap: any;
  let transitNews: any;
  let upcomingTransits: any;

  it('forwards the latest endpoint mode to the panchanga reader', async () => {
    await setup(makeUser());

    await service.getTransitNewsLatest('u1', 'vedic');

    expect(transitNews.getLatest).toHaveBeenCalledWith('u1', 'vedic');
  });

  it('delegates the upcoming transits read to the upcoming-transits reader', async () => {
    await setup(makeUser());

    const res = await service.getUpcomingTransits('u1');

    expect(upcomingTransits.getUpcoming).toHaveBeenCalledWith('u1', undefined);
    expect(res).toEqual({ cards: [], asOf: 't', empty: true });
  });

  it('forwards the explicit app language to the upcoming-transits reader', async () => {
    await setup(makeUser({ language: 'en' }));

    await service.getUpcomingTransits('u1', 'vi');

    expect(upcomingTransits.getUpcoming).toHaveBeenCalledWith('u1', 'vi');
  });

  async function setup(user: any, entitlementTier = 'free') {
    em = {
      findOne: jest.fn().mockResolvedValue(user),
      flush: jest.fn().mockResolvedValue(undefined),
      persist: jest.fn(),
      create: jest.fn((_c: any, data: any) => data),
    };
    lifeMap = {
      getOrGenerate: jest
        .fn()
        .mockResolvedValue({ id: 'i1', content: 'summary text' }),
    };
    transitNews = {
      getLatest: jest.fn().mockResolvedValue({
        events: [{ id: 'e1' }],
        aspects: [],
        asOf: 't',
        empty: false,
      }),
    };
    upcomingTransits = {
      getUpcoming: jest
        .fn()
        .mockResolvedValue({ cards: [], asOf: 't', empty: true }),
    };
    const entitlement = {
      getTier: jest.fn().mockResolvedValue(entitlementTier),
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        HomeService,
        { provide: CustomerChartResolverService, useValue: chartResolver },
        { provide: EntityManager, useValue: em },
        { provide: LifeMapService, useValue: lifeMap },
        { provide: TransitNewsService, useValue: transitNews },
        { provide: UpcomingTransitsService, useValue: upcomingTransits },
        { provide: ENTITLEMENT_READER, useValue: entitlement },
      ],
    }).compile();
    service = moduleRef.get(HomeService);
    return entitlement;
  }

  it('first visit returns summary and flips life_map_home_visited', async () => {
    const user = makeUser();
    await setup(user);

    const res = await service.getHero('u1');

    expect(res.hero).toBe('summary');
    expect(lifeMap.getOrGenerate).toHaveBeenCalledWith('u1', {
      domain: InterpretationDomain.SUMMARY,
      scope: 'day',
      date: expect.any(Date),
    });
    expect(user.lifeMapHomeVisited).toBe(true);
    expect(em.flush).toHaveBeenCalled();
  });

  it('second visit returns transit-news with panchanga data', async () => {
    const user = makeUser({ lifeMapHomeVisited: true });
    await setup(user);

    const res = await service.getHero('u1');

    expect(res.hero).toBe('transit-news');
    expect(transitNews.getLatest).toHaveBeenCalledWith('u1');
    expect(res.news).toBeDefined();
  });

  it('throws NotFoundException when the user is missing', async () => {
    await setup(null);
    await expect(service.getHero('u1')).rejects.toBeInstanceOf(
      NotFoundException,
    );
  });

  it('routes journal-mode users straight to transit-news, even on first visit (HIGH-15)', async () => {
    const user = makeUser({ accessMode: 'journal', lifeMapHomeVisited: false });
    await setup(user);

    const res = await service.getHero('u1');

    expect(res.hero).toBe('transit-news');
    expect(transitNews.getLatest).toHaveBeenCalledWith('u1');
    expect(lifeMap.getOrGenerate).not.toHaveBeenCalled();
    expect(user.lifeMapHomeVisited).toBe(false);
    expect(em.flush).not.toHaveBeenCalled();
  });
});

describe('HomeService.getTabs', () => {
  let service: HomeService;
  let em: any;
  let entitlement: any;

  async function setup(
    user: any,
    selectedInterest: string | null,
    tier: string,
  ) {
    em = {
      findOne: jest.fn((cls: any, where: any) => {
        if (cls?.name === 'User') return Promise.resolve(user);
        // UserOnboarding
        return Promise.resolve(selectedInterest ? { selectedInterest } : null);
      }),
    };
    entitlement = { getTier: jest.fn().mockResolvedValue(tier) };
    const lifeMap = { getOrGenerate: jest.fn() };
    const transitNews = { getLatest: jest.fn() };

    const moduleRef = await Test.createTestingModule({
      providers: [
        HomeService,
        { provide: CustomerChartResolverService, useValue: chartResolver },
        { provide: EntityManager, useValue: em },
        { provide: LifeMapService, useValue: lifeMap },
        { provide: TransitNewsService, useValue: transitNews },
        { provide: UpcomingTransitsService, useValue: {} },
        { provide: ENTITLEMENT_READER, useValue: entitlement },
      ],
    }).compile();
    service = moduleRef.get(HomeService);
  }

  it('Free tier locks all but summary + selected_interest (4 locked)', async () => {
    const user = makeUser();
    await setup(user, 'love', 'free');

    const tabs = await service.getTabs('u1');
    expect(tabs).toHaveLength(6);
    const locked = tabs.filter((t: any) => t.locked);
    expect(locked).toHaveLength(4);
    expect(tabs.find((t: any) => t.key === 'love')?.locked).toBe(false);
    expect(tabs.find((t: any) => t.key === 'summary')?.locked).toBe(false);
  });

  it('Free tier with no selected_interest locks exactly 5 (only summary open)', async () => {
    const user = makeUser();
    await setup(user, null, 'free');

    const tabs = await service.getTabs('u1');
    expect(tabs.filter((t: any) => t.locked)).toHaveLength(5);
    expect(tabs.find((t: any) => t.key === 'summary')?.locked).toBe(false);
  });

  it('Pro tier locks nothing', async () => {
    const user = makeUser();
    await setup(user, 'love', 'pro');

    const tabs = await service.getTabs('u1');
    expect(tabs).toHaveLength(6);
    expect(tabs.filter((t: any) => t.locked)).toHaveLength(0);
  });
});

describe('HomeService.getLifeMapChart', () => {
  let service: HomeService;
  let em: any;

  beforeEach(async () => {
    chartResolver.syncChart.mockReset();
    em = {
      findOne: jest.fn(),
    };
    const moduleRef = await Test.createTestingModule({
      providers: [
        HomeService,
        { provide: CustomerChartResolverService, useValue: chartResolver },
        { provide: EntityManager, useValue: em },
        { provide: LifeMapService, useValue: {} },
        { provide: TransitNewsService, useValue: {} },
        { provide: UpcomingTransitsService, useValue: {} },
        {
          provide: ENTITLEMENT_READER,
          useValue: { getTier: jest.fn() },
        },
      ],
    }).compile();
    service = moduleRef.get(HomeService);
  });

  it.each(['vi', 'en'])(
    'returns the persisted sync snapshot in the current user language (%s)',
    async (language) => {
      const content = {
        en: { insight: 'Core English', question: 'Why?' },
        vi: { insight: 'Core tiếng Việt', question: 'Vì sao?' },
      };
      const card = {
        id: 'ascendant:Leo',
        kind: 'ascendant',
        evidence: { house: 1, specialAspects: [] },
        content,
      };
      const chartResult = { mode: 'vedic', signatures: [card], houses: [] };
      chartResolver.syncChart.mockResolvedValue({
        customerId: 'cust-1',
        chartId: 'chart-1',
        chartResult,
      });
      em.findOne.mockResolvedValue({ language });
      await expect(service.syncLifeMapChart('u1')).resolves.toEqual({
        chartResult,
        signatures: [
          {
            id: card.id,
            kind: card.kind,
            evidence: card.evidence,
            ...content[language],
          },
        ],
      });
      expect(chartResolver.syncChart).toHaveBeenCalledWith('u1');
    },
  );

  it('does not return success when snapshot synchronization fails', async () => {
    const failure = new Error('Core unavailable');
    chartResolver.syncChart.mockRejectedValue(failure);
    await expect(service.syncLifeMapChart('u1')).rejects.toBe(failure);
    expect(em.findOne).not.toHaveBeenCalled();
  });

  it('returns the stored chart result without changing meaning strings', async () => {
    const chartResult = {
      mode: 'vedic',
      houses: [
        {
          house: 1,
          sanskrit: 'Tanu',
          meaning: 'Self',
          sign: 'Leo',
          houseLord: 'Sun',
          planets: [],
          aspectedBy: [],
        },
      ],
    };
    em.findOne.mockResolvedValue({ chartResult });

    await expect(service.getLifeMapChart('u1')).resolves.toEqual({
      chartResult,
      signatures: [],
    });
  });

  it('returns a null chart result when the user has no stored chart', async () => {
    em.findOne.mockResolvedValue(null);

    await expect(service.getLifeMapChart('u1')).resolves.toEqual({
      chartResult: null,
      signatures: [],
    });
  });

  it.each(['vi', 'en'])(
    'reads the saved signatures in the current user language (%s)',
    async (language) => {
      const signature = {
        id: 'relationship-pattern:7',
        kind: 'relationship_pattern',
        evidence: { house: 7, sign: 'Libra', planets: ['Rahu'], rulers: [] },
        content: {
          vi: {
            insight: 'Bạn có thể bị thu hút bởi người khác thường.',
            question: 'Vì sao tôi bị thu hút bởi người khác thường?',
          },
          en: {
            insight: 'You may be drawn to an unconventional partner.',
            question: 'Why might I be drawn to an unconventional partner?',
          },
        },
      };
      const chartResult = { mode: 'vedic', signatures: [signature] };
      em.findOne.mockImplementation((entity) =>
        Promise.resolve(
          entity.name === 'User' ? { language } : { chartResult },
        ),
      );

      await expect(service.getLifeMapChart('u1')).resolves.toEqual({
        chartResult,
        signatures: [
          {
            id: signature.id,
            kind: signature.kind,
            evidence: signature.evidence,
            ...signature.content[language],
          },
        ],
      });
    },
  );
});
