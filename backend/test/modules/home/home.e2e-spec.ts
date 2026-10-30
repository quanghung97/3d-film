// @ts-nocheck
import { jest } from '@jest/globals';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { TokenService } from '../../../src/common/security/services/token.service';
import { User } from '../../../src/modules/users/entities/user.entity';
import { UserOnboarding } from '../../../src/modules/onboarding/entities/user-onboarding.entity';
import { BirthData } from '../../../src/modules/identity/entities/birth-data.entity';
import { VedicGrpcClient } from '../../../src/modules/vedic/services/vedic-grpc-client.service';
import { CustomerChartResolverService } from '../../../src/modules/identity/services/customer-chart-resolver.service';
import { NotificationService } from '../../../src/modules/notifications/services/notification.service';
import { VedicRestClient } from '../../../src/modules/vedic/services/vedic-rest-client.service';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '../../../src/common/security/entitlement-reader';
import { Interpretation } from '../../../src/modules/life-map/entities/interpretation.entity';
import { seedAuthSession } from '../../support/auth-session.helper';

const STAMP = Date.now();

async function* asyncGen(events: any[]) {
  for (const e of events) yield e;
  if (
    !events.some((event) => event.kind === 'done' || event.kind === 'error')
  ) {
    yield { kind: 'done', event: { sessionId: 'engine-e2e', tokenUsage: {} } };
  }
}

describe('Home (e2e, F10)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let grpcMock: { deepDive: jest.Mock };
  let identityMock: { getOrHeal: jest.Mock };
  let notifMock: { sendToUser: jest.Mock };
  let restMock: {
    createCompatibility: jest.Mock;
    getPanchangaEvents: jest.Mock;
    getPanchangaAspects: jest.Mock;
  };
  let entitlementMock: EntitlementReader;

  const seededUserIds: string[] = [];
  let token: string;

  async function createUser(em, suffix: string) {
    const user = em.create(
      User,
      {
        email: `e2e-home-${suffix}-${STAMP}@example.com`,
        language: 'en',
        timezone: 'Asia/Ho_Chi_Minh',
        accessMode: 'life_map',
        lifeMapHomeVisited: false,
        ahaConsumed: false,
        preferredInterpretationStyle: 'beginner_friendly',
        preferredInterpretationLength: 'brief',
      },
      { partial: true },
    );
    em.persist(user);
    await em.flush();
    seededUserIds.push(user.id);
    return user.id;
  }

  async function createOnboarding(
    em,
    userId: string,
    selectedInterest: string,
  ) {
    const onboarding = em.create(
      UserOnboarding,
      {
        userId,
        entryMode: 'life_map',
        selectedInterest,
        birthTimeKnown: true,
        tosAccepted: true,
        financeDisclaimerShown: true,
        completedAt: new Date(),
      },
      { partial: true },
    );
    em.persist(onboarding);
    await em.flush();
  }

  async function createBirthData(em, userId: string) {
    const birthData = em.create(
      BirthData,
      {
        ownerUserId: userId,
        chartResult: {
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
        },
      },
      { partial: true },
    );
    em.persist(birthData);
    await em.flush();
  }

  beforeAll(async () => {
    grpcMock = { deepDive: jest.fn() };
    identityMock = {
      getOrHeal: jest.fn(() =>
        Promise.resolve({ customerId: 'cust-e2e-1', chartId: 'chart-e2e-1' }),
      ),
    };
    notifMock = { sendToUser: jest.fn(() => Promise.resolve()) };
    restMock = {
      createCompatibility: jest.fn(() =>
        Promise.resolve({ compatibilityId: 'comp-e2e-1' }),
      ),
      getPanchangaEvents: jest.fn(() => Promise.resolve([])),
      getPanchangaAspects: jest.fn(() => Promise.resolve([])),
    };
    entitlementMock = {
      getTier: jest.fn(() => Promise.resolve('pro')),
      isPremium: jest.fn(() => Promise.resolve(true)),
      invalidate: jest.fn(() => Promise.resolve()),
    };

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(VedicGrpcClient)
      .useValue(grpcMock)
      .overrideProvider(CustomerChartResolverService)
      .useValue(identityMock)
      .overrideProvider(NotificationService)
      .useValue(notifMock)
      .overrideProvider(VedicRestClient)
      .useValue(restMock)
      .overrideProvider(ENTITLEMENT_READER)
      .useValue(entitlementMock)
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    const em = orm.em.fork();
    const userId = await createUser(em, 'main');
    await createOnboarding(em, userId, 'career');
    await createBirthData(em, userId);

    ({ token } = await seedAuthSession(app, em, {
      userId,
      email: `e2e-home-main-${STAMP}@example.com`,
      label: 'e2e-home',
    }));
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(BirthData, { ownerUserId: { $in: seededUserIds } });
    await em.nativeDelete(Interpretation, { userId: { $in: seededUserIds } });
    await em.nativeDelete(UserOnboarding, { userId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it('GET /api/v1/home first visit -> hero summary (generated), flips visited flag', async () => {
    grpcMock.deepDive.mockReturnValue(
      asyncGen([{ kind: 'text_delta', event: { content: 'home summary' } }]),
    );
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('pro'));

    const res = await request(app.getHttpServer())
      .get('/api/v1/home')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.hero).toBe('summary');
    expect(res.body.data.content).toBeTruthy();
    expect(res.body.data.content.content).toContain('home summary');
  });

  it('GET /api/v1/home second visit -> hero transit-news (not re-flipped)', async () => {
    restMock.getPanchangaEvents.mockReturnValue(
      Promise.resolve([{ id: 'evt-1', title: 'Mars enters Leo' }]),
    );
    restMock.getPanchangaAspects.mockReturnValue(Promise.resolve([]));

    const res = await request(app.getHttpServer())
      .get('/api/v1/home')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.hero).toBe('transit-news');
    expect(res.body.data.news).toBeTruthy();
    expect(res.body.data.news.events).toHaveLength(1);
  });

  it('GET /api/v1/home/lifemap/chart returns the stored chart result', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/home/lifemap/chart')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.chartResult.mode).toBe('vedic');
    expect(res.body.data.chartResult.houses[0].meaning).toBe('Self');
  });

  it('GET /api/v1/transit-news/latest (empty panchanga) -> 200, empty:true (not 5xx)', async () => {
    restMock.getPanchangaEvents.mockReturnValue(Promise.resolve([]));
    restMock.getPanchangaAspects.mockReturnValue(Promise.resolve([]));

    const res = await request(app.getHttpServer())
      .get('/api/v1/transit-news/latest')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.empty).toBe(true);
    expect(res.body.data.events).toHaveLength(0);
  });

  it('GET /api/v1/transit-news/latest (mocked panchanga) -> 200, events returned', async () => {
    restMock.getPanchangaEvents.mockReturnValue(
      Promise.resolve([{ id: 'evt-2', title: 'Venus retrograde' }]),
    );
    restMock.getPanchangaAspects.mockReturnValue(
      Promise.resolve([
        {
          pairKey: 'Saturn:Venus:7th House',
          aspectingPlanet: 'Saturn',
          aspectedPlanet: 'Venus',
          aspectType: '7th House',
          aspectHouse: 7,
          exactAtUtc: '2026-09-21T02:50:00.000Z',
          aspectingSign: 'Aries',
          aspectedSign: 'Libra',
        },
      ]),
    );

    const res = await request(app.getHttpServer())
      .get('/api/v1/transit-news/latest')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.empty).toBe(false);
    expect(res.body.data.events).toHaveLength(1);
    expect(res.body.data.aspects).toHaveLength(1);
    // The Western label is derived server-side so the client never maps
    // Drishti houses itself.
    expect(res.body.data.aspects[0].westernEquivalentAspectType).toBe(
      'OPPOSITION',
    );
    expect(res.body.data.aspects[0].aspectSource).toBe('PARASHARA_DRISHTI');
  });

  it('GET /api/v1/home/tabs (free) locks all but summary + selected_interest', async () => {
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('free'));
    const res = await request(app.getHttpServer())
      .get('/api/v1/home/tabs')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    const byKey = Object.fromEntries(
      res.body.data.map((t) => [t.key, t.locked]),
    );
    expect(byKey.summary).toBe(false);
    expect(byKey.career).toBe(false);
    expect(byKey.finance).toBe(true);
    expect(byKey.love).toBe(true);
  });

  it('GET /api/v1/home/tabs (pro) unlocks every tab', async () => {
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('pro'));
    const res = await request(app.getHttpServer())
      .get('/api/v1/home/tabs')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    res.body.data.forEach((t) => expect(t.locked).toBe(false));
  });

  it('GET /api/v1/transit-news/events -> 200, event-only shape, aspects NOT queried', async () => {
    restMock.getPanchangaEvents.mockReturnValue(
      Promise.resolve([{ id: 'evt-e', title: 'Mars enters Leo' }]),
    );
    restMock.getPanchangaAspects.mockReturnValue(Promise.resolve([]));
    restMock.getPanchangaEvents.mockClear();
    restMock.getPanchangaAspects.mockClear();

    const res = await request(app.getHttpServer())
      .get('/api/v1/transit-news/events')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.events).toHaveLength(1);
    expect(res.body.data.aspects).toBeUndefined();
    expect(typeof res.body.data.asOf).toBe('string');
    expect(res.body.data.empty).toBe(false);
    expect(restMock.getPanchangaEvents).toHaveBeenCalledTimes(1);
    expect(restMock.getPanchangaAspects).not.toHaveBeenCalled();
  });

  it('GET /api/v1/transit-news/events forwards comma-separated filters', async () => {
    restMock.getPanchangaEvents.mockReturnValue(Promise.resolve([]));
    restMock.getPanchangaEvents.mockClear();
    restMock.getPanchangaAspects.mockClear();

    await request(app.getHttpServer())
      .get('/api/v1/transit-news/events')
      .query({ planets: 'sun,moon', eventTypes: 'sunrise' })
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    const arg = restMock.getPanchangaEvents.mock.calls[0][0];
    expect(arg.planets).toEqual(['sun', 'moon']);
    expect(arg.eventTypes).toEqual(['sunrise']);
  });

  it('GET /api/v1/transit-news/events rejects an invalid `from` (400)', async () => {
    await request(app.getHttpServer())
      .get('/api/v1/transit-news/events')
      .query({ from: 'not-a-date' })
      .set('Authorization', `Bearer ${token}`)
      .expect(400);
  });

  it('GET /api/v1/transit-news/aspects -> 200, aspect-only shape, events NOT queried', async () => {
    restMock.getPanchangaAspects.mockReturnValue(
      Promise.resolve([
        {
          pairKey: 'Mars:Mercury:8th House',
          aspectingPlanet: 'Mars',
          aspectedPlanet: 'Mercury',
          aspectType: '8th House',
          aspectHouse: 8,
          exactAtUtc: '2026-09-21T02:50:00.000Z',
          aspectingSign: 'Aries',
          aspectedSign: 'Scorpio',
        },
      ]),
    );
    restMock.getPanchangaEvents.mockReturnValue(Promise.resolve([]));
    restMock.getPanchangaEvents.mockClear();
    restMock.getPanchangaAspects.mockClear();

    const res = await request(app.getHttpServer())
      .get('/api/v1/transit-news/aspects')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.aspects).toHaveLength(1);
    expect(res.body.data.events).toBeUndefined();
    expect(typeof res.body.data.asOf).toBe('string');
    expect(res.body.data.empty).toBe(false);
    // 8th-house Drishti has no Western major aspect; the 150-degree quincunx
    // family is the nearest real one, and Mars casts this routinely.
    expect(res.body.data.aspects[0].westernEquivalentAspectType).toBe(
      'QUINCUNX',
    );
    expect(restMock.getPanchangaAspects).toHaveBeenCalledTimes(1);
    expect(restMock.getPanchangaEvents).not.toHaveBeenCalled();
  });

  it('GET /api/v1/transit-news/aspects forwards aspect filters', async () => {
    restMock.getPanchangaAspects.mockReturnValue(Promise.resolve([]));
    restMock.getPanchangaEvents.mockClear();
    restMock.getPanchangaAspects.mockClear();

    await request(app.getHttpServer())
      .get('/api/v1/transit-news/aspects')
      .query({ aspectingPlanets: 'jupiter', aspectTypes: 'Trine' })
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    const arg = restMock.getPanchangaAspects.mock.calls[0][0];
    expect(arg.aspectingPlanets).toEqual(['jupiter']);
    expect(arg.aspectTypes).toEqual(['Trine']);
  });
});
