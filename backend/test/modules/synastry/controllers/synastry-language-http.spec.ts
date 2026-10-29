// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import request from 'supertest';
import { configureApp } from '@/app.setup';
import { I18nModule } from '@/i18n/i18n.module';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { SynastryController } from '@/modules/synastry/controllers/synastry.controller';
import { SynastryService } from '@/modules/synastry/services/synastry.service';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryStreamService } from '@/modules/synastry/services/synastry-stream.service';

// Exercises the actual HTTP locale middleware plus the authenticated controller;
// all persistence, billing and Core calls remain outside this controlled harness.
describe('Synastry HTTP content-language audit', () => {
  let app;
  let accountLanguage;
  const validBody = {
    profileId: 'fixture-partner',
    relationshipIntent: 'love',
    readingVoice: 'beginner_friendly',
  };
  const sendTurn = jest
    .fn()
    .mockResolvedValue({ id: 'fixture-turn', status: 'pending' });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [I18nModule],
      controllers: [SynastryController],
      providers: [
        { provide: SynastryService, useValue: { sendTurn } },
        { provide: SynastryWalletService, useValue: {} },
        { provide: SynastryStreamService, useValue: {} },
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
          context.switchToHttp().getRequest().user = {
            userId: 'fixture-user',
            language: accountLanguage,
          };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  beforeEach(() => {
    sendTurn.mockClear();
  });

  it.each([
    ['vi', 'en', 'en'],
    ['en', 'vi', 'vi'],
    ['vi-VN', undefined, 'vi'],
    ['vi-VN', 'unsupported', 'vi'],
    ['fr', undefined, 'fr'],
    ...['en', 'es', 'fr', 'zh', 'ja', 'ko', 'vi'].map((language) => [
      'en',
      language,
      language,
    ]),
    [undefined, undefined, 'en'],
  ])(
    'without body language, header %s with JWT %s still selects %s',
    async (header, saved, expected) => {
      accountLanguage = saved;
      const turnRequest = request(app.getHttpServer()).post('/api/v1/synastry');
      if (header !== undefined) turnRequest.set('Accept-Language', header);
      await turnRequest.send(validBody).expect(202);
      expect(sendTurn).toHaveBeenCalledTimes(1);
      expect(sendTurn).toHaveBeenCalledWith(
        'fixture-user',
        expect.objectContaining(validBody),
        expected,
      );
    },
  );

  it.each([
    ['vi', 'en', 'en'],
    ['en', 'vi', 'vi'],
  ])(
    'body language %s overrides JWT %s and conflicting header %s',
    async (language, saved, header) => {
      accountLanguage = saved;
      await request(app.getHttpServer())
        .post('/api/v1/synastry')
        .set('Accept-Language', header)
        .send({ ...validBody, language })
        .expect(202);
      expect(sendTurn).toHaveBeenCalledTimes(1);
      expect(sendTurn).toHaveBeenCalledWith(
        'fixture-user',
        expect.objectContaining({ ...validBody, language }),
        language,
      );
    },
  );

  it.each(['xx', '', 'VI', 'vi-VN', ['vi', 'en'], { language: 'vi' }, 1])(
    'rejects invalid body language %j before calling the service',
    async (language) => {
      accountLanguage = 'en';
      const response = await request(app.getHttpServer())
        .post('/api/v1/synastry')
        .set('Accept-Language', 'vi')
        .send({ ...validBody, language })
        .expect(400);
      expect(response.body.code).toBe('VAL-001');
      expect(sendTurn).not.toHaveBeenCalled();
    },
  );
});
