// @ts-nocheck
import { jest } from '@jest/globals';
import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import { SwaggerModule, DocumentBuilder } from '@nestjs/swagger';
import { I18nService } from 'nestjs-i18n';
import request from 'supertest';
import { configureApp } from '@/app.setup';
import { I18nModule } from '@/i18n/i18n.module';
import { AllExceptionsFilter } from '@common/filters';
import { TransformInterceptor } from '@common/interceptors';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { VedicBasicInfoController } from '@/modules/vedic/controllers/vedic-basic-info.controller';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';

const PATH = '/api/v1/vedic/basic-info';
const RESULT = {
  mode: 'western',
  language: 'vi',
  items: [
    { id: 4, name: 'Nhà 4', meaning: 'Cội nguồn và mái ấm.' },
    { id: 1, name: 'Nhà 1', meaning: 'Bản sắc và cách thể hiện.' },
  ],
};

describe('LifeLight basic info HTTP contract', () => {
  let app;
  let client;
  const originalFetch = global.fetch;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [I18nModule],
      controllers: [VedicBasicInfoController],
      providers: [
        VedicRestClient,
        {
          provide: 'APP_CONFIG',
          useValue: {
            vedic: {
              restBaseUrl: 'http://core.test/api/v1',
              partnerApiKey: 'sk_basic_info_partner',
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
          const req = context.switchToHttp().getRequest();
          if (req.headers.authorization !== 'Bearer user-test-token')
            throw new UnauthorizedException();
          req.user = {
            userId: 'user-test',
            language: req.headers['x-test-language'],
          };
          return true;
        },
      })
      .compile();
    client = moduleRef.get(VedicRestClient);
    app = moduleRef.createNestApplication();
    configureApp(app);
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    app.useGlobalFilters(
      new AllExceptionsFilter(
        { error: jest.fn(), warn: jest.fn() },
        moduleRef.get(I18nService),
      ),
    );
    await app.init();
  });

  beforeEach(() => {
    global.fetch = jest
      .fn()
      .mockResolvedValue({ ok: true, json: async () => RESULT });
  });
  afterEach(() => jest.restoreAllMocks());
  afterAll(async () => {
    await app?.close();
    global.fetch = originalFetch;
  });

  function get(group, query = 'mode=western&ids=4,1,4') {
    return request(app.getHttpServer())
      .get(`${PATH}/${group}?${query}`)
      .set('Authorization', 'Bearer user-test-token');
  }

  it.each(['houses', 'signs', 'mansions', 'planets'])(
    'forwards %s mode, CSV IDs and locale with a server-owned partner key',
    async (group) => {
      const ids = group === 'planets' ? 'rahu,ketu,rahu' : '4,1,4';
      const { body } = await get(group, `mode=western&ids=${ids}`)
        .set('Accept-Language', 'vi')
        .expect(200);
      expect(body).toEqual({ success: true, message: 'OK', data: RESULT });
      const [url, init] = global.fetch.mock.calls[0];
      const parsed = new URL(url);
      expect(parsed.pathname).toBe(`/api/v1/partner/basic-info/${group}`);
      expect(parsed.searchParams.get('mode')).toBe('western');
      expect(parsed.searchParams.get('ids')).toBe(ids);
      expect(init.headers).toEqual({
        Authorization: 'Bearer sk_basic_info_partner',
        'Accept-Language': 'vi',
      });
      expect(init.signal).toBeInstanceOf(AbortSignal);
      expect(JSON.stringify(body)).not.toContain('sk_basic_info_partner');
    },
  );

  it.each(['houses', 'signs', 'mansions'])(
    'accepts repeated array IDs on %s',
    async (group) => {
      await get(group, 'mode=vedic&ids=4&ids=1&ids=4').expect(200);
      expect(
        new URL(global.fetch.mock.calls[0][0]).searchParams.get('ids'),
      ).toBe('4,1,4');
    },
  );

  it('omits the ID filter when the entire catalog is requested', async () => {
    await get('planets', 'mode=vedic').expect(200);
    const url = new URL(global.fetch.mock.calls[0][0]);
    expect(url.searchParams.has('ids')).toBe(false);
    expect(url.searchParams.get('mode')).toBe('vedic');
  });

  it.each([
    ['vi', 'en', 'vi'],
    ['en', 'vi', 'en'],
    ['invalid', 'vi', 'vi'],
    [undefined, 'vi-VN', 'vi'],
    [undefined, 'vi, en;q=0.8', 'vi'],
    [undefined, 'fr', 'en'],
    [undefined, undefined, 'en'],
  ])(
    'resolves user language %s before request language %s to %s',
    async (profile, header, expected) => {
      const call = get('houses');
      if (profile) call.set('x-test-language', profile);
      if (header) call.set('Accept-Language', header);
      await call.expect(200);
      expect(global.fetch.mock.calls[0][1].headers['Accept-Language']).toBe(
        expected,
      );
    },
  );

  it.each([
    ['houses', ''],
    ['houses', 'mode=invalid'],
    ['houses', 'mode=vedic&mode=western'],
    ['houses', 'mode=vedic&ids='],
    ['houses', 'mode=vedic&ids=0'],
    ['houses', 'mode=vedic&ids=13'],
    ['houses', 'mode=vedic&ids=1,wrong'],
    ['houses', 'mode=vedic&ids=1.5'],
    ['houses', 'mode=vedic&ids=1,,2'],
    ['houses', 'mode=vedic&ids=1e0'],
    ['signs', 'mode=western&ids=13'],
    ['mansions', 'mode=vedic&ids=28'],
    ['planets', 'mode=vedic&ids=pluto'],
    ['planets', 'mode=vedic&ids=sun,'],
    ['planets', 'mode=vedic&ids=1'],
    ['houses', 'mode=vedic&unknown=1'],
  ])(
    'rejects invalid %s query before calling core: %s',
    async (group, query) => {
      const { body } = await get(group, query).expect(400);
      expect(body.error.code).toBe('VAL-001');
      expect(global.fetch).not.toHaveBeenCalled();
    },
  );

  it('requires an authenticated app user', async () => {
    await request(app.getHttpServer())
      .get(`${PATH}/houses?mode=vedic`)
      .expect(401);
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it.each([
    [400, 400, 'VAL-001'],
    [429, 429, 'QUOTA-001'],
    [401, 502, 'SRV-001'],
    [404, 502, 'SRV-001'],
    [500, 502, 'SRV-001'],
    [503, 502, 'SRV-001'],
  ])(
    'maps core HTTP %s to app HTTP %s/%s without leaking upstream detail',
    async (upstream, status, code) => {
      global.fetch.mockResolvedValue({
        ok: false,
        status: upstream,
        text: async () =>
          JSON.stringify({
            error: 'private upstream detail',
            code: 'UPSTREAM-PRIVATE',
          }),
      });
      const { body } = await get('houses').expect(status);
      expect(body.error.code).toBe(code);
      expect(JSON.stringify(body)).not.toContain('private upstream detail');
    },
  );

  it('maps a client deadline failure to HTTP 504', async () => {
    const timeoutError = new Error('Timed out');
    timeoutError.name = 'TimeoutError';
    global.fetch.mockRejectedValue(timeoutError);
    const { body } = await get('houses').expect(504);
    expect(body.error.code).toBe('SRV-001');
  });

  it('maps a failed upstream connection to HTTP 502', async () => {
    global.fetch.mockRejectedValue(new TypeError('Connection refused'));
    await get('houses').expect(502);
  });

  it('lets an unexpected internal failure reach the global filter', async () => {
    jest
      .spyOn(client, 'getBasicHouses')
      .mockRejectedValue(new Error('private internal failure'));
    const { body } = await get('houses').expect(500);
    expect(body.error.code).toBe('SRV-001');
    expect(JSON.stringify(body)).not.toContain('private internal failure');
  });

  it('documents four routes with the app envelope and required mode', () => {
    const document = SwaggerModule.createDocument(
      app,
      new DocumentBuilder().build(),
    );
    for (const group of ['houses', 'signs', 'planets', 'mansions']) {
      const operation = document.paths[`${PATH}/${group}`].get;
      expect(
        operation.parameters.find((parameter) => parameter.name === 'mode')
          .required,
      ).toBe(true);
      const schema =
        operation.responses['200'].content['application/json'].schema;
      expect(Object.keys(schema.properties).sort()).toEqual([
        'data',
        'message',
        'success',
      ]);
      expect(schema.properties.data.properties.items.type).toBe('array');
    }
  });
});
