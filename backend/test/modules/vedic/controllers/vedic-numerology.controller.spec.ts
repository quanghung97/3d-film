// @ts-nocheck
import { jest } from '@jest/globals';
import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { AllExceptionsFilter } from '@common/filters';
import { TransformInterceptor } from '@common/interceptors';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { VedicNumerologyController } from '@/modules/vedic/controllers/vedic-numerology.controller';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';

const PATH = '/api/v1/vedic/numerology';
const DATE = { day: 23, month: 8, year: 1989 };
const BODY = { ...DATE, mode: 'western', language: 'vi' };
const NUMBER = {
  title: 'Số ngày sinh',
  digit: 5,
  rawValue: 23,
  planet: 'Mercury',
  planetLabel: 'Sao Thủy',
  meaning: 'Ý nghĩa',
  sections: [
    { id: 'meaning', title: 'Ý nghĩa', paragraphs: ['Một góc nhìn.'] },
    { id: 'strengths', title: 'Điểm mạnh', items: ['Linh hoạt'] },
    {
      id: 'attributes',
      title: 'Chỉ số',
      metrics: [{ id: 'career', label: 'Sự nghiệp', value: 8 }],
    },
  ],
};
const RESULT = {
  mode: 'western',
  language: 'vi',
  birth: NUMBER,
  life: { ...NUMBER, title: 'Số đường đời', digit: 4 },
  weekday: {
    title: 'Ngày sinh trong tuần',
    weekday: 'Wednesday',
    weekdayLabel: 'Thứ Tư',
    planet: 'Mercury',
    planetLabel: 'Sao Thủy',
    sections: NUMBER.sections,
  },
};

describe('Lifelight Numerology HTTP contract', () => {
  let app;
  const originalFetch = global.fetch;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [VedicNumerologyController],
      providers: [
        VedicRestClient,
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
    global.fetch = jest.fn().mockResolvedValue({
      ok: true,
      status: 201,
      json: async () => RESULT,
    });
  });

  afterAll(async () => {
    await app?.close();
    global.fetch = originalFetch;
  });

  function calculate(body = BODY) {
    return request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send(body);
  }

  it('returns localized sections unchanged in the first-party envelope', async () => {
    const response = await calculate().set('Accept-Language', 'en').expect(200);
    expect(response.body).toEqual({
      success: true,
      message: 'OK',
      data: RESULT,
    });
    expect(response.body.data).not.toHaveProperty('name');
    expect(global.fetch).toHaveBeenCalledWith(
      'http://core.test/api/v1/partner/numerology',
      expect.objectContaining({
        method: 'POST',
        headers: {
          Authorization: 'Bearer sk_partner_test',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(BODY),
        signal: expect.any(AbortSignal),
      }),
    );
  });

  it.each([undefined, null, '', '   '])(
    'allows an optional name %j without sending a name to core',
    async (fullName) => {
      await calculate({ ...BODY, fullName }).expect(200);
      expect(JSON.parse(global.fetch.mock.calls[0][1].body)).toEqual(BODY);
    },
  );

  it.each([
    ['Tran Quang Hung', 'Tran Quang Hung'],
    ['  Đặng Thị Hồng  ', 'Dang Thi Hong'],
    ["Đỗ-Anh O'Neil", "Do-Anh O'Neil"],
  ])(
    'normalizes %s for the provider and preserves the name result',
    async (name, expected) => {
      global.fetch.mockResolvedValue({
        ok: true,
        json: async () => ({ ...RESULT, name: { ...NUMBER, title: 'Số tên' } }),
      });
      const response = await calculate({ ...BODY, fullName: name }).expect(200);
      expect(JSON.parse(global.fetch.mock.calls[0][1].body)).toEqual({
        ...BODY,
        fullName: expected,
      });
      expect(response.body.data.name.title).toBe('Số tên');
    },
  );

  it.each([{}, { mode: null, language: null }])(
    'defaults mode and body language with optional values %j',
    async (options) => {
      await calculate({ ...DATE, ...options })
        .set('Accept-Language', 'vi')
        .expect(200);
      expect(JSON.parse(global.fetch.mock.calls[0][1].body)).toEqual({
        ...DATE,
        mode: 'vedic',
        language: 'en',
      });
    },
  );

  it.each([
    { day: 0 },
    { day: 32 },
    { day: 1.5 },
    { day: '23' },
    { day: null },
    { month: 0 },
    { month: 13 },
    { year: 1899 },
    { year: 2101 },
    { year: undefined },
    { mode: 'unknown' },
    { mode: ['vedic'] },
    { language: 'fr' },
    { language: ['vi'] },
    { language: 1 },
    { fullName: 123 },
    { fullName: [] },
    { fullName: {} },
    { fullName: '名字' },
    { fullName: '---' },
    { fullName: '\u0301' },
    { system: 'vedic' },
    { customerId: 'unexpected' },
  ])('rejects invalid input %j before calling core', async (overrides) => {
    const response = await calculate({ ...BODY, ...overrides }).expect(400);
    expect(response.body.error.code).toBe('VAL-001');
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it('requires the end-user JWT', async () => {
    await request(app.getHttpServer()).post(PATH).send(BODY).expect(401);
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it.each([
    [400, 400, 'VAL-001'],
    [429, 429, 'QUOTA-001'],
    [401, 502, 'SRV-001'],
    [403, 502, 'SRV-001'],
    [500, 502, 'SRV-001'],
    [503, 502, 'SRV-001'],
    [504, 504, 'SRV-001'],
  ])(
    'maps upstream %s to HTTP %s with code %s',
    async (upstream, status, code) => {
      global.fetch.mockResolvedValue({
        ok: false,
        status: upstream,
        text: async () =>
          JSON.stringify({ error: 'Sensitive upstream details', code }),
      });
      const response = await calculate().expect(status);
      expect(response.body.success).toBe(false);
      expect(response.body.error.code).toBe(code);
      expect(JSON.stringify(response.body)).not.toContain(
        'Sensitive upstream details',
      );
      expect(JSON.stringify(response.body)).not.toContain('sk_partner_test');
    },
  );

  it.each([
    [Object.assign(new Error('Deadline'), { name: 'TimeoutError' }), 504],
    [new Error('Connection refused'), 502],
  ])('maps fetch failure %s to HTTP %s', async (error, status) => {
    global.fetch.mockRejectedValue(error);
    const response = await calculate().expect(status);
    expect(response.body.error.code).toBe('SRV-001');
  });
});
