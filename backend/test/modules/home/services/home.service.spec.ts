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
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { User } from '@/modules/users/entities/user.entity';
import {
  VedicRestClient,
  VedicRestError,
} from '@/modules/vedic/services/vedic-rest-client.service';

const chartResolver = { syncChart: jest.fn() };
const vedic = { getChart: jest.fn() };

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
        { provide: VedicRestClient, useValue: vedic },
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
        { provide: VedicRestClient, useValue: vedic },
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
  let tx: any;

  beforeEach(async () => {
    chartResolver.syncChart.mockReset();
    vedic.getChart.mockReset();
    em = {
      findOne: jest.fn(),
      transactional: jest.fn((callback) => callback(tx)),
    };
    tx = {
      findOne: jest.fn((...args) => em.findOne(...args)),
      flush: jest.fn().mockResolvedValue(undefined),
    };
    const moduleRef = await Test.createTestingModule({
      providers: [
        HomeService,
        { provide: VedicRestClient, useValue: vedic },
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

  function givenSavedChart(birthData, language = 'en') {
    if (birthData)
      Object.assign(birthData, { birthTime: '10:30:00', timeVerified: true });
    em.findOne.mockImplementation(async (entity) =>
      entity === User ? { language, accessMode: 'life_map' } : birthData,
    );
  }

  it.each([
    ['journal', 'journal', { timeVerified: true }],
    ['unverified', 'life_map', { timeVerified: false }],
    ['missing birth time', 'life_map', { birthTime: undefined }],
  ])(
    'serves provisional chart facts without signatures for %s users',
    async (_label, accessMode, birthOverrides) => {
      const chartResult = {
        mode: 'western',
        houses: [{ house: 1, sign: 'Aries' }],
        signatures: [{ id: 'legacy-signature' }],
      };
      em.findOne.mockImplementation(async (entity) =>
        entity === User
          ? { language: 'vi', accessMode }
          : {
              chartId: 'legacy-midnight-chart',
              birthTime: '10:30:00',
              timeVerified: true,
              chartResult,
              chartResultLanguage: 'vi',
              chartResultExpiresAt: new Date(Date.now() + 86_400_000),
              ...birthOverrides,
            },
      );
      await expect(
        service.getLifeMapChart('u1', 'vi', 'western'),
      ).resolves.toEqual({
        chartResult: { ...chartResult, signatures: [] },
        signatures: [],
      });
      expect(chartResult.signatures).toHaveLength(1);
      expect(vedic.getChart).not.toHaveBeenCalled();
      expect(chartResolver.syncChart).not.toHaveBeenCalled();
      expect(em.transactional).not.toHaveBeenCalled();
    },
  );

  it('refreshes provisional chart data while removing Core signatures from the saved and returned projection', async () => {
    const birthData = {
      customerId: 'provisional-customer',
      chartId: 'provisional-chart',
      timeVerified: false,
      chartResult: { mode: 'western', signatures: [{ id: 'old-signature' }] },
      chartResultLanguage: 'en',
      chartResultExpiresAt: new Date(0),
    };
    em.findOne.mockImplementation(async (entity) =>
      entity === User ? { accessMode: 'journal', language: 'en' } : birthData,
    );
    const upstream = {
      ...periodChart('western', true),
      signatures: [{ id: 'core-signature' }],
    };
    vedic.getChart.mockResolvedValue({
      id: 'provisional-chart',
      result: upstream,
    });
    await expect(service.getLifeMapChart('u1')).resolves.toEqual({
      chartResult: { ...upstream, signatures: [] },
      signatures: [],
    });
    expect(vedic.getChart).toHaveBeenCalledWith('provisional-chart');
    expect(chartResolver.syncChart).not.toHaveBeenCalled();
    expect(birthData.chartResult).toEqual({ ...upstream, signatures: [] });
    expect(birthData.timeVerified).toBe(false);
    expect(birthData.birthTime).toBeUndefined();
    expect(upstream.signatures).toEqual([{ id: 'core-signature' }]);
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
      expect(chartResolver.syncChart).toHaveBeenCalledWith(
        'u1',
        undefined,
        undefined,
      );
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
    givenSavedChart({ chartResult });

    await expect(service.getLifeMapChart('u1')).resolves.toEqual({
      chartResult,
      signatures: [],
    });
  });

  it('returns a null chart result when the user has no stored chart', async () => {
    givenSavedChart(null);

    await expect(service.getLifeMapChart('u1')).resolves.toEqual({
      chartResult: null,
      signatures: [],
    });
    expect(vedic.getChart).not.toHaveBeenCalled();
  });

  const meaning = {
    en: '## Focus\nYour chart strengths.',
    vi: '## Trọng tâm\nThế mạnh lá số.',
  };
  function periodChart(mode, enriched = false, language = 'en') {
    const period = {
      planet: 'Sun',
      startDate: '2026-01-01',
      endDate: '2027-01-01',
      ...(enriched
        ? {
            meaning:
              language === 'both' ? meaning : { [language]: meaning[language] },
          }
        : {}),
    };
    return mode === 'western'
      ? {
          mode,
          period: {
            planetaryPeriods: {
              currentPeriod: period,
              majorPeriods: [{ ...period, subPeriods: [period] }],
            },
          },
        }
      : {
          mode,
          dasha: {
            vimshottariDasha: {
              currentDasha: period,
              mahadashas: [{ ...period, antardasas: [period] }],
            },
          },
        };
  }

  it.each(['vedic', 'western'])(
    'replaces a fresh %s meaning cache when the request language changes',
    async (mode) => {
      const birthData = {
        chartId: 'owned-chart',
        chartResult: periodChart(mode, true),
        chartResultExpiresAt: new Date(Date.now() + 86_400_000),
        chartResultLanguage: 'en',
      };
      givenSavedChart(birthData, 'en');
      vedic.getChart.mockResolvedValue({
        id: 'owned-chart',
        result: periodChart(mode, true, 'both'),
      });
      const result = await service.getLifeMapChart('u1', 'vi');
      const nav =
        mode === 'vedic'
          ? result.chartResult.dasha.vimshottariDasha
          : result.chartResult.period.planetaryPeriods;
      expect(
        (mode === 'vedic' ? nav.currentDasha : nav.currentPeriod).meaning,
      ).toEqual({ vi: meaning.vi });
      expect(birthData.chartResultLanguage).toBe('vi');
      await service.getLifeMapChart('u1', 'vi');
      expect(vedic.getChart).toHaveBeenCalledTimes(1);
      await service.getLifeMapChart('u1', 'en');
      expect(vedic.getChart).toHaveBeenCalledTimes(2);
      expect(birthData.chartResultLanguage).toBe('en');
      expect(JSON.stringify(birthData.chartResult)).not.toContain(meaning.vi);
    },
  );

  it('refreshes a legacy bilingual snapshot whose locale label is absent even before expiry', async () => {
    const birthData = {
      chartId: 'owned-chart',
      chartResult: periodChart('vedic', true),
      chartResultExpiresAt: new Date(Date.now() + 86_400_000),
    };
    givenSavedChart(birthData, 'vi');
    vedic.getChart.mockResolvedValue({
      id: 'owned-chart',
      result: periodChart('vedic', true, 'both'),
    });
    await service.getLifeMapChart('u1');
    expect(vedic.getChart).toHaveBeenCalledTimes(1);
    expect(
      birthData.chartResult.dasha.vimshottariDasha.mahadashas[0].antardasas[0]
        .meaning,
    ).toEqual({ vi: meaning.vi });
    expect(birthData.chartResultLanguage).toBe('vi');
  });

  it.each(['vedic', 'western'])(
    'saves Core period meanings and expiry then reuses the %s snapshot',
    async (mode) => {
      const chartResult = periodChart(mode);
      const enriched = periodChart(mode, true, 'vi');
      const birthData = { chartId: 'owned-chart', chartResult };
      givenSavedChart(birthData, 'vi');
      vedic.getChart.mockResolvedValue({
        id: 'owned-chart',
        result: periodChart(mode, true, 'both'),
      });

      await expect(service.getLifeMapChart('u1')).resolves.toEqual({
        chartResult: enriched,
        signatures: [],
      });

      expect(em.findOne).toHaveBeenCalledWith(
        BirthData,
        { ownerUserId: 'u1' },
        {
          fields: [
            'customerId',
            'chartId',
            'chartResult',
            'chartResultExpiresAt',
            'chartResultLanguage',
            'birthTime',
            'timeVerified',
          ],
        },
      );
      expect(vedic.getChart).toHaveBeenCalledTimes(1);
      expect(vedic.getChart).toHaveBeenCalledWith('owned-chart');
      expect(chartResult).toEqual(periodChart(mode));
      expect(chartResolver.syncChart).not.toHaveBeenCalled();
      expect(birthData.chartResult).toEqual(enriched);
      expect(birthData.chartResultExpiresAt.getTime() - Date.now()).toBeCloseTo(
        7 * 86_400_000,
        -3,
      );
      expect(tx.flush).toHaveBeenCalledTimes(1);
      await expect(service.getLifeMapChart('u1')).resolves.toMatchObject({
        chartResult: enriched,
      });
      expect(vedic.getChart).toHaveBeenCalledTimes(1);
    },
  );

  it.each(['vedic', 'western'])(
    'keeps an enriched %s snapshot without calling Core',
    async (mode) => {
      const chartResult = periodChart(mode, true);
      givenSavedChart({
        chartId: 'owned-chart',
        chartResult,
        chartResultExpiresAt: new Date(Date.now() + 86_400_000),
        chartResultLanguage: 'en',
      });

      await expect(service.getLifeMapChart('u1')).resolves.toEqual({
        chartResult,
        signatures: [],
      });
      expect(vedic.getChart).not.toHaveBeenCalled();
    },
  );

  it.each(
    ['vedic', 'western'].flatMap((mode) =>
      ['current', 'major', 'minor'].map((level) => [mode, level]),
    ),
  )(
    'refreshes a legacy %s snapshot when the %s period meaning is missing',
    async (mode, level) => {
      const chartResult = structuredClone(periodChart(mode, true));
      const navigation =
        mode === 'vedic'
          ? chartResult.dasha.vimshottariDasha
          : chartResult.period.planetaryPeriods;
      const major =
        mode === 'vedic'
          ? navigation.mahadashas[0]
          : navigation.majorPeriods[0];
      const current =
        mode === 'vedic' ? navigation.currentDasha : navigation.currentPeriod;
      const minor =
        mode === 'vedic' ? major.antardasas[0] : major.subPeriods[0];
      const period =
        level === 'current' ? current : level === 'major' ? major : minor;
      delete period.meaning;
      givenSavedChart({ chartId: 'owned-chart', chartResult });
      vedic.getChart.mockResolvedValue({
        id: 'owned-chart',
        result: periodChart(mode, true),
      });

      await service.getLifeMapChart('u1');
      expect(vedic.getChart).toHaveBeenCalledWith('owned-chart');
    },
  );

  it('reuses a fresh Core snapshot even when natal evidence cannot produce meaning', async () => {
    const chartResult = periodChart('vedic');
    givenSavedChart({
      chartId: 'owned-chart',
      chartResult,
      chartResultExpiresAt: new Date(Date.now() + 86_400_000),
      chartResultLanguage: 'en',
    });
    await expect(service.getLifeMapChart('u1')).resolves.toMatchObject({
      chartResult,
    });
    expect(vedic.getChart).not.toHaveBeenCalled();
  });

  it('keeps an old snapshot when no saved chart id is available', async () => {
    const chartResult = periodChart('vedic');
    givenSavedChart({ chartResult });

    await expect(service.getLifeMapChart('u1')).resolves.toEqual({
      chartResult,
      signatures: [],
    });
    expect(vedic.getChart).not.toHaveBeenCalled();
  });

  it('fetches and saves the chart when only the saved chart id exists', async () => {
    const birthData = { chartId: 'owned-chart' };
    const chartResult = periodChart('vedic', true);
    givenSavedChart(birthData);
    vedic.getChart.mockResolvedValue({
      id: 'owned-chart',
      result: chartResult,
    });

    await expect(service.getLifeMapChart('u1')).resolves.toEqual({
      chartResult,
      signatures: [],
    });
    expect(vedic.getChart).toHaveBeenCalledWith('owned-chart');
    expect(birthData).toMatchObject({
      chartResult,
      chartResultExpiresAt: expect.any(Date),
    });
    expect(tx.flush).toHaveBeenCalledTimes(1);
  });

  it.each([undefined, new Date(0)])(
    'refreshes an enriched snapshot with absent or expired timestamp (%s)',
    async (expiry) => {
      const birthData = {
        chartId: 'owned-chart',
        chartResult: periodChart('vedic', true),
        chartResultExpiresAt: expiry,
      };
      const fresh = { ...periodChart('vedic', true), refreshed: true };
      givenSavedChart(birthData);
      vedic.getChart.mockResolvedValue({ id: 'owned-chart', result: fresh });
      await expect(service.getLifeMapChart('u1')).resolves.toMatchObject({
        chartResult: fresh,
      });
      expect(birthData.chartResult).toEqual(fresh);
      expect(birthData.chartResultExpiresAt.getTime()).toBeGreaterThan(
        Date.now(),
      );
    },
  );

  it.each(['chartId', 'customerId'])(
    'rejects a late response when %s changed',
    async (field) => {
      const old = {
        customerId: 'customer-1',
        chartId: 'owned-chart',
        chartResult: periodChart('vedic'),
      };
      const newer = {
        ...old,
        [field]: 'changed',
        chartResult: { newer: true },
      };
      givenSavedChart(old);
      tx.findOne.mockResolvedValue(newer);
      vedic.getChart.mockResolvedValue({
        id: 'owned-chart',
        result: periodChart('vedic', true),
      });
      await expect(service.getLifeMapChart('u1')).rejects.toMatchObject({
        code: 'RES-002',
        status: 409,
      });
      expect(newer.chartResult).toEqual({ newer: true });
      expect(tx.flush).not.toHaveBeenCalled();
    },
  );

  it('keeps the fresh snapshot saved by another refresh of the same chart', async () => {
    const old = { chartId: 'owned-chart', chartResult: periodChart('vedic') };
    const newer = {
      chartId: 'owned-chart',
      chartResult: { ...periodChart('vedic', true), newer: true },
      chartResultExpiresAt: new Date(Date.now() + 86_400_000),
      chartResultLanguage: 'en',
    };
    givenSavedChart(old);
    tx.findOne.mockResolvedValue(newer);
    vedic.getChart.mockResolvedValue({
      id: 'owned-chart',
      result: periodChart('vedic', true),
    });
    await expect(service.getLifeMapChart('u1')).resolves.toMatchObject({
      chartResult: newer.chartResult,
    });
    expect(tx.flush).not.toHaveBeenCalled();
  });

  it('rejects a mismatching mode saved by another refresh before returning it', async () => {
    givenSavedChart({
      chartId: 'owned-chart',
      chartResult: periodChart('vedic'),
    });
    tx.findOne.mockResolvedValue({
      chartId: 'owned-chart',
      chartResult: periodChart('western', true),
      chartResultLanguage: 'en',
      chartResultExpiresAt: new Date(Date.now() + 86_400_000),
    });
    vedic.getChart.mockResolvedValue({
      id: 'owned-chart',
      result: periodChart('vedic', true),
    });
    await expect(
      service.getLifeMapChart('u1', 'en', 'vedic'),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
    expect(tx.flush).not.toHaveBeenCalled();
  });

  it('validates a legacy snapshot with no mode against Core before caching', async () => {
    const birthData = {
      chartId: 'owned-chart',
      chartResult: { signatures: [] },
      chartResultLanguage: 'en',
      chartResultExpiresAt: new Date(Date.now() + 86_400_000),
    };
    givenSavedChart(birthData);
    vedic.getChart.mockResolvedValue({
      id: 'owned-chart',
      result: periodChart('vedic', true),
    });
    await expect(
      service.getLifeMapChart('u1', 'en', 'vedic'),
    ).resolves.toMatchObject({ chartResult: { mode: 'vedic' } });
    expect(vedic.getChart).toHaveBeenCalledWith('owned-chart');
    expect(birthData.chartResult.mode).toBe('vedic');
  });

  it('does not recreate a birth data row deleted during the Core request', async () => {
    givenSavedChart({
      chartId: 'owned-chart',
      chartResult: periodChart('vedic'),
    });
    tx.findOne.mockResolvedValue(null);
    vedic.getChart.mockResolvedValue({
      id: 'owned-chart',
      result: periodChart('vedic', true),
    });
    await expect(service.getLifeMapChart('u1')).rejects.toMatchObject({
      code: 'RES-001',
      status: 404,
    });
    expect(tx.flush).not.toHaveBeenCalled();
  });

  it('preserves the stored chart and expiry on an unsuccessful refresh', async () => {
    const old = {
      chartId: 'owned-chart',
      chartResult: periodChart('vedic', true),
      chartResultExpiresAt: new Date(0),
    };
    givenSavedChart(old);
    vedic.getChart.mockRejectedValue(
      new VedicRestError('Core unavailable', 503),
    );
    await expect(service.getLifeMapChart('u1')).rejects.toMatchObject({
      code: 'AI-001',
      status: 503,
    });
    expect(old.chartResultExpiresAt).toEqual(new Date(0));
    expect(old.chartResult).toEqual(periodChart('vedic', true));
    expect(em.transactional).not.toHaveBeenCalled();
  });

  it('uses the existing chart synchronization error when Core cannot enrich a legacy snapshot', async () => {
    givenSavedChart({
      chartId: 'owned-chart',
      chartResult: periodChart('vedic'),
    });
    vedic.getChart.mockRejectedValue(
      new VedicRestError('Core unavailable', 503),
    );

    await expect(service.getLifeMapChart('u1')).rejects.toMatchObject({
      code: 'AI-001',
      status: 503,
    });
  });

  it('rejects an upstream chart response for a different saved chart', async () => {
    givenSavedChart({
      chartId: 'owned-chart',
      chartResult: periodChart('vedic'),
    });
    vedic.getChart.mockResolvedValue({
      id: 'different-chart',
      result: periodChart('vedic', true),
    });

    await expect(service.getLifeMapChart('u1')).rejects.toMatchObject({
      code: 'AI-001',
      status: 503,
    });
  });

  it('propagates unexpected chart read errors', async () => {
    const failure = new Error('Unexpected failure');
    givenSavedChart({
      chartId: 'owned-chart',
      chartResult: periodChart('vedic'),
    });
    vedic.getChart.mockRejectedValue(failure);

    await expect(service.getLifeMapChart('u1')).rejects.toBe(failure);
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
      givenSavedChart({ chartResult }, language);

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
