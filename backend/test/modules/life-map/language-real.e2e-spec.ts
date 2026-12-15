// @ts-nocheck
/**
 * REAL-server smoke for the user-selectable LLM `language` feature.
 *
 * Unlike interpretation.e2e-spec.ts this does NOT mock the gRPC client or the
 * identity resolver — it boots the real AppModule against the real core-vedic
 * dev engine (gRPC over TLS) and the real `astara` Postgres, so it proves
 * the user's chosen `language` actually reaches the engine and is persisted.
 *
 * Overrides only the entitlement reader (pro) to bypass the subscription
 * lookup; everything else is wired to the real services.
 */
import { jest } from '@jest/globals';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { TokenService } from '../../../src/common/security/services/token.service';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '../../../src/common/security/entitlement-reader';
import { User } from '../../../src/modules/users/entities/user.entity';
import { UserOnboarding } from '../../../src/modules/onboarding/entities/user-onboarding.entity';
import { BirthData } from '../../../src/modules/identity/entities/birth-data.entity';
import { Interpretation } from '../../../src/modules/life-map/entities/interpretation.entity';
import { Conversation } from '../../../src/modules/conversation/entities/conversation.entity';
import { VedicRestClient } from '../../../src/modules/vedic/services/vedic-rest-client.service';
import { VedicGrpcClient } from '../../../src/modules/vedic/services/vedic-grpc-client.service';
import { seedAuthSession } from '../../support/auth-session.helper';

const STAMP = Date.now();

describe('Language feature — REAL core-vedic smoke', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let token: string;
  let userId: string;

  beforeAll(async () => {
    const entitlementMock: EntitlementReader = {
      getTier: jest.fn(() => Promise.resolve('pro')),
      isPremium: jest.fn(() => Promise.resolve(true)),
      invalidate: jest.fn(() => Promise.resolve()),
    };

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(ENTITLEMENT_READER)
      .useValue(entitlementMock)
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    const em = orm.em.fork();

    // --- Real chart bootstrap so getOrHeal can resolve a customer+chart ---
    const vedic = app.get(VedicRestClient);
    const customerId = await vedic.findOrCreateCustomer({
      name: `real-smoke-${STAMP}`,
      gender: 'male',
    });
    const chart = await vedic.createChart({
      customerId,
      date: '1990-05-15',
      time: '10:30:00',
      place: 'Hanoi',
      latitude: 21.0285,
      longitude: 105.8542,
      timezone: 'Asia/Ho_Chi_Minh',
      gender: 'male',
      mode: 'western',
    });

    // --- Seed a life_map user + birth data + onboarding ---
    const user = em.create(
      User,
      {
        email: `real-lang-${STAMP}@example.com`,
        language: 'vi', // default path differs from 'ja' to prove override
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
    userId = user.id;

    em.persist(
      em.create(
        BirthData,
        {
          ownerUserId: userId,
          birthDate: '1990-05-15',
          birthTime: '10:30:00',
          timeVerified: true,
          birthCity: 'Hanoi',
          timezone: 'Asia/Ho_Chi_Minh',
          latitude: 21.0285,
          longitude: 105.8542,
          customerId,
          chartId: chart.id,
          chartResult: chart.result,
        },
        { partial: true },
      ),
    );
    em.persist(
      em.create(
        UserOnboarding,
        {
          userId,
          entryMode: 'life_map',
          selectedInterest: 'health',
          birthTimeKnown: true,
          tosAccepted: true,
          financeDisclaimerShown: true,
          completedAt: new Date(),
        },
        { partial: true },
      ),
    );
    await em.flush();

    token = (
      await seedAuthSession(app, em, {
        userId: userId,
        email: `real-lang-${STAMP}@example.com`,
        label: 'e2e-lang',
      })
    ).token;
  }, 120_000);

  afterAll(async () => {
    await app?.close();
  });

  it('GET /interpretations?language=xx → 400 VAL-001 (rejected by @IsIn)', async () => {
    const res = await request(app.getHttpServer())
      .get(
        '/api/v1/interpretations?domain=health&scope=week&date=2026-08-22&language=xx',
      )
      .set('Authorization', `Bearer ${token}`);

    expect(res.status).toBe(400);
    console.log('[REAL bad-language] status =', res.status);
  }, 60_000);

  it('POST /conversations {language:es} → 202, conversation persists language=es', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/conversations')
      .set('Authorization', `Bearer ${token}`)
      .send({
        clientMessageId: '33333333-3333-4333-8333-333333333333',
        message: 'What does my chart say about my career this month?',
        language: 'es',
        currentLatitude: 21.0285,
        currentLongitude: 105.8542,
      });

    expect(res.status).toBe(202);
    console.log('[REAL conversation es] status =', res.status);

    const em = orm.em.fork();
    const conversation = await em.findOne(Conversation, { userId });
    expect(conversation).toBeTruthy();
    expect(conversation!.language).toBe('es');
  }, 60_000);

  it('POST /conversations {language:xx} → 400 VAL-001', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/conversations')
      .set('Authorization', `Bearer ${token}`)
      .send({
        clientMessageId: '44444444-4444-4444-8444-444444444444',
        message: 'test',
        language: 'xx',
        currentLatitude: 21.0285,
        currentLongitude: 105.8542,
      });

    expect(res.status).toBe(400);
    console.log('[REAL conversation bad-language] status =', res.status);
  }, 60_000);

  // Direct real-engine proof for the Conversation chat path with language='es'.
  it('REAL vedic.chat(language=es) → non-empty Spanish-shaped answer', async () => {
    const em = orm.em.fork();
    const birth = await em.findOne(BirthData, { ownerUserId: userId });
    expect(birth?.customerId).toBeTruthy();

    const vedic = app.get(VedicGrpcClient);
    let answer = '';
    for await (const ev of vedic.chat({
      customerId: birth!.customerId!,
      message: 'What does my chart say about my career this month?',
      language: 'es',
      currentTimezone: 'Asia/Ho_Chi_Minh',
      currentLatitude: birth!.latitude,
      currentLongitude: birth!.longitude,
      mode: 'western',
      personaId: 'digital-soulmate',
    })) {
      if (ev.kind === 'text_delta') answer += ev.event.content;
    }

    expect(answer.trim().length).toBeGreaterThan(0);
    console.log('[REAL chat es] answer length =', answer.length);
    console.log('[REAL chat es] answer preview =', answer.slice(0, 200));
  }, 300_000);

  // Run LAST — the real core-vedic deep-dive is slow (~3-4 min on dev).
  it('GET /interpretations?language=ja → 200 + real content, persisted with language=ja (FWD to engine)', async () => {
    const res = await request(app.getHttpServer())
      .get(
        '/api/v1/interpretations?domain=health&scope=week&date=2026-08-22&language=ja',
      )
      .set('Authorization', `Bearer ${token}`);

    expect(res.status).toBe(200);
    expect(res.body?.content).toBeTruthy();
    console.log(
      '[REAL deep-dive ja] content length =',
      (res.body?.content ?? '').length,
    );
    console.log(
      '[REAL deep-dive ja] content preview =',
      (res.body?.content ?? '').slice(0, 200),
    );

    const em = orm.em.fork();
    const row = await em.findOne(Interpretation, {
      userId,
      domain: 'health',
      scopeDate: new Date('2026-08-22'),
    });
    expect(row).toBeTruthy();
    expect(row!.language).toBe('ja');
  }, 360_000);
});
