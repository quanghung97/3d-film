// @ts-nocheck
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';

describe('Users — config (e2e)', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('GET /api/v1/config/app (no JWT) → 200 documented shape', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/config/app')
      .expect(200);

    expect(res.body.data).toEqual({
      default_language: 'en',
      min_app_version: '1.0.0',
      feature_flags: {},
    });
  });
});
