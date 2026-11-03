// @ts-nocheck
import { jest } from '@jest/globals';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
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
import { VedicBasicInfoService } from '@/modules/vedic/services/vedic-basic-info.service';

const PATH = '/api/v1/vedic/basic-info';
const GROUPS = ['houses', 'signs', 'planets', 'mansions'];
const CONTEXTS = ['vedic', 'western'].flatMap((mode) =>
  ['en', 'vi', 'de', 'es', 'fr', 'hi', 'ja', 'ko', 'nl', 'pl', 'pt', 'ru', 'th', 'tr', 'zh', 'it', 'ar', 'id'].map((language) => [mode, language]),
);
const SOURCES = Object.fromEntries(
  CONTEXTS.map(([mode, language]) => [
    `${mode}:${language}`,
    JSON.parse(
      readFileSync(
        join(process.cwd(), 'src', 'i18n', language, `basic-info-${mode}.json`),
        'utf8',
      ),
    ),
  ]),
);
const MANSION_DISPLAY_NAMES = [
  'Ashwini (Healing & Renewal)',
  'Bharani (Bearing & Transformation)',
  'Krittika (Cutting & Purification)',
  'Rohini (Growth & Fertility)',
  'Mrigashira (Seeking & Discovery)',
  'Ardra (Storm & Transformation)',
  'Punarvasu (Renewal & Return)',
  'Pushya (Nourishment & Growth)',
  'Ashlesha (Embrace & Binding)',
  'Magha (Royalty & Ancestry)',
  'Purva Phalguni (Pleasure & Creativity)',
  'Uttara Phalguni (Partnership & Commitment)',
  'Hasta (Skill & Craftsmanship)',
  'Chitra (Beauty & Brilliance)',
  'Swati (Independence & Freedom)',
  'Vishakha (Ambition & Achievement)',
  'Anuradha (Friendship & Devotion)',
  'Jyeshtha (Leadership & Authority)',
  'Mula (Roots & Origins)',
  'Purva Ashadha (Determination & Victory)',
  'Uttara Ashadha (Endurance & Triumph)',
  'Shravana (Listening & Learning)',
  'Dhanishta (Wealth & Rhythm)',
  'Shatabhisha (Healing & Mystery)',
  'Purva Bhadrapada (Intensity & Transformation)',
  'Uttara Bhadrapada (Depth & Wisdom)',
  'Revati (Prosperity & Protection)',
];

function expectedItems(mode, language, group, ids) {
  const entries = SOURCES[`${mode}:${language}`][group];
  return [...new Set(ids ?? Object.keys(entries))].map((id) => {
    const item = entries[id];
    return {
      id: group === 'planets' ? id : Number(id),
      name: item.name,
      meaning: item.meaning,
      ...(group === 'mansions'
        ? {
            segments: Object.entries(item.segments).map(
              ([number, meaning]) => ({
                number: Number(number),
                meaning,
              }),
            ),
          }
        : {}),
    };
  });
}

describe('Astara basic info HTTP contract', () => {
  let app;
  let service;
  let i18n;
  const originalFetch = global.fetch;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [I18nModule],
      controllers: [VedicBasicInfoController],
      providers: [
        VedicBasicInfoService,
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
    service = moduleRef.get(VedicBasicInfoService);
    i18n = moduleRef.get(I18nService);
    app = moduleRef.createNestApplication();
    configureApp(app);
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    app.useGlobalFilters(
      new AllExceptionsFilter({ error: jest.fn(), warn: jest.fn() }, i18n),
    );
    await app.init();
  });

  beforeEach(() => {
    global.fetch = jest
      .fn()
      .mockRejectedValue(new TypeError('Core is offline'));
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

  it('resolves each source catalog per request without cross-language pollution', async () => {
    const translate = jest.spyOn(i18n, 'translate');
    const catalogReads = () =>
      translate.mock.calls.filter(([key]) => key.startsWith('basic-info-'));
    for (const [mode, language] of CONTEXTS) {
      const { body } = await get('houses', `mode=${mode}`)
        .set('Accept-Language', language)
        .expect(200);
      expect(body.data.items).toEqual(expectedItems(mode, language, 'houses'));
      const reads = catalogReads().length;
      await get('houses', `mode=${mode}&ids=1,4`)
        .set('Accept-Language', language)
        .expect(200);
      await get('planets', `mode=${mode}`)
        .set('Accept-Language', language)
        .expect(200);
      expect(catalogReads()).toHaveLength(reads + 2);
    }
    expect(catalogReads()).toHaveLength(CONTEXTS.length * 3);
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it.each(CONTEXTS)(
    'preserves Sanskrit mansion names with localized meanings in %s/%s',
    async (mode, language) => {
      const { body } = await get('mansions', `mode=${mode}`)
        .set('Accept-Language', language)
        .expect(200);
      const names = body.data.items.map((item) => item.name);
      expect(names).toHaveLength(27);
      for (const [index, name] of names.entries()) {
        const english = MANSION_DISPLAY_NAMES[index];
        const canonical = english.slice(0, english.indexOf(' ('));
        expect(name.startsWith(`${canonical} (`)).toBe(true);
        expect(name).toMatch(/\([^()]+ & [^()]+\)$/);
        expect(name).toBe(SOURCES[`vedic:${language}`].mansions[index + 1].name);
        expect(name).toBe(SOURCES[`western:${language}`].mansions[index + 1].name);
        if (language === 'en') expect(name).toBe(english);
        else expect(name).not.toBe(english);
      }
    },
  );

  it.each(
    CONTEXTS.flatMap(([mode, language]) =>
      GROUPS.map((group) => [mode, language, group]),
    ),
  )(
    'serves the complete %s/%s/%s source locally while Core is offline',
    async (mode, language, group) => {
      const { body } = await get(group, `mode=${mode}`)
        .set('Accept-Language', language)
        .expect(200);
      expect(body).toEqual({
        success: true,
        message: 'OK',
        data: { mode, language, items: expectedItems(mode, language, group) },
      });
      expect(global.fetch).not.toHaveBeenCalled();
      expect(JSON.stringify(body)).not.toContain('sk_basic_info_partner');
    },
  );

  it.each(GROUPS)(
    'filters %s by CSV IDs, removes duplicates and preserves first appearance order',
    async (group) => {
      const ids = group === 'planets' ? ['rahu', 'ketu', 'rahu'] : [4, 1, 4];
      const { body } = await get(group, `mode=western&ids=${ids.join(',')}`)
        .set('Accept-Language', 'vi')
        .expect(200);
      expect(body.data.items).toEqual(
        expectedItems('western', 'vi', group, ids),
      );
      expect(global.fetch).not.toHaveBeenCalled();
    },
  );

  it.each(GROUPS)(
    'accepts repeated and mixed array IDs on %s',
    async (group) => {
      const ids = group === 'planets' ? ['moon', 'sun', 'moon'] : [4, 1, 4];
      const { body } = await get(
        group,
        `mode=vedic&ids=${ids[0]}&ids=${ids[1]}, ${ids[2]}`,
      ).expect(200);
      expect(body.data.items).toEqual(expectedItems('vedic', 'en', group, ids));
    },
  );

  it('does not let a filtered request replace the complete source catalog', async () => {
    await get('houses', 'mode=vedic&ids=12,1').expect(200);
    const { body } = await get('houses', 'mode=vedic').expect(200);
    expect(body.data.items).toEqual(expectedItems('vedic', 'en', 'houses'));
  });

  it.each([
    ['vi', 'en', 'vi'],
    ['en', 'vi', 'en'],
    ['invalid', 'vi', 'vi'],
    [undefined, 'vi-VN', 'vi'],
    [undefined, 'vi, en;q=0.8', 'vi'],
    [undefined, 'fr', 'fr'],
    ['ja', 'en', 'ja'],
    [undefined, 'xx', 'en'],
    [undefined, undefined, 'en'],
  ])(
    'resolves user language %s before request language %s to %s',
    async (profile, header, expected) => {
      const call = get('houses');
      if (profile) call.set('x-test-language', profile);
      if (header) call.set('Accept-Language', header);
      const { body } = await call.expect(200);
      expect(body.data.language).toBe(expected);
      expect(body.data.items).toEqual(
        expectedItems('western', expected, 'houses', [4, 1]),
      );
      expect(global.fetch).not.toHaveBeenCalled();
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
  ])('rejects invalid %s query: %s', async (group, query) => {
    const { body } = await get(group, query).expect(400);
    expect(body.error.code).toBe('VAL-001');
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it('requires an authenticated app user', async () => {
    await request(app.getHttpServer())
      .get(`${PATH}/houses?mode=vedic`)
      .expect(401);
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it('lets an unexpected internal failure reach the global filter', async () => {
    jest.spyOn(service, 'getCatalog').mockImplementation(() => {
      throw new Error('private internal failure');
    });
    const { body } = await get('houses').expect(500);
    expect(body.error.code).toBe('SRV-001');
    expect(JSON.stringify(body)).not.toContain('private internal failure');
  });

  it('documents four local routes with the unchanged app envelope and required mode', () => {
    const document = SwaggerModule.createDocument(
      app,
      new DocumentBuilder().build(),
    );
    for (const group of GROUPS) {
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
      expect(operation.responses['502']).toBeUndefined();
      expect(operation.responses['504']).toBeUndefined();
      expect(operation.summary).not.toContain('core-vedic');
    }
  });
});
