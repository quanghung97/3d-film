// @ts-nocheck
import { jest } from '@jest/globals';
import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { EntityManager } from '@mikro-orm/postgresql';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { AllExceptionsFilter } from '@common/filters';
import { TransformInterceptor } from '@common/interceptors';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { VedicDashaController } from '@/modules/vedic/controllers/vedic-dasha.controller';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import { VedicDashaService } from '@/modules/vedic/services/vedic-dasha.service';
import { VedicPeriodCacheService } from '@/modules/vedic/services/vedic-period-cache.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { User } from '@/modules/users/entities/user.entity';
import { Language } from '@common/enums';

const BODY = {
  antarPlanet: 'North Node',
  antarStartDate: '2026-05-09',
  antarEndDate: '2028-08-14',
  mode: 'western',
};
const RESULT = {
  pratyantardasas: [
    { planet: 'North Node', startDate: '2026-05-09', endDate: '2026-09-10' },
  ],
};
const PATH = '/api/v1/vedic/pratyantardasha';

describe('Astara Pratyantardasha HTTP contract', () => {
  let app;
  const originalFetch = global.fetch;
  let birthData;
  let accountLanguage;
  let accessMode;
  const rows = new Map();
  const em = {
    findOne: jest.fn(),
    fork: jest.fn(),
    transactional: jest.fn(async (work) => work(em)),
    upsert: jest.fn(async (_entity, row) => rows.set(row.cacheKey, row)),
    nativeDelete: jest.fn(async (_entity, where) => {
      for (const [key, row] of rows) {
        if (
          row.userId === where.userId &&
          row.language !== where.$or[0].language.$ne
        )
          rows.delete(key);
      }
    }),
  };
  em.fork.mockReturnValue(em);

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [VedicDashaController],
      providers: [
        VedicRestClient,
        VedicDashaService,
        VedicPeriodCacheService,
        { provide: EntityManager, useValue: em },
        {
          provide: 'APP_CONFIG',
          useValue: {
            vedic: {
              restBaseUrl: 'http://core.test/api/v1',
              partnerApiKey: 'sk_partner_test',
              restTimeoutMs: 1000,
            },
          },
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
          if (
            context.switchToHttp().getRequest().headers.authorization !==
            'Bearer user-test-token'
          ) {
            throw new UnauthorizedException();
          }
          context.switchToHttp().getRequest().user = {
            userId: 'user-1',
            language: Language.EN,
          };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    app.useGlobalFilters(
      new AllExceptionsFilter(
        { error: jest.fn(), warn: jest.fn() },
        { translate: (key) => key },
      ),
    );
    await app.init();
  });

  beforeEach(() => {
    birthData = { birthTime: '10:30:00', timeVerified: true };
    accountLanguage = Language.EN;
    accessMode = 'life_map';
    rows.clear();
    em.findOne.mockReset().mockImplementation(async (entity, where) => {
      if (entity === BirthData) return birthData;
      if (entity === User)
        return {
          id: 'user-1',
          deletionState: 'active',
          language: accountLanguage,
          accessMode,
        };
      const row = rows.get(where.cacheKey);
      return row &&
        row.userId === where.userId &&
        row.language === where.language &&
        row.expiresAt > where.expiresAt.$gt
        ? row
        : null;
    });
    global.fetch = jest
      .fn()
      .mockResolvedValue({ ok: true, json: async () => RESULT });
  });

  afterAll(async () => {
    await app?.close();
    global.fetch = originalFetch;
  });

  it.each([
    ['journal', 'journal', { timeVerified: true }],
    ['unverified', 'life_map', { timeVerified: false }],
    ['missing birth time', 'life_map', { birthTime: undefined }],
  ])(
    'blocks a %s account before returning previously cached personalized cycles',
    async (_label, mode, overrides) => {
      birthData = {
        chartId: 'owned-chart',
        birthTime: '10:30:00',
        timeVerified: true,
        chartResultExpiresAt: new Date(Date.now() + 86_400_000),
      };
      const compute = () =>
        request(app.getHttpServer())
          .post(PATH)
          .set('Authorization', 'Bearer user-test-token')
          .send(BODY);
      await compute().expect(200);
      expect(rows.size).toBe(1);
      accessMode = mode;
      Object.assign(birthData, overrides);
      em.findOne.mockClear();
      const response = await compute().expect(401);
      expect(response.body.error.code).toBe('AUTH-003');
      expect(global.fetch).toHaveBeenCalledTimes(1);
      expect(
        em.findOne.mock.calls.every(
          ([entity]) => entity === User || entity === BirthData,
        ),
      ).toBe(true);
    },
  );

  it('publishes body mode inference without a universal default and body language choices', () => {
    const document = SwaggerModule.createDocument(
      app,
      new DocumentBuilder().build(),
    );
    const schema = document.components.schemas.PratyantardashaDto;
    expect(schema.properties.mode.enum).toEqual(['vedic', 'western']);
    expect(schema.properties.mode).not.toHaveProperty('default');
    expect(schema.properties.language.enum).toEqual(
      expect.arrayContaining(['en', 'vi']),
    );
  });

  it('returns core periods in the first-party envelope and keeps the partner key on the server', async () => {
    const response = await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send(BODY)
      .expect(200);
    expect(response.body).toEqual({
      success: true,
      message: 'OK',
      data: RESULT,
    });
    expect(global.fetch).toHaveBeenCalledWith(
      'http://core.test/api/v1/partner/dasha/pratyantardasha',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_partner_test',
        }),
        body: JSON.stringify(BODY),
      }),
    );
  });

  it('uses only the authenticated user saved chart and falls back to the stored account language when body language is omitted', async () => {
    const meaning = {
      en: '## Focus\nUse your natal strengths.',
      vi: '## Trọng tâm\nPhát huy thế mạnh lá số của bạn.',
    };
    const result = {
      pratyantardasas: [{ ...RESULT.pratyantardasas[0], meaning }],
    };
    birthData = {
      birthTime: '10:30:00',
      timeVerified: true,
      chartId: 'owned-chart',
      chartResultExpiresAt: new Date('2026-11-01T00:00:00Z'),
    };
    global.fetch.mockResolvedValue({ ok: true, json: async () => result });

    const response = await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .set('Accept-Language', Language.VI)
      .send(BODY)
      .expect(200);

    expect(em.findOne).toHaveBeenCalledWith(
      BirthData,
      { ownerUserId: 'user-1' },
      {
        fields: [
          'chartId',
          'chartResultExpiresAt',
          'birthTime',
          'timeVerified',
        ],
      },
    );
    expect(JSON.parse(global.fetch.mock.calls[0][1].body)).toEqual({
      ...BODY,
      chartId: 'owned-chart',
    });
    expect(response.body.data).toEqual({
      pratyantardasas: [
        { ...RESULT.pratyantardasas[0], meaning: { en: meaning.en } },
      ],
    });
    expect(em.findOne).toHaveBeenCalledWith(
      User,
      { id: 'user-1' },
      { fields: ['language', 'accessMode'] },
    );
  });

  it('preserves the legacy request when the birth record has no chart', async () => {
    birthData = {
      birthTime: '10:30:00',
      timeVerified: true,
      chartId: undefined,
    };
    const { mode, ...legacyBody } = BODY;

    await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send(legacyBody)
      .expect(200);

    expect(JSON.parse(global.fetch.mock.calls[0][1].body)).toEqual({
      ...legacyBody,
      mode: 'vedic',
    });
  });

  it('preserves bilingual stateless responses when body language is set but no saved chart exists', async () => {
    const meaning = { en: 'Shared meaning', vi: 'Ý nghĩa chung' };
    const result = {
      pratyantardasas: [{ ...RESULT.pratyantardasas[0], meaning }],
    };
    global.fetch.mockResolvedValue({ ok: true, json: async () => result });
    const response = await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .set('Accept-Language', Language.EN)
      .send({ ...BODY, language: Language.VI })
      .expect(200);
    expect(response.body.data).toEqual(result);
    expect([...rows.values()]).toEqual([
      expect.objectContaining({ userId: null, language: null, result }),
    ]);
  });

  it('leaves mode omitted so Core infers it from the authenticated user saved chart', async () => {
    birthData = {
      birthTime: '10:30:00',
      timeVerified: true,
      chartId: 'owned-chart',
    };
    const { mode, ...body } = BODY;

    await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send(body)
      .expect(200);

    const upstreamBody = JSON.parse(global.fetch.mock.calls[0][1].body);
    expect(upstreamBody).toEqual({ ...body, chartId: 'owned-chart' });
    expect(upstreamBody).not.toHaveProperty('mode');
  });

  it('returns saved localized periods while fresh and synchronously refreshes after expiry', async () => {
    birthData = {
      birthTime: '10:30:00',
      timeVerified: true,
      chartId: 'owned-chart',
      chartResultExpiresAt: new Date('2026-11-01T00:00:00Z'),
    };
    const meaning = { en: 'Natal meaning', vi: 'Ý nghĩa lá số' };
    const result = {
      pratyantardasas: [{ ...RESULT.pratyantardasas[0], meaning }],
    };
    global.fetch.mockResolvedValue({ ok: true, json: async () => result });
    const compute = () =>
      request(app.getHttpServer())
        .post(PATH)
        .set('Authorization', 'Bearer user-test-token')
        .send(BODY)
        .expect(200);

    const english = {
      pratyantardasas: [
        { ...RESULT.pratyantardasas[0], meaning: { en: meaning.en } },
      ],
    };
    expect((await compute()).body.data).toEqual(english);
    expect((await compute()).body.data).toEqual(english);
    expect(global.fetch).toHaveBeenCalledTimes(1);
    for (const row of rows.values()) row.expiresAt = new Date(0);
    const refreshed = {
      pratyantardasas: [
        {
          ...result.pratyantardasas[0],
          meaning: { ...meaning, en: 'Refreshed natal meaning' },
        },
      ],
    };
    global.fetch.mockResolvedValue({ ok: true, json: async () => refreshed });
    const refreshedEnglish = {
      pratyantardasas: [
        {
          ...RESULT.pratyantardasas[0],
          meaning: { en: 'Refreshed natal meaning' },
        },
      ],
    };
    expect((await compute()).body.data).toEqual(refreshedEnglish);
    expect((await compute()).body.data).toEqual(refreshedEnglish);
    expect(global.fetch).toHaveBeenCalledTimes(2);
  });

  it('refetches and replaces the single locale on body language switches and ignores a conflicting header', async () => {
    birthData = {
      birthTime: '10:30:00',
      timeVerified: true,
      chartId: 'owned-chart',
      chartResultExpiresAt: new Date('2026-11-01T00:00:00Z'),
    };
    const meaning = { en: 'Natal meaning', vi: 'Ý nghĩa lá số' };
    global.fetch.mockResolvedValue({
      ok: true,
      json: async () => ({
        pratyantardasas: [{ ...RESULT.pratyantardasas[0], meaning }],
      }),
    });
    const compute = (language) =>
      request(app.getHttpServer())
        .post(PATH)
        .set('Authorization', 'Bearer user-test-token')
        .set(
          'Accept-Language',
          language === Language.VI ? Language.EN : Language.VI,
        )
        .send({ ...BODY, language })
        .expect(200);
    for (const [language, expectedCalls] of [
      [Language.VI, 1],
      [Language.VI, 1],
      [Language.EN, 2],
      [Language.EN, 2],
      [Language.VI, 3],
    ]) {
      const response = await compute(language);
      const localized = {
        pratyantardasas: [
          {
            ...RESULT.pratyantardasas[0],
            meaning: { [language]: meaning[language] },
          },
        ],
      };
      expect(response.body.data).toEqual(localized);
      expect(global.fetch).toHaveBeenCalledTimes(expectedCalls);
      expect([...rows.values()]).toEqual([
        expect.objectContaining({ language, result: localized }),
      ]);
    }
    expect(accountLanguage).toBe(Language.EN);
  });

  it.each(['vedic', 'western'])(
    'uses the body mode %s while selecting body language',
    async (mode) => {
      birthData = {
        birthTime: '10:30:00',
        timeVerified: true,
        chartId: 'owned-chart',
      };
      const meaning = { en: 'Natal meaning', vi: 'Ý nghĩa lá số' };
      global.fetch.mockResolvedValue({
        ok: true,
        json: async () => ({
          pratyantardasas: [{ ...RESULT.pratyantardasas[0], meaning }],
        }),
      });
      const response = await request(app.getHttpServer())
        .post(PATH)
        .set('Authorization', 'Bearer user-test-token')
        .set('Accept-Language', Language.EN)
        .send({ ...BODY, mode, language: Language.VI })
        .expect(200);
      expect(JSON.parse(global.fetch.mock.calls[0][1].body)).toEqual({
        ...BODY,
        mode,
        chartId: 'owned-chart',
      });
      expect(response.body.data).toEqual({
        pratyantardasas: [
          { ...RESULT.pratyantardasas[0], meaning: { vi: meaning.vi } },
        ],
      });
    },
  );

  it('invalidates personalized periods when the saved chart snapshot changes', async () => {
    birthData = {
      birthTime: '10:30:00',
      timeVerified: true,
      chartId: 'owned-chart',
      chartResultExpiresAt: new Date('2026-11-01T00:00:00Z'),
    };
    await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send(BODY)
      .expect(200);
    birthData = {
      birthTime: '10:30:00',
      timeVerified: true,
      ...birthData,
      chartResultExpiresAt: new Date('2026-11-02T00:00:00Z'),
    };
    await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send(BODY)
      .expect(200);
    expect(global.fetch).toHaveBeenCalledTimes(2);
    expect(rows.size).toBe(2);
  });

  it.each([
    { antarPlanet: 'Pluto' },
    { antarPlanet: null },
    { antarStartDate: '2026-02-30' },
    { antarEndDate: null },
    { mode: 'unknown' },
    { language: 'fr' },
    { language: 'VI' },
    { chartId: 'unexpected' },
  ])('rejects invalid input %j before calling core', async (overrides) => {
    const response = await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send({ ...BODY, ...overrides })
      .expect(400);
    expect(response.body.error.code).toBe('VAL-001');
    expect(global.fetch).not.toHaveBeenCalled();
    expect(em.findOne).not.toHaveBeenCalled();
  });

  it('requires the end-user JWT', async () => {
    await request(app.getHttpServer()).post(PATH).send(BODY).expect(401);
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it.each([
    [400, 400, 'VAL-001'],
    [429, 429, 'QUOTA-001'],
    [401, 502, 'SRV-001'],
    [503, 502, 'SRV-001'],
    [504, 504, 'SRV-001'],
  ])(
    'maps upstream %s to HTTP %s with code %s',
    async (upstreamStatus, status, code) => {
      global.fetch.mockResolvedValue({
        ok: false,
        status: upstreamStatus,
        text: async () => JSON.stringify({ error: 'Upstream failure', code }),
      });
      const response = await request(app.getHttpServer())
        .post(PATH)
        .set('Authorization', 'Bearer user-test-token')
        .send(BODY)
        .expect(status);
      expect(response.body.success).toBe(false);
      expect(response.body.error.code).toBe(code);
    },
  );
});
