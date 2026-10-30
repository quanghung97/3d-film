// @ts-nocheck
import 'reflect-metadata';
import { Writable } from 'node:stream';
import {
  Controller,
  ForbiddenException,
  Get,
  Injectable,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { APP_FILTER, APP_INTERCEPTOR } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import { InjectPinoLogger, LoggerModule, PinoLogger } from 'nestjs-pino';
import { I18nService } from 'nestjs-i18n';
import request from 'supertest';

import { AppException } from '@common/exceptions';
import { AllExceptionsFilter } from '@common/filters';
import { RequestLogContextInterceptor } from '@common/interceptors';
import { loggerConfigFactory } from '@/config/logger.config';

@Injectable()
class FixtureAuthGuard {
  canActivate(context) {
    const req = context.switchToHttp().getRequest();
    if (req.headers['x-fixture-user']) {
      req.user = { userId: req.headers['x-fixture-user'] };
    }
    if (req.headers['x-fixture-forbidden']) throw new ForbiddenException();
    return true;
  }
}

@Controller('trace-test')
@UseGuards(FixtureAuthGuard)
class TraceFixtureController {
  constructor(
    @InjectPinoLogger(TraceFixtureController.name)
    private readonly logger: PinoLogger,
  ) {}

  @Get(':kind')
  async handle(@Param('kind') kind, @Query('delay') delay) {
    await new Promise((resolve) => setTimeout(resolve, Number(delay) || 1));
    this.logger.info('trace-handler');
    if (kind === 'client') throw new AppException('VAL-001', 400);
    if (kind === 'server') throw new Error('private internal detail');
    return { ok: true };
  }
}

describe('Authenticated error log HTTP flow', () => {
  let app;
  const logs = [];
  const stream = new Writable({
    write(chunk, _encoding, done) {
      for (const line of chunk.toString().trim().split('\n')) {
        if (line) logs.push(JSON.parse(line));
      }
      done();
    },
  });
  const forRequest = (id) =>
    logs.filter((log) => log.req?.id === id || log.request_id === id);

  beforeAll(async () => {
    const { pinoHttp } = loggerConfigFactory({
      get: (key) => (key === 'NODE_ENV' ? 'production' : undefined),
    });
    const module = await Test.createTestingModule({
      imports: [LoggerModule.forRoot({ pinoHttp: [pinoHttp, stream] })],
      controllers: [TraceFixtureController],
      providers: [
        FixtureAuthGuard,
        { provide: APP_INTERCEPTOR, useClass: RequestLogContextInterceptor },
        { provide: APP_FILTER, useClass: AllExceptionsFilter },
        {
          provide: I18nService,
          useValue: { translate: () => 'Public error message' },
        },
      ],
    }).compile();
    app = module.createNestApplication({ logger: false });
    await app.init();
  });

  beforeEach(() => {
    logs.length = 0;
  });

  afterAll(async () => {
    await app.close();
  });

  it.each([
    ['client', 400, 'VAL-001'],
    ['server', 500, 'SRV-001'],
  ])(
    'tags handler, exception and automatic %s response logs',
    async (kind, status, code) => {
      const id = `error-${kind}`;
      const response = await request(app.getHttpServer())
        .get(`/trace-test/${kind}?userId=forged-user`)
        .set('x-request-id', id)
        .set('x-fixture-user', 'authenticated-user')
        .expect(status);

      const entries = forRequest(id);
      expect(entries.find((log) => log.msg === 'trace-handler').user_id).toBe(
        'authenticated-user',
      );
      expect(
        entries.find((log) => log.res?.statusCode === status).user_id,
      ).toBe('authenticated-user');
      expect(entries.find((log) => log.error_code === code)).toMatchObject({
        request_id: id,
        user_id: 'authenticated-user',
        method: 'GET',
        route: '/trace-test/:kind',
        status_code: status,
        error_code: code,
        level: status >= 500 ? 50 : 40,
      });
      expect(response.body.error.code).toBe(code);
      expect(JSON.stringify(response.body)).not.toMatch(
        /authenticated-user|forged-user|private internal detail|stack/,
      );
    },
  );

  it('isolates concurrent users and leaves public request logs without a user id', async () => {
    const calls = [
      ['concurrent-a', 'user-a', 15],
      ['concurrent-b', 'user-b', 1],
      ['concurrent-public', undefined, 5],
    ];
    await Promise.all(
      calls.map(([id, userId, delay]) => {
        const call = request(app.getHttpServer())
          .get(`/trace-test/ok?delay=${delay}&userId=forged-user`)
          .set('x-request-id', id);
        if (userId) call.set('x-fixture-user', userId);
        return call.expect(200);
      }),
    );
    for (const [id, userId] of calls) {
      const entries = forRequest(id);
      expect(entries.some((log) => log.msg === 'trace-handler')).toBe(true);
      expect(entries.some((log) => log.res?.statusCode === 200)).toBe(true);
      for (const log of entries) expect(log.user_id).toBe(userId);
    }
  });

  it('logs an authenticated guard rejection before interceptors run', async () => {
    await request(app.getHttpServer())
      .get('/trace-test/ok')
      .set('x-request-id', 'guard-rejection')
      .set('x-fixture-user', 'guard-user')
      .set('x-fixture-forbidden', '1')
      .expect(403);

    const entries = forRequest('guard-rejection');
    expect(entries.find((log) => log.error_code === 'AUTH-014')).toMatchObject({
      user_id: 'guard-user',
      request_id: 'guard-rejection',
      route: '/trace-test/:kind',
      status_code: 403,
      level: 40,
    });
    expect(entries.some((log) => log.msg === 'trace-handler')).toBe(false);
  });

  it('does not attribute a public error to a user id supplied in the query', async () => {
    await request(app.getHttpServer())
      .get('/trace-test/client?userId=forged-user')
      .set('x-request-id', 'public-error')
      .expect(400);

    const entries = forRequest('public-error');
    expect(entries.find((log) => log.error_code === 'VAL-001')).toMatchObject({
      request_id: 'public-error',
      route: '/trace-test/:kind',
      status_code: 400,
      level: 40,
    });
    for (const log of entries) expect(log.user_id).toBeUndefined();
  });
});
