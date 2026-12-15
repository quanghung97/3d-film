// @ts-nocheck
import { jest } from '@jest/globals';
import { randomUUID } from 'node:crypto';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { TokenService } from '../../../src/common/security/services/token.service';
import { User } from '../../../src/modules/users/entities/user.entity';
import { BirthData } from '../../../src/modules/identity/entities/birth-data.entity';
import { VedicGrpcClient } from '../../../src/modules/vedic/services/vedic-grpc-client.service';
import { CustomerChartResolverService } from '../../../src/modules/identity/services/customer-chart-resolver.service';
import { RectificationSession } from '../../../src/modules/rectification/entities/rectification-session.entity';
import { RectificationEvent } from '../../../src/modules/rectification/entities/rectification-event.entity';
import { LifeEvent } from '../../../src/modules/rectification/entities/life-event.entity';
import { AuthSession } from '../../../src/modules/auth/entities/auth-session.entity';
import {
  assertWireGolden,
  normalizeIds,
  parseSseFrames,
} from './wire-golden.util';

const STAMP = Date.now();

async function* asyncGen(events: unknown[]) {
  for (const e of events) yield e;
}

describe('Rectification (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let grpcMock: { rectifyBirthTime: jest.Mock };
  let identityMock: { updateBirthTime: jest.Mock };

  let userId: string;
  let token: string;
  const seededUserIds: string[] = [];

  async function createUser(em, suffix: string) {
    const user = em.create(
      User,
      {
        email: `e2e-rect-${suffix}-${STAMP}@example.com`,
        language: 'en',
        timezone: 'Asia/Ho_Chi_Minh',
      },
      { partial: true },
    );
    em.persist(user);
    await em.flush();
    seededUserIds.push(user.id);
    return user.id;
  }

  async function createBirthData(em, ownerUserId: string) {
    const birthData = em.create(
      BirthData,
      {
        ownerUserId,
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        customerId: 'cust-e2e-1',
      },
      { partial: true },
    );
    em.persist(birthData);
    await em.flush();
  }

  beforeAll(async () => {
    grpcMock = { rectifyBirthTime: jest.fn() };
    identityMock = {
      updateBirthTime: jest.fn(() =>
        Promise.resolve({ customerId: 'cust-e2e-1', chartId: 'chart-e2e-2' }),
      ),
    };

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(VedicGrpcClient)
      .useValue(grpcMock)
      .overrideProvider(CustomerChartResolverService)
      .useValue(identityMock)
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    const em = orm.em.fork();
    userId = await createUser(em, 'main');
    await createBirthData(em, userId);

    // AUTH_SESSION_ENFORCEMENT_ENABLED defaults to true (src/config/app.config.ts):
    // JwtStrategy requires a live `auth_sessions` row matching the token's `sid`
    // claim, or it 401s even a well-formed, correctly-signed token. Seed a real
    // session row so this spec authenticates under current auth behavior —
    // mirrors what a real login would create.
    const authSession = em.create(
      AuthSession,
      {
        userId,
        familyId: randomUUID(),
        refreshTokenHash: Buffer.from(`e2e-rect-${STAMP}`),
        expiresAt: new Date(Date.now() + 60 * 60 * 1000),
      },
      { partial: true },
    );
    em.persist(authSession);
    await em.flush();

    const tokenService = app.get(TokenService);
    token = tokenService.generateToken({
      sub: userId,
      email: `e2e-rect-main-${STAMP}@example.com`,
      type: 'employee',
      is_premium: false,
      trial_ends_at: null,
      sid: authSession.id,
    });
  });

  afterAll(async () => {
    const em = orm.em.fork();
    const sessions = await em.find(RectificationSession, {
      userId: { $in: seededUserIds },
    });
    const sessionIds = sessions.map((s) => s.id);
    await em.nativeDelete(RectificationEvent, {
      sessionId: { $in: sessionIds },
    });
    await em.nativeDelete(RectificationSession, {
      userId: { $in: seededUserIds },
    });
    await em.nativeDelete(LifeEvent, { userId: { $in: seededUserIds } });
    await em.nativeDelete(BirthData, { ownerUserId: { $in: seededUserIds } });
    await em.nativeDelete(AuthSession, { userId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it('POST /api/v1/rectification/sessions (no JWT) -> 401', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/rectification/sessions')
      .send({ knownTime: '21:30' })
      .expect(401);
  });

  it('POST /api/v1/rectification/sessions with neither knownTime nor estimatedWindow -> 400', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/rectification/sessions')
      .set('Authorization', `Bearer ${token}`)
      .send({})
      .expect(400);
  });

  it('POST /api/v1/rectification/sessions: streams SSE events, sets X-Rectification-Session-Id, and persists a Proposed session on a terminal result (first-session-free + terminal-result-persists-proposal)', async () => {
    grpcMock.rectifyBirthTime.mockReturnValue(
      asyncGen([
        { kind: 'session_started', event: { sessionId: 'engine-e2e-1' } },
        { kind: 'text_delta', event: { content: 'What time were you born?' } },
        {
          kind: 'result',
          event: {
            finalTime: '21:15:00',
            ascSign: 'Leo',
            confidenceTier: 'High',
            remainingCandidateCount: 1,
            rationale: 'r',
            truncated: false,
          },
        },
      ]),
    );

    const res = await request(app.getHttpServer())
      .post('/api/v1/rectification/sessions')
      .set('Authorization', `Bearer ${token}`)
      .send({ knownTime: '21:30' })
      .expect(200);

    const sessionId = res.headers['x-rectification-session-id'];
    expect(sessionId).toBeTruthy();
    expect(res.text).toContain('"kind":"session_started"');
    expect(res.text).toContain('"kind":"result"');
    // A1: confidenceScore is derived from confidenceTier and streamed on the
    // result frame ('High' -> 65, CONFIDENCE_SCORE_BY_TIER).
    expect(res.text).toContain('"confidenceScore":65');

    const em = orm.em.fork();
    const session = await em.findOne(RectificationSession, { id: sessionId });
    expect(session).not.toBeNull();
    expect(session?.status).toBe('proposed');
    expect(session?.isFirst).toBe(true);
    expect(session?.proposedTimes).toHaveLength(1);
    expect(session?.proposedTimes[0].confidenceScore).toBe(65);

    // A2: the Priest's accumulated text_delta content persists as ONE
    // assistant RectificationEvent (two-sided transcript).
    const events = await em.find(RectificationEvent, { sessionId });
    expect(events).toHaveLength(1);
    expect(events[0].author).toBe('assistant');
    expect(events[0].eventText).toBe('What time were you born?');

    // Wire-contract golden (see wire-golden.util.ts): these are the REAL
    // serialized SSE frames the controller just wrote, not hand-typed
    // fixtures. `sessionId`/the proposal id are the only per-run-random
    // values, normalized to a stable placeholder; every key/nesting/other
    // value is exactly what the backend emitted.
    const proposedTimeId = session.proposedTimes[0].id;
    const frames = parseSseFrames(res.text);
    const sessionStartedFrame = frames.find(
      (f) => f.kind === 'session_started',
    );
    const textDeltaFrame = frames.find((f) => f.kind === 'text_delta');
    const resultFrame = frames.find((f) => f.kind === 'result');
    assertWireGolden('sessionStartedFrame', sessionStartedFrame);
    assertWireGolden('textDeltaFrame', textDeltaFrame);
    assertWireGolden('resultFrame', normalizeIds(resultFrame, proposedTimeId));
  });

  it(
    'POST /api/v1/rectification/sessions: an engine failure mid-stream ' +
      'emits the synthetic error frame (error-frame-shape)',
    async () => {
      // A dedicated second user/session: the apply/swap tests below locate
      // "the" session via `em.findOne(RectificationSession, { userId })`, so
      // this error-path run must not add a second session under the same
      // `userId` and make that lookup ambiguous.
      const em = orm.em.fork();
      const errorUserId = await createUser(em, 'error-path');
      await createBirthData(em, errorUserId);
      const errorAuthSession = em.create(
        AuthSession,
        {
          userId: errorUserId,
          familyId: randomUUID(),
          refreshTokenHash: Buffer.from(`e2e-rect-error-path-${STAMP}`),
          expiresAt: new Date(Date.now() + 60 * 60 * 1000),
        },
        { partial: true },
      );
      em.persist(errorAuthSession);
      await em.flush();
      const tokenService = app.get(TokenService);
      const errorToken = tokenService.generateToken({
        sub: errorUserId,
        email: `e2e-rect-error-path-${STAMP}@example.com`,
        type: 'employee',
        is_premium: false,
        trial_ends_at: null,
        sid: errorAuthSession.id,
      });

      async function* throwingGen() {
        yield {
          kind: 'session_started',
          event: { sessionId: 'engine-e2e-err' },
        };
        throw new Error('boom');
      }
      grpcMock.rectifyBirthTime.mockReturnValue(throwingGen());

      const res = await request(app.getHttpServer())
        .post('/api/v1/rectification/sessions')
        .set('Authorization', `Bearer ${errorToken}`)
        .send({ knownTime: '21:30' })
        .expect(200);

      expect(res.text).toContain('"kind":"error"');

      const frames = parseSseFrames(res.text);
      const errorFrame = frames.find((f) => f.kind === 'error');
      assertWireGolden('errorFrame', errorFrame);
    },
  );

  it('POST /api/v1/rectification/:id/apply: unlocks the life map (apply-unlocks-life-map)', async () => {
    const em = orm.em.fork();
    const session = await em.findOne(RectificationSession, { userId });
    const proposedTimeId = session.proposedTimes[0].id;

    const res = await request(app.getHttpServer())
      .post(`/api/v1/rectification/${session.id}/apply`)
      .set('Authorization', `Bearer ${token}`)
      .send({ selectedTimeId: proposedTimeId })
      .expect(200);

    expect(res.body.data).toMatchObject({
      sessionId: session.id,
      status: 'applied',
      appliedTime: '21:15:00',
      accessMode: 'life_map',
    });
    expect(identityMock.updateBirthTime).toHaveBeenCalledWith(
      userId,
      expect.objectContaining({ birthTime: '21:15:00' }),
      expect.any(Function),
    );

    const em2 = orm.em.fork();
    const user = await em2.findOne(User, { id: userId });
    expect(user?.accessMode).toBe('life_map');

    // Wire-contract golden: the literal body this test just sent and that
    // the real ValidationPipe accepted (200, not a 400 from
    // forbidNonWhitelisted) — not a name copied from the DTO source.
    assertWireGolden(
      'applyRequestBody',
      normalizeIds({ selectedTimeId: proposedTimeId }, proposedTimeId),
    );
  });

  it('POST /api/v1/rectification/:id/swap: swaps within the free-swap window (swap-within-window)', async () => {
    const em = orm.em.fork();
    const session = await em.findOne(RectificationSession, { userId });
    const proposedTimeId = session.proposedTimes[0].id;

    const res = await request(app.getHttpServer())
      .post(`/api/v1/rectification/${session.id}/swap`)
      .set('Authorization', `Bearer ${token}`)
      .send({ selectedTimeId: proposedTimeId })
      .expect(200);

    expect(res.body.data).toMatchObject({
      sessionId: session.id,
      status: 'applied',
      appliedTime: '21:15:00',
    });

    assertWireGolden(
      'swapRequestBody',
      normalizeIds({ selectedTimeId: proposedTimeId }, proposedTimeId),
    );
  });

  it('POST /api/v1/rectification/:id/swap: rejects outside the free-swap window (swap-outside-window)', async () => {
    const em = orm.em.fork();
    const session = await em.findOne(RectificationSession, { userId });
    session.freeSwapUntil = '2000-01-01';
    await em.flush();
    const proposedTimeId = session.proposedTimes[0].id;

    await request(app.getHttpServer())
      .post(`/api/v1/rectification/${session.id}/swap`)
      .set('Authorization', `Bearer ${token}`)
      .send({ selectedTimeId: proposedTimeId })
      .expect(402);
  });

  it("GET /api/v1/rectification/sessions: returns the caller's history (list-sessions-history)", async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/rectification/sessions')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(Array.isArray(res.body.data)).toBe(true);
    expect(res.body.data.length).toBeGreaterThan(0);
    const session = res.body.data[0];
    expect(session).toHaveProperty('id');
    expect(session).toHaveProperty('status');
    expect(session).toHaveProperty('proposedTimes');
    expect(session).toHaveProperty('events');
    expect(Array.isArray(session.proposedTimes)).toBe(true);
    expect(Array.isArray(session.events)).toBe(true);
    // A1 + A2, surfaced through GET too.
    expect(session.proposedTimes[0].confidenceScore).toBe(65);
    const assistantEvent = session.events.find((e) => e.author === 'assistant');
    expect(assistantEvent).toBeDefined();
    expect(assistantEvent.eventText).toBe('What time were you born?');
  });

  it('GET /api/v1/rectification/recommended: reports entitlement, quota and free-swap state without reserving', async () => {
    const em = orm.em.fork();
    const session = await em.findOne(RectificationSession, { userId });

    const res = await request(app.getHttpServer())
      .get('/api/v1/rectification/recommended')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data).toMatchObject({
      tier: 'free',
      hasAnySession: true,
      appliedSessionId: session.id,
      // The swap-outside-window test above pushed freeSwapUntil into the
      // past, so this endpoint must now report the window shut — the same
      // verdict the swap call itself reached.
      freeSwapUntil: '2000-01-01',
      isWithinFreeSwapWindow: false,
    });
    // A free tier has a hard limit of 0, which never refills on its own.
    expect(res.body.data.quotaLimit).toBe(0);
    expect(res.body.data.proResetIn).toBeNull();
    expect(Array.isArray(res.body.data.proposedTimes)).toBe(true);
    expect(res.body.data.proposedTimes[0].confidenceScore).toBe(65);
  });

  it('GET /api/v1/rectification/recommended: requires a valid JWT', async () => {
    await request(app.getHttpServer())
      .get('/api/v1/rectification/recommended')
      .expect(401);
  });
});
