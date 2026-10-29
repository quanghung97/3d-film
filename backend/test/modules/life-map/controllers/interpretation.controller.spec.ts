// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ValidationPipe } from '@nestjs/common';
import request from 'supertest';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { InterpretationController } from '@/modules/life-map/controllers/interpretation.controller';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import {
  InterpretationDomain,
  LifeMapMode,
  TimeScope,
} from '@/modules/life-map/enums';

describe('InterpretationController', () => {
  let controller: InterpretationController;
  let service: any;
  let moduleRef: any;

  beforeEach(async () => {
    jest.clearAllMocks();
    service = {
      getOrGenerate: jest.fn().mockResolvedValue({
        domain: InterpretationDomain.SUMMARY,
        timeScope: TimeScope.WEEK,
        scopeDate: new Date('2026-08-22T00:00:00.000Z'),
        interpretationStyle: 'beginner_friendly',
        interpretationLength: 'brief',
        content: 'c',
        generatedAt: new Date('2026-08-22T10:00:00.000Z'),
      }),
    };

    moduleRef = await Test.createTestingModule({
      controllers: [InterpretationController],
      providers: [{ provide: LifeMapService, useValue: service }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = moduleRef.get(InterpretationController);
  });

  it('preserves scope/date omission for the all-time service default', async () => {
    const res = await controller.getInterpretation('u1', {});
    const args = service.getOrGenerate.mock.calls[0][1];
    expect(args.domain).toBe(InterpretationDomain.SUMMARY);
    expect(args.scope).toBeUndefined();
    expect(args.date).toBeUndefined();
    expect(args.mode).toBe(LifeMapMode.WESTERN);
    expect(service.getOrGenerate).toHaveBeenCalledWith('u1', args);
    // DTO mapped from the entity.
    expect(res).toEqual({
      domain: InterpretationDomain.SUMMARY,
      timeScope: TimeScope.WEEK,
      scopeDate: '2026-08-22',
      interpretationStyle: 'beginner_friendly',
      interpretationLength: 'brief',
      content: 'c',
      generatedAt: '2026-08-22T10:00:00.000Z',
    });
  });

  it('passes through explicit domain/scope/date', async () => {
    const res = await controller.getInterpretation('u1', {
      domain: InterpretationDomain.HEALTH,
      scope: TimeScope.MONTH,
      date: '2026-08-22',
    });
    const args = service.getOrGenerate.mock.calls[0][1];
    expect(args.domain).toBe(InterpretationDomain.HEALTH);
    expect(args.scope).toBe(TimeScope.MONTH);
    expect(args.date.toISOString().slice(0, 10)).toBe('2026-08-22');
    expect(service.getOrGenerate).toHaveBeenCalledWith('u1', args);
  });

  describe('REST/SSE HTTP omission and scoped validation', () => {
    let app: any;
    beforeEach(async () => {
      app = moduleRef.createNestApplication();
      app.useGlobalPipes(
        new ValidationPipe({
          whitelist: true,
          transform: true,
          forbidNonWhitelisted: true,
        }),
      );
      await app.init();
    });
    afterEach(async () => app.close());

    it.each(['', '/stream'])(
      'preserves omission over %s HTTP',
      async (route) => {
        await request(app.getHttpServer())
          .get(
            `/interpretations${route}?domain=health&personaId=digital-soulmate`,
          )
          .expect(200);
        const args = service.getOrGenerate.mock.calls[0][1];
        expect(args.domain).toBe(InterpretationDomain.HEALTH);
        expect(args.scope).toBeUndefined();
        expect(args.date).toBeUndefined();
        expect(args.mode).toBe(LifeMapMode.WESTERN);
      },
    );

    it.each(['', '/stream'])(
      'preserves an explicitly requested mode over %s HTTP',
      async (route) => {
        for (const mode of [LifeMapMode.VEDIC, LifeMapMode.WESTERN]) {
          await request(app.getHttpServer())
            .get(
              `/interpretations${route}?personaId=beginner-friendly&mode=${mode}`,
            )
            .expect(200);
          expect(service.getOrGenerate.mock.calls.at(-1)[1].mode).toBe(mode);
        }
      },
    );

    it.each(['', '/stream'])(
      'rejects internal all_time and malformed scoped inputs over %s',
      async (route) => {
        for (const query of [
          'scope=all_time',
          'scope=invalid',
          'date=invalid',
        ]) {
          await request(app.getHttpServer())
            .get(`/interpretations${route}?personaId=digital-soulmate&${query}`)
            .expect(400);
        }
        expect(service.getOrGenerate).not.toHaveBeenCalled();
      },
    );

    it.each(['', '/stream'])(
      'passes partial and explicit legacy axes unchanged over %s',
      async (route) => {
        for (const query of [
          'scope=day',
          'date=2026-08-22',
          'scope=month&date=2026-08-22',
        ]) {
          await request(app.getHttpServer())
            .get(`/interpretations${route}?personaId=digital-soulmate&${query}`)
            .expect(200);
          const args = service.getOrGenerate.mock.calls.at(-1)[1];
          expect(args.scope).toBe(
            query.includes('scope=day')
              ? 'day'
              : query.includes('scope=month')
                ? 'month'
                : undefined,
          );
          expect(args.date).toEqual(
            query.includes('date=') ? new Date('2026-08-22') : undefined,
          );
        }
      },
    );
  });

  it('streams text deltas before the terminal interpretation', async () => {
    service.getOrGenerate.mockImplementationOnce(
      async (_userId: string, _args: unknown, onTextDelta: Function) => {
        await onTextDelta('first');
        await onTextDelta(' second');
        return {
          domain: InterpretationDomain.SUMMARY,
          timeScope: TimeScope.DAY,
          scopeDate: new Date('2026-09-22T00:00:00.000Z'),
          mode: LifeMapMode.WESTERN,
          interpretationStyle: 'beginner_friendly',
          interpretationLength: 'brief',
          content: 'first second',
          generatedAt: new Date('2026-09-22T08:00:00.000Z'),
        };
      },
    );
    const writes: string[] = [];
    const listeners = new Map<string, Function>();
    const response = {
      writableEnded: false,
      destroyed: false,
      writeHead: jest.fn(),
      write: jest.fn((chunk: string) => {
        writes.push(chunk);
        return true;
      }),
      end: jest.fn(),
      on: jest.fn((event: string, listener: Function) => {
        listeners.set(event, listener);
      }),
      once: jest.fn(),
      removeListener: jest.fn(),
    };

    await controller.streamInterpretation(
      'u1',
      {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.DAY,
        date: '2026-09-22',
        mode: LifeMapMode.WESTERN,
      },
      response as any,
    );

    expect(response.writeHead).toHaveBeenCalledWith(
      200,
      expect.objectContaining({ 'Content-Type': 'text/event-stream' }),
    );
    expect(writes[1]).toContain('"kind":"text_delta"');
    expect(writes[2]).toContain('"content":" second"');
    expect(writes[3]).toContain('"kind":"done"');
    expect(response.end).toHaveBeenCalled();
    expect(listeners.has('close')).toBe(true);
  });
});
