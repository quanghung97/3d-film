// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { EntityManager } from '@mikro-orm/postgresql';
import { getLoggerToken } from 'nestjs-pino';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { HomeController } from '@/modules/home/controllers/home.controller';
import { HomeService } from '@/modules/home/services/home.service';
import { UpcomingTransitsService } from '@/modules/home/services/upcoming-transits.service';
import { UpcomingTransitCacheService } from '@/modules/home/services/upcoming-transit-cache.service';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';

describe('Home upcoming-transits language HTTP contract', () => {
  let app;
  let user;
  let birthData;
  let em;
  const upcomingTransits = jest.fn();
  const syncChart = jest.fn();
  const getChart = jest.fn();
  const readSkyEphemeris = jest.fn();

  beforeAll(async () => {
    em = {
      findOne: jest.fn((entity) =>
        Promise.resolve(entity === BirthData ? birthData : user),
      ),
      flush: jest.fn().mockResolvedValue(undefined),
      transactional: jest.fn((callback) => callback(em)),
    };
    const moduleRef = await Test.createTestingModule({
      controllers: [HomeController],
      providers: [
        HomeService,
        { provide: VedicRestClient, useValue: { getChart, readSkyEphemeris } },
        { provide: CustomerChartResolverService, useValue: { syncChart } },
        UpcomingTransitsService,
        {
          provide: UpcomingTransitCacheService,
          useValue: {
            getOrFetch: (_owner, _revision, _request, fetch) => fetch(),
          },
        },
        {
          provide: EntityManager,
          useValue: em,
        },
        { provide: VedicGrpcClient, useValue: { upcomingTransits } },
        {
          provide: getLoggerToken(UpcomingTransitsService.name),
          useValue: { warn: jest.fn(), error: jest.fn() },
        },
        {
          provide: ConfigService,
          useValue: new ConfigService({
            API_PREFIX: '/api/v1',
            NODE_ENV: 'test',
          }),
        },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({
        canActivate: (context) => {
          context.switchToHttp().getRequest().user = {
            userId: 'u1',
            language: 'en',
          };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
  });

  beforeEach(() => {
    user = { id: 'u1', language: 'en', accessMode: 'life_map' };
    birthData = {
      customerId: 'cust-1',
      chartId: 'chart-1',
      birthTime: '10:30:00',
      timeVerified: true,
    };
    getChart.mockReset();
    readSkyEphemeris.mockReset();
    syncChart.mockReset();
    upcomingTransits.mockReset().mockResolvedValue({
      cards: [],
      nextCursor: '',
      asOfUtc: '2026-10-04T00:00:00.000Z',
    });
  });

  afterAll(async () => {
    await app.close();
  });

  it('uses the chosen UTC instant and shares topic and milestone data with Home', async () => {
    const asOf = '2008-06-03T10:15:00.123Z';
    const atUtcMs = Date.parse(asOf);
    const sky = { utcMs: atUtcMs, bodies: [] };
    const scene = { bodyIds: ['Mars'], eventAtUtc: asOf, fromSign: 'Cancer', toSign: 'Leo' };
    const topics = [
      { topicId: 'second', label: 'Công việc', title: 'Một ngày mới', narrative: '**Story**', chatQuestion: '' },
      { topicId: 'first', label: 'Bạn bè', title: 'Một cuộc hẹn', narrative: 'Story tiếp theo', chatQuestion: '' },
    ];
    const milestones = {
      entryAtUtc: '2008-06-01T02:30:00.000Z',
      exactAtUtc: '',
      exitAtUtc: '2008-06-08T12:45:00.000Z',
      earlierMilestoneMissing: false,
    };
    const card = {
      id: 'rework',
      masterTitle: 'Sao Hỏa',
      eventType: 'Ingress',
      house: 5,
      topics,
      sortAtUtc: milestones.entryAtUtc,
      timing: 'ongoing',
      scene,
    };
    const why = { transit: [{ planet: 'Mars', sign: 'Leo', house: 5 }] };
    upcomingTransits.mockResolvedValue({
      cards: [
        { ...card, milestones, why },
        { id: 'flat', title: 'Legacy story', topics: [], milestones, why },
      ],
      asOfUtc: asOf,
    });
    readSkyEphemeris.mockResolvedValue({ frame: 'geocentric-ecliptic', zodiac: 'lahiri', samples: [sky] });

    const response = await request(app.getHttpServer())
      .get('/api/v1/home/upcoming-transits')
      .query({ atUtcMs, language: 'vi' }).expect(200);
    expect(response.body).toEqual({
      asOf,
      cards: [{ ...card, milestones: { ...milestones, exactAtUtc: null } }],
      empty: false,
      sky,
    });
    expect(upcomingTransits).toHaveBeenCalledWith(expect.objectContaining({
      customerId: 'cust-1', chartId: 'chart-1', horizonDays: 30, lookbackDays: 14,
      asOfUtc: asOf, language: 'vi',
    }));
    expect(readSkyEphemeris).toHaveBeenCalledWith({ atUtcMs, includeTimeline: false });

    const home = await request(app.getHttpServer())
      .get('/api/v1/home/upcoming-transits')
      .query({ language: 'vi' })
      .expect(200);
    const filmCard = response.body.cards[0];
    expect(home.body.cards).toEqual([
      expect.objectContaining({
        id: filmCard.id,
        masterTitle: filmCard.masterTitle,
        sortAtUtc: filmCard.sortAtUtc,
        timing: filmCard.timing,
        milestones: filmCard.milestones,
        topics: filmCard.topics,
      }),
      expect.objectContaining({ id: 'flat', title: 'Legacy story', topics: [] }),
    ]);
    expect(home.body).not.toHaveProperty('sky');
    expect(upcomingTransits.mock.lastCall[0]).not.toHaveProperty('asOfUtc');
    expect(readSkyEphemeris).toHaveBeenCalledTimes(1);
  });

  it('returns an exact sky and an empty deck when the account has no chart', async () => {
    birthData = null;
    const atUtcMs = Date.parse('2018-01-02T00:00:00.000Z');
    const sky = { utcMs: atUtcMs, bodies: [] };
    readSkyEphemeris.mockResolvedValue({ frame: 'geocentric-ecliptic', zodiac: 'lahiri', samples: [sky] });

    const response = await request(app.getHttpServer())
      .get('/api/v1/home/upcoming-transits').query({ atUtcMs }).expect(200);
    expect(response.body).toEqual({ asOf: new Date(atUtcMs).toISOString(), cards: [], empty: true, sky });
    expect(upcomingTransits).not.toHaveBeenCalled();
  });

  it.each(['', '123.5', '2020-09-01', String(Date.UTC(1800, 0, 1)), String(Date.UTC(2400, 0, 1))])(
    'rejects invalid Film time %s before calling Core', async (atUtcMs) => {
      await request(app.getHttpServer())
        .get('/api/v1/home/upcoming-transits').query({ atUtcMs }).expect(400);
      expect(upcomingTransits).not.toHaveBeenCalled();
      expect(readSkyEphemeris).not.toHaveBeenCalled();
    },
  );

  it('returns a retryable error when Core responds with a different anchor', async () => {
    const atUtcMs = Date.parse('2018-01-02T00:00:00.000Z');
    readSkyEphemeris.mockResolvedValue({
      frame: 'geocentric-ecliptic', zodiac: 'lahiri', samples: [{ utcMs: atUtcMs, bodies: [] }],
    });
    await request(app.getHttpServer())
      .get('/api/v1/home/upcoming-transits').query({ atUtcMs }).expect(503);
  });

  it.each(['vedic', 'western'])(
    'uses body language for a %s chart despite conflicting headers and replaces the saved projection',
    async (mode) => {
      const period = {
        planet: 'Sun',
        meaning: { en: '**English**', vi: '**Tiếng Việt**' },
      };
      getChart.mockResolvedValue({
        id: 'chart-1',
        result: {
          mode,
          ...(mode === 'vedic'
            ? {
                dasha: {
                  vimshottariDasha: {
                    currentDasha: period,
                    mahadashas: [{ ...period, antardasas: [period] }],
                  },
                },
              }
            : {
                period: {
                  planetaryPeriods: {
                    currentPeriod: period,
                    majorPeriods: [{ ...period, subPeriods: [period] }],
                  },
                },
              }),
        },
      });
      for (const [language, expected, calls] of [
        ['vi', 'vi', 1],
        ['vi', 'vi', 1],
        ['en', 'en', 2],
        ['en', 'en', 2],
        ['vi', 'vi', 3],
      ]) {
        const response = await request(app.getHttpServer())
          .post('/api/v1/home/lifemap/chart')
          .set('Accept-Language', language === 'vi' ? 'en' : 'vi')
          .send({ language, mode })
          .expect(200);
        expect(
          (mode === 'vedic'
            ? response.body.chartResult.dasha.vimshottariDasha.currentDasha
            : response.body.chartResult.period.planetaryPeriods.currentPeriod
          ).meaning,
        ).toEqual({ [expected]: period.meaning[expected] });
        expect(getChart).toHaveBeenCalledTimes(calls);
        expect(birthData.chartResultLanguage).toBe(expected);
      }
      expect(user.language).toBe('en');
    },
  );

  it('syncs the signed-in user chart using body language and mode', async () => {
    const signature = {
      id: 'ascendant:Leo',
      kind: 'ascendant',
      evidence: { house: 1 },
      content: {
        en: { insight: 'Core text', question: 'Why?' },
        vi: { insight: 'Nội dung Core', question: 'Vì sao?' },
      },
    };
    const chartResult = { mode: 'vedic', signatures: [signature] };
    syncChart.mockResolvedValue({
      customerId: 'cust-1',
      chartId: 'chart-1',
      chartResult,
    });
    const response = await request(app.getHttpServer())
      .post('/api/v1/home/lifemap/chart/sync')
      .set('Accept-Language', 'en')
      .send({ language: 'vi', mode: 'vedic' })
      .expect(200);
    expect(syncChart).toHaveBeenCalledWith('u1', 'vi', 'vedic');
    expect(response.body).toEqual({
      chartResult,
      signatures: [
        {
          id: signature.id,
          kind: signature.kind,
          evidence: signature.evidence,
          ...signature.content.vi,
        },
      ],
    });
  });

  it('keeps bodyless sync compatible with saved account language', async () => {
    syncChart.mockResolvedValue({ chartResult: { mode: 'vedic' } });
    await request(app.getHttpServer())
      .post('/api/v1/home/lifemap/chart/sync')
      .expect(200);
    expect(syncChart).toHaveBeenCalledWith('u1', undefined, undefined);
  });

  it('keeps legacy GET on account language despite a conflicting header', async () => {
    user.language = 'vi';
    getChart.mockResolvedValue({ id: 'chart-1', result: { mode: 'vedic' } });
    await request(app.getHttpServer())
      .get('/api/v1/home/lifemap/chart')
      .set('Accept-Language', 'en')
      .expect(200);
    expect(birthData.chartResultLanguage).toBe('vi');
  });

  it.each(['/api/v1/home/lifemap/chart', '/api/v1/home/lifemap/chart/sync'])(
    'rejects invalid body language, mode, and client ownership fields on %s',
    async (route) => {
      for (const body of [
        { language: 'sv' },
        { language: ['vi', 'en'] },
        { mode: 'unknown' },
        { userId: 'another-user' },
      ]) {
        await request(app.getHttpServer()).post(route).send(body).expect(400);
      }
      expect(getChart).not.toHaveBeenCalled();
      expect(syncChart).not.toHaveBeenCalled();
    },
  );

  it('rejects a mode mismatch on a fresh database hit without calling Core', async () => {
    birthData.chartResult = { mode: 'vedic' };
    birthData.chartResultLanguage = 'en';
    birthData.chartResultExpiresAt = new Date(Date.now() + 86_400_000);
    await request(app.getHttpServer())
      .post('/api/v1/home/lifemap/chart')
      .send({ language: 'en', mode: 'western' })
      .expect(400);
    expect(getChart).not.toHaveBeenCalled();
    expect(birthData.chartResult.mode).toBe('vedic');
  });

  it('rejects a fetched mode mismatch before saving a missing snapshot', async () => {
    getChart.mockResolvedValue({ id: 'chart-1', result: { mode: 'vedic' } });
    await request(app.getHttpServer())
      .post('/api/v1/home/lifemap/chart')
      .send({ mode: 'western' })
      .expect(400);
    expect(birthData.chartResult).toBeUndefined();
    expect(birthData.chartResultExpiresAt).toBeUndefined();
  });

  it.each([
    [{ language: 'vi' }, 'en', 'vi'],
    [{ language: 'en' }, 'vi', 'en'],
    [{}, 'vi', 'vi'],
    [{ language: 'fr' }, 'en', 'fr'],
    [{}, 'fr', 'fr'],
    [{}, 'sv', 'en'],
    [{}, undefined, 'en'],
  ])(
    'resolves query %j over profile %s to %s',
    async (query, profile, expected) => {
      user.language = profile;

      const res = await request(app.getHttpServer())
        .get('/api/v1/home/upcoming-transits')
        .query(query)
        .expect(200);

      expect(upcomingTransits).toHaveBeenCalledWith(
        expect.objectContaining({ language: expected }),
      );
      expect(res.body).toEqual({
        cards: [],
        asOf: '2026-10-04T00:00:00.000Z',
        empty: true,
      });
    },
  );

  it.each([
    { language: 'sv' },
    { language: '' },
    { language: 'VI' },
    { language: ['en', 'vi'] },
    { unexpected: 'vi' },
  ])(
    'rejects invalid whole-query input %j before the partner call',
    async (query) => {
      await request(app.getHttpServer())
        .get('/api/v1/home/upcoming-transits')
        .query(query)
        .expect(400);

      expect(upcomingTransits).not.toHaveBeenCalled();
    },
  );
});
