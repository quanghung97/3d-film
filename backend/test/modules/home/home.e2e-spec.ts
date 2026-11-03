// @ts-nocheck
import { jest } from '@jest/globals';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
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
import { seedAuthSession } from '../../support/auth-session.helper';

const STAMP = Date.now();

describe('Home (e2e, F10)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let grpcMock: { deepDive: jest.Mock };
  let identityMock: { getOrHeal: jest.Mock };
  let notifMock: { sendToUser: jest.Mock };
  let restMock: {
    createCompatibility: jest.Mock;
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
    await em.nativeDelete(UserOnboarding, { userId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it.each([
    '/api/v1/home',
    '/api/v1/transit-news/latest',
    '/api/v1/transit-news/events',
    '/api/v1/transit-news/aspects',
  ])('GET %s is retired', async (route) => {
    await request(app.getHttpServer())
      .get(route)
      .set('Authorization', `Bearer ${token}`)
      .expect(404);
  });

  it('GET /api/v1/home/upcoming-transits retains the empty state for an unlinked chart', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/home/upcoming-transits')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data).toEqual({
      cards: [],
      asOf: expect.any(String),
      empty: true,
    });
  });

  it('GET /api/v1/home/lifemap/chart returns the stored chart result', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/home/lifemap/chart')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data.chartResult.mode).toBe('vedic');
    expect(res.body.data.chartResult.houses[0].meaning).toBe('Self');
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
});
