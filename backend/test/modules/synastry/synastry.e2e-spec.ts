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
import { OutboxRelayTask } from '../../../src/common/outbox/schedules/outbox-relay.task';
import { OutboxMessage } from '../../../src/common/outbox/entities/outbox-message.entity';
import { SynastryReplyJob } from '../../../src/worker/jobs/handlers/synastry-reply.job';
import { SynastryWalletService } from '../../../src/modules/synastry/services/synastry-wallet.service';
import { type EntitlementReader } from '../../../src/common/security/entitlement-reader';
import { SynastryWallet } from '../../../src/modules/synastry/entities/synastry-wallet.entity';
import { SynastryProfile } from '../../../src/modules/synastry/entities/synastry-profile.entity';
import { SynastryTurn } from '../../../src/modules/synastry/entities/synastry-turn.entity';
import {
  SynastryAstrologyMode,
  SynastryDashaWindowPreset,
  SynastryProfileGender,
  SynastryProfileStatus,
  SynastryRelationshipIntent,
} from '../../../src/modules/synastry/enums';
import { SYNASTRY_REPLY_FAILED_TYPE } from '../../../src/modules/synastry/constants';
import { seedAuthSession } from '../../support/auth-session.helper';

// This suite mutates schema and data. Never permit the application's default DB.
if (
  process.env.SYNASTRY_DISPOSABLE_DATABASE !== 'true' ||
  process.env.DATABASE_HOST !== '127.0.0.1' ||
  !/^astara_synastry_disposable_[a-z0-9_]+$/.test(process.env.DATABASE_NAME ?? '')
) {
  throw new Error('Synastry E2E requires an explicitly isolated disposable localhost database');
}

const STAMP = Date.now();

async function grantPaidFixture(orm, walletService, userId) {
  const em = orm.em.fork();
  const [{ id }] = await em.getConnection().execute(
    "insert into subscription_lineages (id, created_at, updated_at, provider, provider_lineage_key, current_owner_user_id) values (gen_random_uuid(), now(), now(), 'apple', ?, ?) returning id",
    [`disposable-${userId}`, userId],
  );
  await em.transactional((tx) => walletService.apply(tx, { previousEntitling: false, nextEntitling: true, nextOwnerId: userId, lineageId: id }));
}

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
  let notifMock: { recordIntent: jest.Mock; dispatchPending: jest.Mock };
  let entitlementMock: EntitlementReader;
  let outboxStub: { enqueue: jest.Mock };
  let replyJob: SynastryReplyJob;
  let relay: OutboxRelayTask;
  const capturedDispatch = {
    type: undefined as string | undefined,
    payload: undefined as any,
  };

  const seededUserIds: string[] = [];
  const tokens: Record<string, string> = {};
  const profileIds: Record<string, string> = {};
  const premiumUserIds = new Set<string>();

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
    options: Partial<{ astrologyMode: SynastryAstrologyMode }> = {},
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
        ...(options.astrologyMode
          ? { astrologyMode: options.astrologyMode }
          : {}),
      })
      .expect(201);
    expect(res.body.data).not.toHaveProperty('sexualOrientation');
    return res.body.data.id as string;
  }

  async function sendTurn(
    token: string,
    profileId: string,
    options: Partial<{
      relationshipIntent: SynastryRelationshipIntent;
      astrologyMode: SynastryAstrologyMode;
      dashaWindowPreset: SynastryDashaWindowPreset;
    }> = {},
  ) {
    const response = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${token}`)
      .send({
        profileId,
        relationshipIntent:
          options.relationshipIntent ?? SynastryRelationshipIntent.LOVE,
        readingVoice: 'beginner_friendly',
        ...(options.astrologyMode
          ? { astrologyMode: options.astrologyMode }
          : {}),
        ...(options.dashaWindowPreset
          ? { dashaWindowPreset: options.dashaWindowPreset }
          : {}),
      });
    if (response.status === 202) await relay.tick();
    return response;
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
          partnerBChartId: 'chart-b-e2e-1',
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
    notifMock = {
      recordIntent: jest.fn(() => Promise.resolve('notification-e2e')),
      dispatchPending: jest.fn(() => Promise.resolve()),
    };
    outboxStub = { enqueue: jest.fn(() => Promise.resolve()) };
    entitlementMock = {
      getTier: jest.fn((uid: string) =>
        Promise.resolve(premiumUserIds.has(uid) ? 'pro' : 'free'),
      ),
      isPremium: jest.fn((uid: string) =>
        Promise.resolve(premiumUserIds.has(uid)),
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
    premiumUserIds.add(proId);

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
    await grantPaidFixture(orm, moduleFixture.get(SynastryWalletService), proId);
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
      identityMock,
      restMock,
    );
    jest
      .spyOn(jobDispatcher, 'dispatch')
      .mockImplementation(async (type: string, payload: any) => {
        capturedDispatch.type = type;
        capturedDispatch.payload = payload;
        await replyJob.handle(payload);
      });
    relay = new OutboxRelayTask(
      { error: () => {}, warn: () => {}, debug: () => {} } as any,
      orm.em.fork(),
      jobDispatcher,
    );
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(OutboxMessage, {
      subjectUserId: { $in: seededUserIds },
    });
    await em.nativeDelete(SynastryTurn, { userId: { $in: seededUserIds } });
    await em.nativeDelete(SynastryProfile, { userId: { $in: seededUserIds } });
    await em.nativeDelete(SynastryWallet, { userId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it('POST /api/v1/synastry/profiles creates profiles and caps at the free limit (1)', async () => {
    // Use a fresh Free user so the cap test does not affect other cases.
    const userId = await createUser(orm.em.fork(), 'profile-cap');
    const token = (
      await seedAuthSession(app, orm.em.fork(), {
        userId,
        email: `e2e-syn-profile-cap-${STAMP}@example.com`,
        label: 'e2e-syn-profile-cap',
      })
    ).token;
    const firstProfileId = await createProfileFor(userId, token);

    const list = await request(app.getHttpServer())
      .get('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(list.body.data).toHaveLength(1);
    expect(list.body.data[0].id).toBe(firstProfileId);
    expect(list.body.data[0]).not.toHaveProperty('sexualOrientation');

    // The shared Free profile cap is one; no additional profile is allowed.
    for (let i = 2; i <= 1; i += 1) {
      await request(app.getHttpServer())
        .post('/api/v1/synastry/profiles')
        .set('Authorization', `Bearer ${token}`)
        .send({
          name: `Partner ${i}`,
          birthDate: '1990-01-01',
          birthTime: '08:00:00',
          birthCity: 'Hanoi',
          timezone: 'Asia/Ho_Chi_Minh',
          latitude: 21.0285,
          longitude: 105.8542,
          gender: SynastryProfileGender.OTHER,
        })
        .expect(201);
    }

    const over = await request(app.getHttpServer())
      .post('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${token}`)
      .send({
        name: 'Partner Six',
        birthDate: '1990-01-01',
        birthTime: '08:00:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.OTHER,
      })
      .expect(402);
    expect(over.body.error.code).toBe('QUOTA-001');
  });

  it('defaults astrologyMode to western when omitted, and echoes an explicit vedic mode', async () => {
    // The already-seeded free profile (beforeAll) omitted astrologyMode.
    const list = await request(app.getHttpServer())
      .get('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(list.body.data[0].astrologyMode).toBe(SynastryAstrologyMode.WESTERN);

    const userId = await createUser(orm.em.fork(), 'astro-mode');
    premiumUserIds.add(userId);
    const token = (
      await seedAuthSession(app, orm.em.fork(), {
        userId,
        email: `e2e-syn-astro-mode-${STAMP}@example.com`,
        label: 'e2e-syn-astro-mode',
      })
    ).token;

    const westernId = await createProfileFor(userId, token);
    const vedicId = await createProfileFor(userId, token, {
      astrologyMode: SynastryAstrologyMode.VEDIC,
    });

    const all = await request(app.getHttpServer())
      .get('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(all.body.data.map((p: any) => p.id).sort()).toEqual(
      [westernId, vedicId].sort(),
    );

    // ?astrologyMode= filters the list to profiles captured under that mode.
    const filtered = await request(app.getHttpServer())
      .get('/api/v1/synastry/profiles')
      .query({ astrologyMode: SynastryAstrologyMode.VEDIC })
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(filtered.body.data).toHaveLength(2);
    expect(filtered.body.data.find((profile) => profile.id === vedicId).astrologyMode).toBe(SynastryAstrologyMode.VEDIC);
  });

  it('rejects removed orientation input for an other-gender profile', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${tokens.refund}`)
      .send({
        name: 'Partner',
        birthDate: '1992-04-18',
        birthTime: '07:30:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.OTHER,
        sexualOrientation: 'other',
      })
      .expect(400);
  });

  it('requires relationshipIntent and validates profile birthTime', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.free}`)
      .send({ profileId: profileIds.free })
      .expect(400);

    await request(app.getHttpServer())
      .post('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${tokens.refund}`)
      .send({
        name: 'Missing time',
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.OTHER,
      })
      .expect(400);
  });

  it('POST /api/v1/synastry → 202, spends a turn, dispatches synastry-reply, and seals (free)', async () => {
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
      .send({
        profileId: profileIds.free,
        relationshipIntent: SynastryRelationshipIntent.LOVE,
        readingVoice: 'beginner_friendly',
      })
      .expect(202);
    await relay.tick();
    const turnId = res.body.data.id;

    expect(res.body.data.relationshipIntent).toBe(
      SynastryRelationshipIntent.LOVE,
    );
    expect(res.body.data.astrologyMode).toBe(SynastryAstrologyMode.WESTERN);
    expect(res.body.data.dashaWindowPreset).toBe(
      SynastryDashaWindowPreset.THREE_YEARS,
    );

    // The initial response is still a sealed envelope: no narrative or
    // structured reading payload may cross the POST boundary before opening.
    expect(res.body.data.resultText).toBeUndefined();
    expect(res.body.data.result).toBeUndefined();
    expect(res.body.data.dashaTimeline).toBeUndefined();

    // Dispatched the reply job with the turn id.
    expect(capturedDispatch.type).toBe('synastry-reply');
    expect(capturedDispatch.payload.turnId).toBe(turnId);
    expect(capturedDispatch.payload.readingVoice).toBe('beginner_friendly');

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
    expect(turn.result).toBeUndefined();
    expect(turn.dashaTimeline).toBeUndefined();
    expect(turn.contentAccess).toBe('sealed');

    // Opening persists opened state and returns the complete reading.
    const open = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(open.body.data.status).toBe('answered_opened');
    expect(open.body.data.contentAccess).toBe('preview');
    expect(open.body.data.resultText).toBeUndefined();
    expect(open.body.data.result).toBeDefined();
    const firstEnvelopeOpenedAt = open.body.data.envelopeOpenedAt;
    expect(firstEnvelopeOpenedAt).toBeTruthy();

    // Re-opening remains full and preserves the original opening timestamp.
    const repeat = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(repeat.body.data.status).toBe('answered_opened');
    expect(repeat.body.data.contentAccess).toBe('preview');
    expect(repeat.body.data.result).toBeDefined();
    expect(repeat.body.data.envelopeOpenedAt).toBe(firstEnvelopeOpenedAt);

    // Opening persists state and the historical list exposes the opened reading.
    const afterOpenList = await request(app.getHttpServer())
      .get('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    const listedAfterOpen = afterOpenList.body.data.find(
      (t: any) => t.id === turnId,
    );
    expect(listedAfterOpen.status).toBe('answered_opened');
    expect(listedAfterOpen.resultText).toBeUndefined();
    expect(listedAfterOpen.result).toBeDefined();
  });

  it('POST /api/v1/synastry with insufficient turns → 402 QUOTA-001', async () => {
    // free user spent its single turn in the previous test.
    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.free}`)
      .send({
        profileId: profileIds.free,
        relationshipIntent: SynastryRelationshipIntent.FRIENDSHIP,
        readingVoice: 'beginner_friendly',
      })
      .expect(402);
    expect(res.body.error.code).toBe('QUOTA-001');
  });

  it('supports western/vedic modes and every dasha preset, with defaults', async () => {
    const cases = [
      [
        SynastryRelationshipIntent.LOVE,
        SynastryAstrologyMode.WESTERN,
        SynastryDashaWindowPreset.ONE_YEAR,
      ],
      [
        SynastryRelationshipIntent.FRIENDSHIP,
        SynastryAstrologyMode.VEDIC,
        SynastryDashaWindowPreset.THREE_YEARS,
      ],
      [
        SynastryRelationshipIntent.PARTNERSHIP,
        SynastryAstrologyMode.VEDIC,
        SynastryDashaWindowPreset.SEVEN_YEARS,
      ],
    ] as const;
    // Three Pro turns cover all three intents, both modes, and all presets;
    // the fourth paid turn is reserved for the full-result opening below.
    for (const [
      relationshipIntent,
      astrologyMode,
      dashaWindowPreset,
    ] of cases) {
      const res = await sendTurn(tokens.pro, profileIds.pro, {
        relationshipIntent,
        astrologyMode,
        dashaWindowPreset,
      });
      expect(res.status).toBe(202);
      expect(res.body.data.astrologyMode).toBe(astrologyMode);
      expect(res.body.data.dashaWindowPreset).toBe(dashaWindowPreset);
    }
    expect(restMock.createCompatibility).toHaveBeenCalledWith(
      expect.objectContaining({ mode: SynastryAstrologyMode.VEDIC }),
    );
    expect(restMock.getDashaTimeline).toHaveBeenCalledWith(
      expect.objectContaining({
        windowPreset: SynastryDashaWindowPreset.SEVEN_YEARS,
        mode: SynastryAstrologyMode.VEDIC,
      }),
    );
  });

  it('POST /api/v1/synastry (pro) seals and opens the full result and timeline', async () => {
    const res = await sendTurn(tokens.pro, profileIds.pro, {
      relationshipIntent: SynastryRelationshipIntent.LOVE,
    });
    expect(res.status).toBe(202);
    const turnId = res.body.data.id;

    await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(404);

    const open = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${tokens.pro}`)
      .expect(200);
    expect(open.body.data.status).toBe('answered_opened');
    expect(open.body.data.contentAccess).toBe('full');
    expect(open.body.data.resultText).toBe('narr');
    expect(open.body.data.result.ashtaKoota).toBeDefined();
    expect(open.body.data.dashaTimeline.points).toHaveLength(1);
  });

  it('GET /api/v1/synastry/wallet exposes tier controls for Free, Pro, and locked users', async () => {
    const free = await request(app.getHttpServer())
      .get('/api/v1/synastry/wallet')
      .set('Authorization', `Bearer ${tokens.free}`)
      .expect(200);
    expect(free.body.data).toMatchObject({
      tier: 'free',
      turnGrant: 1,
      profileCap: 1,
      contentLocked: false,
      canCreateProfile: false,
    });

    const pro = await request(app.getHttpServer())
      .get('/api/v1/synastry/wallet')
      .set('Authorization', `Bearer ${tokens.pro}`)
      .expect(200);
    expect(pro.body.data).toMatchObject({
      tier: 'pro',
      turnGrant: 4,
      profileCap: 4,
      contentLocked: false,
      canCreateProfile: true,
    });

    const locked = await request(app.getHttpServer())
      .get('/api/v1/synastry/wallet')
      .set('Authorization', `Bearer ${tokens.locked}`)
      .expect(200);
    expect(locked.body.data).toMatchObject({
      tier: 'free',
      turnGrant: 1,
      profileCap: 1,
      contentLocked: true,
      canCreateProfile: false,
    });
  });

  it('POST /api/v1/synastry with a locked wallet → 401 AUTH-003', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .set('Authorization', `Bearer ${tokens.locked}`)
      .send({
        profileId: profileIds.locked,
        relationshipIntent: SynastryRelationshipIntent.LOVE,
        readingVoice: 'beginner_friendly',
      })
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
      .send({
        profileId: profileIds.refund,
        relationshipIntent: SynastryRelationshipIntent.LOVE,
        readingVoice: 'beginner_friendly',
      })
      .expect(202);
    await relay.tick();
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
      seededUserIds[3],
    );
  });

  it('redacts all content for a locked historical turn and rejects unauthenticated access', async () => {
    grpcMock.compatibilityNarrative.mockReturnValue(
      asyncGen([{ kind: 'text_delta', event: { content: 'narr' } }]),
    );
    const created = await sendTurn(tokens.refund, profileIds.refund, {
      relationshipIntent: SynastryRelationshipIntent.FRIENDSHIP,
    });
    expect(created.status).toBe(202);
    const turnId = created.body.data.id;
    const em = orm.em.fork();
    const turn = await em.findOneOrFail(SynastryTurn, { id: turnId });
    turn.contentLocked = true;
    await em.flush();

    const open = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${tokens.refund}`)
      .expect(200);
    expect(open.body.data.contentAccess).toBe('locked');
    expect(open.body.data.resultText).toBeUndefined();
    expect(open.body.data.result).toBeUndefined();
    expect(open.body.data.dashaTimeline).toBeUndefined();

    await request(app.getHttpServer()).get('/api/v1/synastry').expect(401);
    await request(app.getHttpServer())
      .post('/api/v1/synastry')
      .send({ profileId: profileIds.refund, relationshipIntent: 'love' })
      .expect(401);
  });

  it('keeps profiles within the Free cap and locks answered content, then restores them on repurchase', async () => {
    // Use a fresh Pro user so this case has its own four-turn/ten-profile
    // allowance and does not consume the shared Pro fixture wallet.
    const userId = await createUser(orm.em.fork(), 'drop-lock');
    premiumUserIds.add(userId);
    const token = (
      await seedAuthSession(app, orm.em.fork(), {
        userId,
        email: `e2e-syn-drop-lock-${STAMP}@example.com`,
        label: 'e2e-syn-drop-lock',
      })
    ).token;
    const createdProfiles: string[] = [];
    for (let i = 0; i < 4; i += 1) {
      createdProfiles.push(await createProfileFor(userId, token));
    }

    // Make oldest-first ordering deterministic for applyDropLock's free cap.
    const profileEm = orm.em.fork();
    const profiles = await profileEm.find(SynastryProfile, { userId });
    for (const profile of profiles) {
      const index = createdProfiles.indexOf(profile.id);
      profile.createdAt = new Date(`2020-01-0${index + 1}T00:00:00.000Z`);
    }
    await profileEm.flush();

    const created = await sendTurn(token, createdProfiles[3], {
      relationshipIntent: SynastryRelationshipIntent.LOVE,
    });
    expect(created.status).toBe(202);
    const turnId = created.body.data.id;
    await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    // Simulate entitlement loss through the real wallet lifecycle service.
    premiumUserIds.delete(userId);
    const walletService = moduleFixture.get(SynastryWalletService);
    await walletService.applyDropLock(userId);

    const listedProfiles = await request(app.getHttpServer())
      .get('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    const profileById = new Map(
      listedProfiles.body.data.map((profile: any) => [profile.id, profile]),
    );
    for (const profileId of createdProfiles.slice(0, 1)) {
      expect(profileById.get(profileId).status).toBe(
        SynastryProfileStatus.ACTIVE,
      );
    }
    expect(profileById.get(createdProfiles[3]).status).toBe(
      SynastryProfileStatus.LOCKED,
    );

    const lockedList = await request(app.getHttpServer())
      .get('/api/v1/synastry')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    const lockedTurn = lockedList.body.data.find((t: any) => t.id === turnId);
    expect(lockedTurn.contentAccess).toBe('locked');
    expect(lockedTurn.resultText).toBeUndefined();
    expect(lockedTurn.result).toBeUndefined();
    expect(lockedTurn.dashaTimeline).toBeUndefined();

    const lockedOpen = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(lockedOpen.body.data.contentAccess).toBe('locked');
    expect(lockedOpen.body.data.resultText).toBeUndefined();
    expect(lockedOpen.body.data.result).toBeUndefined();
    expect(lockedOpen.body.data.dashaTimeline).toBeUndefined();

    // Restore entitlement and verify the same profiles and answered turn recover.
    premiumUserIds.add(userId);
    await walletService.applyRepurchaseUnlock(userId);
    const restoredProfiles = await request(app.getHttpServer())
      .get('/api/v1/synastry/profiles')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    for (const profile of restoredProfiles.body.data) {
      expect(profile.status).toBe(SynastryProfileStatus.ACTIVE);
    }
    const restoredList = await request(app.getHttpServer())
      .get('/api/v1/synastry')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    const restoredTurn = restoredList.body.data.find(
      (t: any) => t.id === turnId,
    );
    expect(restoredTurn.status).toBe('answered_opened');
    expect(restoredTurn.contentAccess).toBe('full');
    const restoredOpen = await request(app.getHttpServer())
      .post(`/api/v1/synastry/${turnId}/open`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(restoredOpen.body.data.status).toBe('answered_opened');
    expect(restoredOpen.body.data.contentAccess).toBe('full');
    const restoredEm = orm.em.fork();
    const restoredEntity = await restoredEm.findOneOrFail(SynastryTurn, {
      id: turnId,
    });
    expect(restoredEntity.status).toBe('answered_opened');
    expect(restoredEntity.contentLocked).toBe(false);
  });
});
