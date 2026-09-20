// @ts-nocheck
import { jest } from '@jest/globals';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { EntityManager, MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { TokenService } from '../../../src/common/security/services/token.service';
import { User } from '../../../src/modules/users/entities/user.entity';
import { VedicGrpcClient } from '../../../src/modules/vedic/services/vedic-grpc-client.service';
import { VedicRestClient } from '../../../src/modules/vedic/services/vedic-rest-client.service';
import { CustomerChartResolverService } from '../../../src/modules/identity/services/customer-chart-resolver.service';
import { NotificationService } from '../../../src/modules/notifications/services/notification.service';
import { JobDispatcher } from '../../../src/common/sqs/services';
import { SynastryReplyJob } from '../../../src/worker/jobs/handlers/synastry-reply.job';
import { SynastryWalletService } from '../../../src/modules/synastry/services/synastry-wallet.service';
import { type EntitlementReader } from '../../../src/common/security/entitlement-reader';
import { SynastryWallet } from '../../../src/modules/synastry/entities/synastry-wallet.entity';
import { SynastryProfile } from '../../../src/modules/synastry/entities/synastry-profile.entity';
import { SynastryTurn } from '../../../src/modules/synastry/entities/synastry-turn.entity';
import { SynastryProfileGender } from '../../../src/modules/synastry/enums';
import { SYNASTRY_REPLY_FAILED_TYPE } from '../../../src/modules/synastry/constants';
import { seedAuthSession } from '../../support/auth-session.helper';

const STAMP = Date.now();

async function* asyncGen(events: unknown[]) {
  for (const e of events) yield e;
}

describe('Synastry (e2e, F11)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let moduleFixture: TestingModule;
  let grpcMock: { deepDive: jest.Mock; compatibilityNarrative: jest.Mock };
  let restMock: {
    createCompatibility: jest.Mock;
    createChart: jest.Mock;
    getDashaTimeline: jest.Mock;
    getPanchangaEvents: jest.Mock;
    getPanchangaAspects: jest.Mock;
  };
  let identityMock: { getOrHeal: jest.Mock };
  let notifMock: { sendToUser: jest.Mock };
  let entitlementMock: EntitlementReader;
  let outboxStub: { enqueue: jest.Mock };
  let replyJob: SynastryReplyJob;
  const capturedDispatch = {
    type: undefined as string | undefined,
    payload: undefined as any,
  };

  const seededUserIds: string[] = [];
  const tokens: Record<string, string> = {};
  const profileIds: Record<string, string> = {};

  async function createUser(em: any, suffix: string): Promise<string> {
    const user = em.create(
      User,
      {
        email: `e2e-syn-${suffix}-${STAMP}@example.com`,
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

  async function createProfileFor(
    userId: string,
    token: string,
  ): Promise<string> {
    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${token}`)
      .send({
        name: 'Partner',
        birthDate: '1992-04-18',
        birthTime: '07:30:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.FEMALE,
      })
      .expect(201);
    return res.body.data.id as string;
  }

  beforeAll(async () => {
    grpcMock = {
      deepDive: jest.fn(),
      compatibilityNarrative: jest.fn(() =>
        asyncGen([{ kind: 'text_delta', event: { content: 'narr' } }]),
      ),
    };
    restMock = {
      createCompatibility: jest.fn(() =>
        Promise.resolve({
          compatibilityId: 'comp-e2e-1',
          result: {
            mode: 'vedic',
            ashtaKoota: {
              scores: Array.from({ length: 8 }, (_, i) => ({
                factor: `K${i}`,
                score: i + 1,
                maxScore: i + 1,
                detail: 'x',
              })),
              total: 36,
              maxTotal: 36,
            },
            synastry: {
              lagnaComparison: {
                signA: 'Leo',
                signB: 'Scorpio',
                sameSign: false,
                lordRelationship: 'friend',
              },
              houseOverlay: [],
              crossAspects: [],
              tightConjunctions: [],
            },
          },
        }),
      ),
      createChart: jest.fn(() => Promise.resolve({ id: 'chart-b-e2e-1' })),
      getDashaTimeline: jest.fn(() =>
        Promise.resolve({
          windowPreset: '3y',
          granularity: 'month',
          anchorDate: '2026-08-22',
          from: '2026-01-01',
          to: '2028-12-31',
          points: [
            {
              startDate: '2026-01-01',
              endDate: '2026-04-01',
              representativeDate: '2026-02-15',
              mahaLordA: 'Mars',
              antarLordA: 'Rahu',
              pratyantarLordA: 'Jupiter',
              mahaLordB: 'Venus',
              antarLordB: 'Saturn',
              pratyantarLordB: 'Mercury',
              tag: 'supportive',
              score: 72,
              signals: {
                relationship: 'supportive',
                strength: 'strong',
                varga: 'D9',
              },
            },
          ],
        }),
      ),
      getPanchangaEvents: jest.fn(() => Promise.resolve([])),
      getPanchangaAspects: jest.fn(() => Promise.resolve([])),
    };
    identityMock = {
      getOrHeal: jest.fn(() =>
        Promise.resolve({ customerId: 'cust-e2e-1', chartId: 'chart-e2e-1' }),
      ),
    };
    notifMock = { sendToUser: jest.fn(() => Promise.resolve()) };
    outboxStub = { enqueue: jest.fn(() => Promise.resolve()) };
    entitlementMock = {
      getTier: jest.fn((uid: string) =>
        Promise.resolve(uid === seededUserIds[1] ? 'pro' : 'free'),
      ),
      isPremium: jest.fn((uid: string) =>
        Promise.resolve(uid === seededUserIds[1]),
      ),
      invalidate: jest.fn(() => Promise.resolve()),
    };

    // SynastryWalletModule does NOT import PaymentModule, so the wallet
    // service's `@Optional() @Inject(ENTITLEMENT_READER)` resolves to
    // `undefined` in the test graph (tier defaults to 'free'). `overrideProvider`
    // alone can't reach it because the token isn't declared in that module's
    // graph. Instead, override SynastryWalletService itself with a factory that
    // injects our entitlement mock directly.
    moduleFixture = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(VedicGrpcClient)
      .useValue(grpcMock)
      .overrideProvider(VedicRestClient)
      .useValue(restMock)
      .overrideProvider(CustomerChartResolverService)
      .useValue(identityMock)
      .overrideProvider(NotificationService)
      .useValue(notifMock)
      .overrideProvider(SynastryWalletService)
      .useFactory({
        factory: (em: EntityManager) =>
          new SynastryWalletService(em, entitlementMock),
        inject: [EntityManager],
      })
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    // Index 0 = free user, 1 = pro user, 2 = locked wallet user, 3 = refund user.
    const freeId = await createUser(orm.em.fork(), 'free');
    const proId = await createUser(orm.em.fork(), 'pro');
    const lockedId = await createUser(orm.em.fork(), 'locked');
    const refundId = await createUser(orm.em.fork(), 'refund');

    // Each caller needs its own live auth_sessions row: enforcement matches
    // the token's `sid` against one, so a shared or absent session 401s.
    const make = async (id: string, suffix: string) =>
      (
        await seedAuthSession(app, orm.em.fork(), {
          userId: id,
          email: `e2e-syn-${suffix}-${STAMP}@example.com`,
          label: 'e2e-syn',
        })
      ).token;
    tokens.free = await make(freeId, 'free');
    tokens.pro = await make(proId, 'pro');
    tokens.locked = await make(lockedId, 'locked');
    tokens.refund = await make(refundId, 'refund');

    profileIds.free = await createProfileFor(freeId, tokens.free);
    profileIds.pro = await createProfileFor(proId, tokens.pro);
    profileIds.locked = await createProfileFor(lockedId, tokens.locked);
    profileIds.refund = await createProfileFor(refundId, tokens.refund);

    // Lock the locked user's wallet so spend() rejects with AUTH-003.
    const em = orm.em.fork();
    const lockedWallet = await em.findOne(SynastryWallet, { userId: lockedId });
    if (lockedWallet) {
      lockedWallet.contentLocked = true;
      await em.flush();
    }

    // Drive the real worker job IN-PROCESS whenever a turn is dispatched.
    // Build the job manually (with mocked deps) rather than registering it as
    // a DI provider — its @SqsJob decorator would otherwise make SqsBootstrap
    // start a real SQS consumer on boot and hang.
    const jobDispatcher = moduleFixture.get(JobDispatcher);
    replyJob = new SynastryReplyJob(
      moduleFixture.get(EntityManager),
      grpcMock,
      moduleFixture.get(SynastryWalletService),
      notifMock,
      outboxStub,
      { error: () => {}, warn: () => {}, info: () => {}, debug: () => {} },
    );
    jest
      .spyOn(jobDispatcher, 'dispatch')
      .mockImplementation(async (type: string, payload: any) => {
        capturedDispatch.type = type;
        capturedDispatch.payload = payload;
        await replyJob.handle(payload);
      });
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(SynastryTurn, { userId: { $in: seededUserIds } });
    await em.nativeDelete(SynastryProfile, { userId: { $in: seededUserIds } });
    await em.nativeDelete(SynastryWallet, { userId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it('POST /api/v1/synastry/profiles creates one, lists it, and caps at the free limit (402)', async () => {
    // One profile already exists for the free user (seeded in beforeAll).
    const list = await request(app.getHttpServer())
      .get('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(list.body.data).toHaveLength(1);
    expect(list.body.data[0].id).toBe(profileIds.free);

    // Second profile exceeds the free cap → 402 QUOTA-001.
    const over = await request(app.getHttpServer())
      .post('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${tokens.free}`)
      .send({
        name: 'Partner Two',
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.OTHER,
      })
      .expect(402);
    expect(over.body.error.code).toBe('QUOTA-001');
  });

  it('POST /api/v1/synastry → 202, spends a turn, dispatches synastry-reply, and seals (free teaser)', async () => {
    capturedDispatch.type = undefined;
    capturedDispatch.payload = undefined;

    const walletBefore = await request(app.getHttpServer())
      .get('/api/v1/synastry/wallet')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    const turnsBefore = walletBefore.body.data.turnsRemaining;

    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.free}`)
      .send({ profileId: profileIds.free })
      .expect(202);
    const turnId = res.body.data.id;

    // Structured compatibility result (ashtaKoota) captured and returned.
    expect(res.body.data.result).toBeDefined();
    expect(res.body.data.result.ashtaKoota.scores).toHaveLength(8);
    expect(res.body.data.result.ashtaKoota.maxTotal).toBe(36);
    // Best-effort dasha timeline returned alongside.
    expect(Array.isArray(res.body.data.dashaTimeline.points)).toBe(true);
    expect(res.body.data.dashaTimeline.points.length).toBeGreaterThan(0);

    // Dispatched the reply job with the turn id.
    expect(capturedDispatch.type).toBe('synastry-reply');
    expect(capturedDispatch.payload.turnId).toBe(turnId);

    // Wallet decremented by one.
    const walletAfter = await request(app.getHttpServer())
      .get('/api/v1/synastry/wallet')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(walletAfter.body.data.turnsRemaining).toBe(turnsBefore - 1);

    // List shows the turn answered_sealed with the result text hidden.
    const list = await request(app.getHttpServer())
      .get('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    const turn = list.body.data.find((t: any) => t.id === turnId);
    expect(turn.status).toBe('answered_sealed');
    expect(turn.resultText).toBeUndefined();

    // Free tier opening returns a teaser and stays sealed.
    const open = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(open.body.data.status).toBe('answered_sealed');
    expect(open.body.data.resultText).toBeTruthy();
  });

  it('POST /api/v1/synastry with insufficient turns → 402 QUOTA-001', async () => {
    // free user spent its single turn in the previous test.
    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.free}`)
      .send({ profileId: profileIds.free })
      .expect(402);
    expect(res.body.error.code).toBe('QUOTA-001');
  });

  it('POST /api/v1/synastry (pro) seals and opens the full text', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.pro}`)
      .send({ profileId: profileIds.pro })
      .expect(202);
    const turnId = res.body.data.id;

    const open = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${tokens.pro}`)
      .expect(200);
    expect(open.body.data.status).toBe('answered_opened');
    expect(open.body.data.resultText).toBe('narr');
  });

  it('POST /api/v1/synastry with a locked wallet → 401 AUTH-003', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.locked}`)
      .send({ profileId: profileIds.locked })
      .expect(401);
    expect(res.body.error.code).toBe('AUTH-003');
  });

  it('worker refund path: engine error → turn failed, wallet refunded, outbox enqueued', async () => {
    grpcMock.compatibilityNarrative.mockReturnValue(
      asyncGen([{ kind: 'error', event: { message: 'engine boom' } }]),
    );

    const walletBefore = await request(app.getHttpServer())
      .get('/api/v1/synastry/wallet')
      .set('Authorization', `Bearer ${tokens.refund}`)
      .expect(200);
    const turnsBefore = walletBefore.body.data.turnsRemaining;

    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.refund}`)
      .send({ profileId: profileIds.refund })
      .expect(202);
    const turnId = res.body.data.id;

    // Turn is failed (engine error branch).
    const list = await request(app.getHttpServer())
      .get('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.refund}`)
      .expect(200);
    const turn = list.body.data.find((t: any) => t.id === turnId);
    expect(turn.status).toBe('failed');

    // Wallet refunded back to the pre-turn count.
    const walletAfter = await request(app.getHttpServer())
      .get('/api/v1/synastry/wallet')
      .set('Authorization', `Bearer ${tokens.refund}`)
      .expect(200);
    expect(walletAfter.body.data.turnsRemaining).toBe(turnsBefore);

    // Outbox enqueued the synastry-reply-failed message.
    expect(outboxStub.enqueue).toHaveBeenCalledWith(
      expect.anything(),
      SYNASTRY_REPLY_FAILED_TYPE,
      expect.objectContaining({ turnId, userId: seededUserIds[3] }),
    );
  });
});
