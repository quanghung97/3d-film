// @ts-nocheck
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from './../src/app.module';
import { configureApp } from './../src/app.setup';

describe('App bootstrap (e2e)', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();

    // Apply the same bootstrap as production (main.ts) via the shared helper.
    configureApp(app);

    await app.init();
  });

  it('GET /api/v1/health → 200 { status: "ok" }', () => {
    return request(app.getHttpServer())
      .get('/api/v1/health')
      .expect(200)
      .expect({ status: 'ok' });
  });

  it('GET /api/v1/docs-json → 200 (Swagger JSON served)', () => {
    return request(app.getHttpServer()).get('/api/v1/docs-json').expect(200);
  });

  afterAll(async () => {
    await app.close();
  });
});
