// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { RectificationController } from '@/modules/rectification/controllers/rectification.controller';
import { RectificationService } from '@/modules/rectification/services/rectification.service';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';

const USER_ID = '11111111-1111-1111-1111-111111111111';

function makeMockResponse() {
  const listeners: Record<string, Array<(...args: unknown[]) => void>> = {};
  return {
    setHeader: jest.fn(),
    writeHead: jest.fn(),
    write: jest.fn(),
    end: jest.fn(),
    writableEnded: false,
    destroyed: false,
    on: jest.fn((event: string, cb: (...args: unknown[]) => void) => {
      (listeners[event] ??= []).push(cb);
    }),
    removeListener: jest.fn(),
  };
}

async function* asyncGen(events: unknown[]) {
  for (const e of events) yield e;
}

describe('RectificationController', () => {
  let controller: RectificationController;
  const rectificationService = {
    startOrContinueTurn: jest.fn(),
    apply: jest.fn(),
    swap: jest.fn(),
    getRecommended: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [RectificationController],
      providers: [
        { provide: RectificationService, useValue: rectificationService },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(RectificationController);
  });

  describe('POST rectification/sessions', () => {
    it('writes the X-Rectification-Session-Id header before writing the SSE head, then streams every event', async () => {
      const events = [
        { kind: 'session_started', event: { sessionId: 'engine-1' } },
        { kind: 'result', event: { finalTime: '21:15:00' } },
      ];
      rectificationService.startOrContinueTurn.mockResolvedValue({
        session: { id: 'sess-1' },
        stream: asyncGen(events),
      });
      const response = makeMockResponse();

      await controller.startOrContinueTurn(
        USER_ID,
        { knownTime: '21:30' },
        response,
        'vi',
      );

      // The Accept-Language header is forwarded so the engine replies in the
      // app's live language rather than the stored `user.language`.
      expect(rectificationService.startOrContinueTurn).toHaveBeenCalledWith(
        USER_ID,
        { knownTime: '21:30' },
        'vi',
      );
      expect(response.setHeader).toHaveBeenCalledWith(
        'X-Rectification-Session-Id',
        'sess-1',
      );
      expect(response.writeHead).toHaveBeenCalledWith(
        200,
        expect.objectContaining({ 'Content-Type': 'text/event-stream' }),
      );
      // header set BEFORE writeHead
      expect(response.setHeader.mock.invocationCallOrder[0]).toBeLessThan(
        response.writeHead.mock.invocationCallOrder[0],
      );
      expect(response.write).toHaveBeenCalledWith(
        `data: ${JSON.stringify(events[0])}\n\n`,
      );
      expect(response.write).toHaveBeenCalledWith(
        `data: ${JSON.stringify(events[1])}\n\n`,
      );
      expect(response.end).toHaveBeenCalled();
    });

    it('propagates a pre-stream rejection (e.g. quota) without writing any SSE head', async () => {
      rectificationService.startOrContinueTurn.mockRejectedValue(
        new Error('QUOTA-001'),
      );
      const response = makeMockResponse();

      await expect(
        controller.startOrContinueTurn(
          USER_ID,
          { knownTime: '21:30' },
          response,
        ),
      ).rejects.toThrow('QUOTA-001');
      expect(response.writeHead).not.toHaveBeenCalled();
      expect(response.setHeader).not.toHaveBeenCalled();
    });

    it('writes a synthetic error event and ends the response if streaming itself throws mid-flight', async () => {
      async function* throwing() {
        yield { kind: 'status', event: { label: 'thinking' } };
        throw new Error('boom');
      }
      rectificationService.startOrContinueTurn.mockResolvedValue({
        session: { id: 'sess-1' },
        stream: throwing(),
      });
      const response = makeMockResponse();

      await controller.startOrContinueTurn(
        USER_ID,
        { knownTime: '21:30' },
        response,
      );

      expect(response.write).toHaveBeenCalledWith(
        expect.stringContaining('"kind":"error"'),
      );
      expect(response.end).toHaveBeenCalled();
    });
  });

  describe('POST rectification/:id/apply', () => {
    it('delegates to RectificationService.apply with the caller id, session id, and dto', async () => {
      const dto = { selectedTimeId: 'p1' };
      const expected = { sessionId: 's1', status: 'applied' };
      rectificationService.apply.mockResolvedValue(expected);

      const result = await controller.apply(USER_ID, { id: 's1' }, dto);

      expect(rectificationService.apply).toHaveBeenCalledWith(
        USER_ID,
        's1',
        dto,
      );
      expect(result).toBe(expected);
    });
  });

  describe('POST rectification/:id/swap', () => {
    it('delegates to RectificationService.swap with the caller id, session id, and dto', async () => {
      const dto = { selectedTimeId: 'p2' };
      const expected = { sessionId: 's1', status: 'applied' };
      rectificationService.swap.mockResolvedValue(expected);

      const result = await controller.swap(USER_ID, { id: 's1' }, dto);

      expect(rectificationService.swap).toHaveBeenCalledWith(
        USER_ID,
        's1',
        dto,
      );
      expect(result).toBe(expected);
    });
  });

  describe('GET rectification/recommended', () => {
    it('delegates to RectificationService.getRecommended with the caller id', async () => {
      const expected = {
        tier: 'pro',
        quotaRemaining: 0,
        quotaLimit: 1,
        hasAnySession: true,
        proResetIn: '2026-10-01T00:00:00.000Z',
        appliedSessionId: 's1',
        freeSwapUntil: '2026-09-22',
        isWithinFreeSwapWindow: true,
        proposedTimes: [],
      };
      rectificationService.getRecommended.mockResolvedValue(expected);

      const result = await controller.getRecommended(USER_ID);

      expect(rectificationService.getRecommended).toHaveBeenCalledWith(USER_ID);
      expect(result).toBe(expected);
    });
  });
});
