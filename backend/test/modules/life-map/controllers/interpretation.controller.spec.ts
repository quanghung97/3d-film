// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { InterpretationController } from '@/modules/life-map/controllers/interpretation.controller';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { InterpretationDomain, TimeScope } from '@/modules/life-map/enums';

describe('InterpretationController', () => {
  let controller: InterpretationController;
  let service: any;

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

    const moduleRef = await Test.createTestingModule({
      controllers: [InterpretationController],
      providers: [{ provide: LifeMapService, useValue: service }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = moduleRef.get(InterpretationController);
  });

  it('resolves defaults (summary/week/today) when query is empty', async () => {
    const res = await controller.getInterpretation('u1', {});
    const args = service.getOrGenerate.mock.calls[0][1];
    expect(args.domain).toBe(InterpretationDomain.SUMMARY);
    expect(args.scope).toBe(TimeScope.WEEK);
    expect(args.date).toBeInstanceOf(Date);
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
});
