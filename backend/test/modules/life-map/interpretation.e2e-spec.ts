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
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { UserOnboarding } from '../../../src/modules/onboarding/entities/user-onboarding.entity';
import { VedicGrpcClient } from '../../../src/modules/vedic/services/vedic-grpc-client.service';
import { CustomerChartResolverService } from '../../../src/modules/identity/services/customer-chart-resolver.service';
import { NotificationService } from '../../../src/modules/notifications/services/notification.service';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '../../../src/common/security/entitlement-reader';
import { Interpretation } from '../../../src/modules/life-map/entities/interpretation.entity';
import { AhaMoment } from '../../../src/modules/life-map/entities/aha-moment.entity';
import { seedAuthSession } from '../../support/auth-session.helper';

const STAMP = Date.now();

async function* asyncGen(events: any[], complete = true) {
  for (const e of events) yield e;
  if (
    complete &&
    !events.some((event) => event.kind === 'done' || event.kind === 'error')
  ) {
    yield { kind: 'done', event: { sessionId: 'engine-e2e', tokenUsage: {} } };
  }
}

describe('Life Map — interpretations (e2e, F05)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let grpcMock: { deepDive: jest.Mock };
  let identityMock: { getOrHeal: jest.Mock };
  let notifMock: { sendToUser: jest.Mock };
  let entitlementMock: EntitlementReader;

  const seededUserIds: string[] = [];
  const tokens: Record<string, string> = {};

  async function createUser(em, suffix: string, accessMode: string) {
    const user = em.create(
      User,
      {
        email: `e2e-lifemap-${suffix}-${STAMP}@example.com`,
        language: 'en',
        timezone: 'Asia/Ho_Chi_Minh',
        accessMode,
        lifeMapHomeVisited: false,
        ahaConsumed: false,
        preferredInterpretationStyle: 'beginner_friendly',
        preferredInterpretationLength: 'brief',
      },
      { partial: true },
    );
    em.persist(user);
    await em.flush();
    if (accessMode === 'life_map') {
      em.persist(
        em.create(
          BirthData,
          {
            ownerUserId: user.id,
            birthTime: '10:30:00',
            timeVerified: true,
            chartId: 'chart-e2e-1',
            customerId: 'cust-e2e-1',
          },
          { partial: true },
        ),
      );
      await em.flush();
    }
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

  beforeAll(async () => {
    grpcMock = { deepDive: jest.fn() };
    identityMock = {
      getOrHeal: jest.fn(() =>
        Promise.resolve({ customerId: 'cust-e2e-1', chartId: 'chart-e2e-1' }),
      ),
    };
    notifMock = { sendToUser: jest.fn(() => Promise.resolve()) };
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
      .overrideProvider(ENTITLEMENT_READER)
      .useValue(entitlementMock)
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    const em = orm.em.fork();
    const lifeMapUserId = await createUser(em, 'main', 'life_map');
    const journalUserId = await createUser(em, 'journal', 'journal');
    const freeUserId = await createUser(em, 'free', 'life_map');
    await createOnboarding(em, freeUserId, 'career');

    // Each caller needs its own live auth_sessions row: enforcement
    // matches the token's `sid` against one, so an absent session 401s.
    const make = async (id: string, email: string) =>
      (
        await seedAuthSession(app, orm.em.fork(), {
          userId: id,
          email: email,
          label: 'e2e-lifemap',
        })
      ).token;
    tokens.main = await make(
      lifeMapUserId,
      `e2e-lifemap-main-${STAMP}@example.com`,
    );
    tokens.journal = await make(
      journalUserId,
      `e2e-lifemap-journal-${STAMP}@example.com`,
    );
    tokens.free = await make(
      freeUserId,
      `e2e-lifemap-free-${STAMP}@example.com`,
    );
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(Interpretation, { userId: { $in: seededUserIds } });
    await em.nativeDelete(AhaMoment, { userId: { $in: seededUserIds } });
    await em.nativeDelete(BirthData, { ownerUserId: { $in: seededUserIds } });
    await em.nativeDelete(UserOnboarding, { userId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it('GET /api/v1/interpretations (pro, health) generates + caches (happy)', async () => {
    grpcMock.deepDive.mockReturnValue(
      asyncGen([{ kind: 'text_delta', event: { content: 'health reading' } }]),
    );
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('pro'));

    const res = await request(app.getHttpServer())
      .get(
        '/api/v1/interpretations?domain=health&scope=week&date=2026-08-22&personaId=digital-soulmate',
      )
      .set('Authorization', `Bearer ${tokens.main}`)
      .expect(200);

    expect(res.body.data.domain).toBe('health');
    expect(res.body.data.content).toContain('health reading');
    expect(grpcMock.deepDive.mock.calls.at(-1)[0].personaId).toBe(
      'beginner-friendly',
    );

    // Second call with the same (user,domain,scope,date,style,length) hits the
    // cache — same content, no regeneration.
    const cached = await request(app.getHttpServer())
      .get(
        '/api/v1/interpretations?domain=health&scope=week&date=2026-08-22&personaId=digital-soulmate',
      )
      .set('Authorization', `Bearer ${tokens.main}`)
      .expect(200);
    expect(cached.body.data.content).toBe(res.body.data.content);
  });

  it('returns an SSE error on generation failure and repairs a poisoned cache with beginner-friendly on retry', async () => {
    const preference = await request(app.getHttpServer())
      .patch('/api/v1/users/me/interpretation-preferences')
      .set('Authorization', `Bearer ${tokens.main}`)
      .send({ reading_voice: 'poetic_storyteller' })
      .expect(200);
    expect(preference.body.data.reading_voice).toBe('poetic_storyteller');
    const path =
      '/api/v1/interpretations/stream?domain=career&personaId=poetic-storyteller';
    grpcMock.deepDive.mockReturnValue(
      asyncGen(
        [{ kind: 'error', event: { code: 'MODEL_FAILED', message: 'failed' } }],
        false,
      ),
    );
    const failed = await request(app.getHttpServer())
      .get(path)
      .set('Authorization', `Bearer ${tokens.main}`)
      .expect(200);
    expect(failed.text).toContain('"kind":"error"');
    expect(failed.text).not.toContain('"kind":"done"');
    const em = orm.em.fork();
    const key = {
      userId: seededUserIds[0],
      domain: 'career',
      timeScope: 'all_time',
      mode: 'vedic',
      interpretationStyle: 'poetic_storyteller',
      interpretationLength: 'brief',
      personaId: 'poetic-storyteller',
      language: 'en',
    };
    expect(await em.count(Interpretation, key)).toBe(0);
    const poisoned = em.create(
      Interpretation,
      {
        ...key,
        content: '',
        scopeDate: new Date(new Date().toISOString().slice(0, 10)),
        generatedAt: new Date(),
        sourceCycle: null,
      },
      { partial: true },
    );
    em.persist(poisoned);
    await em.flush();
    grpcMock.deepDive.mockReturnValue(
      asyncGen([
        { kind: 'text_delta', event: { content: 'Recovered career reading' } },
      ]),
    );
    const repaired = await request(app.getHttpServer())
      .get(path)
      .set('Authorization', `Bearer ${tokens.main}`)
      .expect(200);
    expect(repaired.text).toContain('"kind":"done"');
    expect(repaired.text).toContain('Recovered career reading');
    const cached = await orm.em
      .fork()
      .findOneOrFail(Interpretation, { id: poisoned.id });
    expect(cached.id).toBe(poisoned.id);
    expect(cached.content).toBe('Recovered career reading');
    expect(cached.personaId).toBe(key.personaId);
    expect(grpcMock.deepDive.mock.calls.at(-1)[0].personaId).toBe(
      'beginner-friendly',
    );
    await request(app.getHttpServer())
      .patch('/api/v1/users/me/interpretation-preferences')
      .set('Authorization', `Bearer ${tokens.main}`)
      .send({ reading_voice: 'beginner_friendly' })
      .expect(200);
  });

  it.each(['summary', 'health', 'career', 'finance', 'love', 'spiritual'])(
    'unscoped %s REST/SSE reuses original encrypted content across settings and age',
    async (domain) => {
      entitlementMock.getTier.mockImplementation(() => Promise.resolve('pro'));
      const em = orm.em.fork();
      const userId = await createUser(em, `cache-${domain}`, 'life_map');
      const { token } = await seedAuthSession(app, orm.em.fork(), {
        userId,
        email: `e2e-lifemap-cache-${domain}-${STAMP}@example.com`,
        label: 'e2e-lifemap',
      });
      const originalAt = new Date(Date.now() - 366 * 24 * 60 * 60 * 1000);
      const old = em.create(
        Interpretation,
        {
          userId,
          domain,
          timeScope: 'all_time',
          scopeDate: new Date(originalAt.toISOString().slice(0, 10)),
          generatedAt: originalAt,
          mode: 'vedic',
          interpretationStyle: 'beginner_friendly',
          interpretationLength: 'brief',
          personaId: 'digital-soulmate',
          language: 'en',
          content: `retained original ${domain} reading`,
          sourceCycle: null,
        },
        { partial: true },
      );
      em.persist(old);
      await em.flush();
      const oldId = old.id;
      const callsBefore = grpcMock.deepDive.mock.calls.length;
      const response = await request(app.getHttpServer())
        .get(
          `/api/v1/interpretations?domain=${domain}&personaId=digital-soulmate`,
        )
        .set('Authorization', `Bearer ${token}`)
        .expect(200);
      expect(response.body.data).toMatchObject({
        domain,
        timeScope: 'all_time',
        scopeDate: originalAt.toISOString().slice(0, 10),
        generatedAt: originalAt.toISOString(),
        content: `retained original ${domain} reading`,
        mode: 'vedic',
        interpretationStyle: 'beginner_friendly',
        interpretationLength: 'brief',
      });

      await request(app.getHttpServer())
        .patch('/api/v1/users/me/interpretation-preferences')
        .set('Authorization', `Bearer ${token}`)
        .send({
          reading_voice: 'warm_friend',
          reading_depth: 'deep',
        })
        .expect(200);

      const stream = await request(app.getHttpServer())
        .get(
          `/api/v1/interpretations/stream?domain=${domain}&personaId=warm-friend&mode=western&language=vi`,
        )
        .set('Authorization', `Bearer ${token}`)
        .expect(200);
      expect(stream.text).toContain('"kind":"done"');
      expect(stream.text).toContain('"timeScope":"all_time"');
      expect(stream.text).toContain(`retained original ${domain} reading`);
      expect(stream.text).toContain('"mode":"vedic"');
      const switched = await request(app.getHttpServer())
        .get(
          `/api/v1/interpretations?domain=${domain}&personaId=warm-friend&mode=western&language=vi`,
        )
        .set('Authorization', `Bearer ${token}`)
        .expect(200);
      expect(switched.body.data).toEqual(response.body.data);
      expect(grpcMock.deepDive.mock.calls.length).toBe(callsBefore);

      const rows = await orm.em.fork().find(
        Interpretation,
        {
          userId,
          domain,
          timeScope: 'all_time',
        },
        {
          limit: 3,
          orderBy: { scopeDate: 'DESC', generatedAt: 'DESC', id: 'DESC' },
        },
      );
      expect(rows).toHaveLength(1);
      expect(rows[0]).toMatchObject({
        id: oldId,
        content: `retained original ${domain} reading`,
        generatedAt: originalAt,
        personaId: 'digital-soulmate',
        language: 'en',
      });
      const history = await request(app.getHttpServer())
        .get(`/api/v1/interpretations/history?domain=${domain}`)
        .set('Authorization', `Bearer ${token}`)
        .expect(200);
      expect(history.body.data.map((row) => row.id)).toEqual([oldId]);
    },
  );

  it('GET /api/v1/interpretations (journal-mode user) -> 401 AUTH-003', async () => {
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('pro'));
    const res = await request(app.getHttpServer())
      .get('/api/v1/interpretations?domain=summary&personaId=digital-soulmate')
      .set('Authorization', `Bearer ${tokens.journal}`)
      .expect(401);
    expect(res.body.error.code).toBe('AUTH-003');
  });

  it('GET /api/v1/interpretations (free gate) allows summary + selected_interest only', async () => {
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('free'));

    // Disallowed domain → 401 AUTH-003.
    const blocked = await request(app.getHttpServer())
      .get('/api/v1/interpretations?domain=finance&personaId=digital-soulmate')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(401);
    expect(blocked.body.error.code).toBe('AUTH-003');

    // summary is always allowed for free.
    grpcMock.deepDive.mockReturnValue(
      asyncGen([{ kind: 'text_delta', event: { content: 'free summary' } }]),
    );
    await request(app.getHttpServer())
      .get('/api/v1/interpretations?domain=summary&personaId=digital-soulmate')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);

    // selected_interest (career) is allowed for free.
    grpcMock.deepDive.mockReturnValue(
      asyncGen([{ kind: 'text_delta', event: { content: 'career reading' } }]),
    );
    const allowed = await request(app.getHttpServer())
      .get('/api/v1/interpretations?domain=career&personaId=digital-soulmate')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(allowed.body.data.content).toContain('career reading');
  });

  it('GET /api/v1/interpretations (engine failure) -> 503 AI-001, no row written', async () => {
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('pro'));
    grpcMock.deepDive.mockImplementation(() => {
      throw new Error('JyotishError: UNAVAILABLE');
    });

    const res = await request(app.getHttpServer())
      .get(
        '/api/v1/interpretations?domain=spiritual&personaId=digital-soulmate',
      )
      .set('Authorization', `Bearer ${tokens.main}`)
      .expect(503);
    expect(res.body.error.code).toBe('AI-001');

    const em = orm.em.fork();
    const rows = await em.find(Interpretation, {
      userId: seededUserIds[0],
      domain: 'spiritual',
    });
    expect(rows).toHaveLength(0);
  });

  it('GET /api/v1/interpretations/history lists cached interpretations (no content), paginated', async () => {
    grpcMock.deepDive.mockReturnValue(
      asyncGen([{ kind: 'text_delta', event: { content: 'history reading' } }]),
    );
    entitlementMock.getTier.mockImplementation(() => Promise.resolve('pro'));

    // Generate one interpretation so the history has a row (cache miss → persist).
    await request(app.getHttpServer())
      .get(
        '/api/v1/interpretations?domain=health&scope=month&date=2026-08-22&personaId=digital-soulmate',
      )
      .set('Authorization', `Bearer ${tokens.main}`)
      .expect(200);

    const res = await request(app.getHttpServer())
      .get('/api/v1/interpretations/history')
      .set('Authorization', `Bearer ${tokens.main}`)
      .expect(200);

    expect(res.body.meta).toHaveProperty('total');
    expect(res.body.meta).toHaveProperty('totalPages');
    expect(Array.isArray(res.body.data)).toBe(true);
    expect(res.body.data.length).toBeGreaterThanOrEqual(1);
    // The summary DTO must NOT leak the (encrypted) content.
    expect(res.body.data[0]).not.toHaveProperty('content');
    // history reflects already-generated domains (health was just generated).
    expect(res.body.data.some((d: any) => d.domain === 'health')).toBe(true);
  });
});
