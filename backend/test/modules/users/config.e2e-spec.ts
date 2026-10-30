// @ts-nocheck
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import request from 'supertest';

import { appConfigFactory } from '@/config/app.config';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import { ConfigController } from '@/modules/users/controllers/config.controller';
import { UsersService } from '@/modules/users/services/users.service';

describe('Public bootstrap config (HTTP)', () => {
  it.each([
    [{}, 'en', '1.0.0'],
    [{ DEFAULT_LANGUAGE: 'vi', MIN_APP_VERSION: '2.3.0' }, 'vi', '2.3.0'],
  ])(
    'serves bootstrap configuration without a JWT: %j',
    async (env, language, version) => {
      const moduleRef = await Test.createTestingModule({
        controllers: [ConfigController],
        providers: [
          UsersService,
          { provide: EntityManager, useValue: {} },
          { provide: ENTITLEMENT_READER, useValue: {} },
          {
            provide: 'APP_CONFIG',
            useValue: appConfigFactory({ get: (key) => env[key] }),
          },
        ],
      }).compile();
      const app = moduleRef.createNestApplication();
      app.setGlobalPrefix('api/v1');
      await app.init();

      try {
        await request(app.getHttpServer())
          .get('/api/v1/config/app')
          .expect(200)
          .expect({
            default_language: language,
            min_app_version: version,
            feature_flags: {},
          });
      } finally {
        await app.close();
      }
    },
  );
});
