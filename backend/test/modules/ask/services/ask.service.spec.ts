// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';

import { AppException } from '@common/exceptions';
import { AskService } from '@/modules/ask/services/ask.service';
import { User } from '@/modules/users/entities/user.entity';
import { AskSession } from '@/modules/ask/entities/ask-session.entity';
import { AskTurn } from '@/modules/ask/entities/ask-turn.entity';
import { AskReport } from '@/modules/ask/entities/ask-report.entity';
import { AskTurnStatus } from '@/modules/ask/enums';

function makeEm(overrides: Record<string, jest.Mock> = {}) {
  return {
    findOne: jest.fn().mockResolvedValue(null),
    find: jest.fn().mockResolvedValue([]),
    findAndCount: jest.fn().mockResolvedValue([[], 0]),
    create: jest.fn().mockImplementation((_Entity: unknown, data: any) => ({
      id: 'gen-' + Math.random().toString(36).slice(2),
      ...data,
    })),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    remove: jest.fn(),
    fork: jest.fn(),
    ...overrides,
  };
}

const USER = { id: 'u1', timezone: 'UTC' } as User;

describe('AskService', () => {
  let em: any;
  let quota: any;
  let jobDispatcher: any;
  let service: AskService;

  beforeEach(() => {
    jest.clearAllMocks();
    em = makeEm();
    quota = {
      checkAndReserve: jest.fn().mockResolvedValue(undefined),
      rollback: jest.fn().mockResolvedValue(undefined),
    };
    jobDispatcher = { dispatch: jest.fn().mockResolvedValue(undefined) };
    service = new AskService(em, quota, jobDispatcher);
  });

  describe('sendAsk', () => {
    it('send-ask-valid: reserves quota, persists a pending turn, dispatches the job, returns 202-shaped DTO', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === User) return Promise.resolve(USER);
        return Promise.resolve(null); // no session yet
      });

      const result = await service.sendAsk('u1', {
        question: 'Will I travel?',
      });

      expect(quota.checkAndReserve).toHaveBeenCalledWith(
        { userId: 'u1' },
        'ask-daily',
        expect.any(Date),
        'UTC',
      );
      expect(em.persist).toHaveBeenCalled();
      expect(em.flush).toHaveBeenCalled();
      // HIGH-24: dispatched on the 'low' lane so this LLM-generation job
      // never head-of-line-blocks the 'notification' push job's 'normal' lane.
      expect(jobDispatcher.dispatch).toHaveBeenCalledWith(
        'ask-reply',
        { turnId: result.id },
        { lane: 'low' },
      );
      expect(result.status).toBe(AskTurnStatus.PENDING);
      expect(result.answer).toBeUndefined();
      expect(result.question).toBe('Will I travel?');
    });

    it('quota-exhausted: over-limit throws QUOTA-001/402 and never persists or dispatches', async () => {
      em.findOne.mockResolvedValue(USER);
      quota.checkAndReserve.mockRejectedValue(
        new AppException('QUOTA-001', 402),
      );

      await expect(
        service.sendAsk('u1', { question: 'Hi' }),
      ).rejects.toMatchObject({ code: 'QUOTA-001', status: 402 });
      expect(em.persist).not.toHaveBeenCalled();
      expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
      expect(quota.rollback).not.toHaveBeenCalled();
    });

    it('send-ask-persona: persists the caller-chosen personaId on the pending turn (normal branch)', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === User) return Promise.resolve(USER);
        return Promise.resolve(null);
      });

      await service.sendAsk('u1', {
        question: 'Will I travel?',
        personaId: 'classical-jyotishi',
      });

      expect(em.create).toHaveBeenCalledWith(
        AskTurn,
        expect.objectContaining({ personaId: 'classical-jyotishi' }),
        expect.any(Object),
      );
    });

    it('send-ask-language: persists the caller-chosen language on the pending turn (normal branch)', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === User) return Promise.resolve(USER);
        return Promise.resolve(null);
      });

      await service.sendAsk('u1', {
        question: 'Will I travel?',
        language: 'es',
      });

      expect(em.create).toHaveBeenCalledWith(
        AskTurn,
        expect.objectContaining({ language: 'es' }),
        expect.any(Object),
      );
    });

    it('LOW-26: rolls back quota when the turn persist/flush fails', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === User) return Promise.resolve(USER);
        return Promise.resolve(null);
      });
      const flushErr = new Error('DB down');
      // First flush() is getOrCreateSession's (creating today's session);
      // the second is the turn persist — that's the one LOW-26 guards.
      em.flush.mockResolvedValueOnce(undefined).mockRejectedValueOnce(flushErr);

      await expect(service.sendAsk('u1', { question: 'Hello' })).rejects.toBe(
        flushErr,
      );
      expect(quota.rollback).toHaveBeenCalledWith(
        { userId: 'u1' },
        'ask-daily',
        expect.any(Date),
        'UTC',
      );
      expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
    });

    it('dispatches JOB-001 when the SQS dispatch fails (rolls back quota, drops the turn)', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === User) return Promise.resolve(USER);
        return Promise.resolve(null);
      });
      jobDispatcher.dispatch.mockRejectedValue(new Error('SQS down'));

      await expect(
        service.sendAsk('u1', { question: 'Hello' }),
      ).rejects.toMatchObject({ code: 'JOB-001', status: 500 });
      expect(quota.rollback).toHaveBeenCalledWith(
        { userId: 'u1' },
        'ask-daily',
        expect.any(Date),
        'UTC',
      );
      expect(em.remove).toHaveBeenCalled();
    });
  });

  describe('listTurns', () => {
    it('returns a paginated, owner-scoped list (answer hidden until opened)', async () => {
      const session = { id: 's1', userId: 'u1' } as AskSession;
      const turn = {
        id: 't1',
        sessionId: 's1',
        question: 'q',
        answer: 'secret',
        status: AskTurnStatus.ANSWERED,
        envelopeOpenedAt: undefined,
        answeredAt: undefined,
        createdAt: new Date(),
      } as AskTurn;

      em.find.mockResolvedValue([session]);
      em.findAndCount.mockResolvedValue([[turn], 1]);

      const res = await service.listTurns('u1', {
        page: 1,
        limit: 20,
        offset: 0,
      });

      // MEDIUM-23/25: bounded to the 30-day window (sessionDate/createdAt),
      // not the caller's entire AskSession history.
      expect(em.find).toHaveBeenCalledWith(AskSession, {
        userId: 'u1',
        sessionDate: { $gte: expect.any(String) },
      });
      expect(em.findAndCount).toHaveBeenCalledWith(
        AskTurn,
        {
          sessionId: { $in: ['s1'] },
          createdAt: { $gte: expect.any(Date) },
        },
        expect.any(Object),
      );
      expect(res.meta.total).toBe(1);
      // envelope not opened → answer hidden
      expect(res.data[0].answer).toBeUndefined();
    });

    it('returns only an answer preview for an opened turn', async () => {
      const session = { id: 's1', userId: 'u1' } as AskSession;
      const turn = {
        id: 't1',
        sessionId: 's1',
        question: 'q',
        answer: `## Counsel\n\n${'A'.repeat(400)}`,
        status: AskTurnStatus.ANSWERED,
        envelopeOpenedAt: new Date('2026-09-15T00:00:00.000Z'),
        answeredAt: new Date('2026-09-15T00:00:00.000Z'),
        createdAt: new Date('2026-09-15T00:00:00.000Z'),
      } as AskTurn;

      em.find.mockResolvedValue([session]);
      em.findAndCount.mockResolvedValue([[turn], 1]);

      const res = await service.listTurns('u1', {
        page: 1,
        limit: 20,
        offset: 0,
      });

      expect(res.data[0].answer).toBeUndefined();
      expect(res.data[0].answerPreview).toHaveLength(281);
      expect(res.data[0].answerPreview?.endsWith('…')).toBe(true);
    });

    it('returns an empty page when the user has no sessions', async () => {
      em.find.mockResolvedValue([]);
      const res = await service.listTurns('u1', {
        page: 1,
        limit: 20,
        offset: 0,
      });
      expect(res.data).toEqual([]);
      expect(res.meta.total).toBe(0);
      expect(em.findAndCount).not.toHaveBeenCalled();
    });

    it('MEDIUM-23: applies the optional status filter when provided', async () => {
      const session = { id: 's1', userId: 'u1' } as AskSession;
      em.find.mockResolvedValue([session]);
      em.findAndCount.mockResolvedValue([[], 0]);

      await service.listTurns('u1', {
        page: 1,
        limit: 20,
        offset: 0,
        status: AskTurnStatus.PENDING,
      });

      expect(em.findAndCount).toHaveBeenCalledWith(
        AskTurn,
        expect.objectContaining({ status: AskTurnStatus.PENDING }),
        expect.any(Object),
      );
    });

    it('MEDIUM-23: omits the status filter when not provided', async () => {
      const session = { id: 's1', userId: 'u1' } as AskSession;
      em.find.mockResolvedValue([session]);
      em.findAndCount.mockResolvedValue([[], 0]);

      await service.listTurns('u1', { page: 1, limit: 20, offset: 0 });

      const [, criteria] = em.findAndCount.mock.calls[0];
      expect(criteria).not.toHaveProperty('status');
    });
  });

  describe('openEnvelope', () => {
    it('open-envelope: reveals the answer (sets envelopeOpenedAt) for an owned turn', async () => {
      const turn = { id: 't1', sessionId: 's1' } as AskTurn;
      const session = { id: 's1', userId: 'u1' } as AskSession;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === AskTurn) return Promise.resolve(turn);
        if (entity === AskSession) return Promise.resolve(session);
        return Promise.resolve(null);
      });

      const res = await service.openEnvelope('u1', 't1');

      expect(turn.envelopeOpenedAt).toBeDefined();
      expect(em.flush).toHaveBeenCalled();
      expect(res.id).toBe('t1');
    });

    it('returns the full Markdown answer without updating an already opened turn', async () => {
      const turn = {
        id: 't1',
        sessionId: 's1',
        question: 'q',
        answer: '## Counsel\n\n**Full Markdown reply**',
        status: AskTurnStatus.ANSWERED,
        mode: 'vedic',
        envelopeOpenedAt: new Date('2026-09-15T00:00:00.000Z'),
        createdAt: new Date('2026-09-15T00:00:00.000Z'),
      } as AskTurn;
      const session = { id: 's1', userId: 'u1' } as AskSession;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === AskTurn) return Promise.resolve(turn);
        if (entity === AskSession) return Promise.resolve(session);
        return Promise.resolve(null);
      });

      const res = await service.openEnvelope('u1', 't1');

      expect(res.answer).toBe('## Counsel\n\n**Full Markdown reply**');
      expect(em.flush).not.toHaveBeenCalled();
    });

    it('returns 404 when the turn is not owned by the caller', async () => {
      const turn = { id: 't1', sessionId: 's1' } as AskTurn;
      const session = { id: 's1', userId: 'someone-else' } as AskSession;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === AskTurn) return Promise.resolve(turn);
        if (entity === AskSession) return Promise.resolve(session);
        return Promise.resolve(null);
      });

      await expect(service.openEnvelope('u1', 't1')).rejects.toBeInstanceOf(
        NotFoundException,
      );
    });
  });

  describe('report', () => {
    it('files an ASK_REPORT for an owned turn (REQ-ASK-004)', async () => {
      const turn = { id: 't1', sessionId: 's1' } as AskTurn;
      const session = { id: 's1', userId: 'u1' } as AskSession;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === AskTurn) return Promise.resolve(turn);
        if (entity === AskSession) return Promise.resolve(session);
        return Promise.resolve(null);
      });

      const report = await service.report('u1', 't1', { reason: 'off-topic' });

      expect(em.create).toHaveBeenCalledWith(
        AskReport,
        { askTurnId: 't1', reason: 'off-topic' },
        expect.any(Object),
      );
      expect(em.persist).toHaveBeenCalled();
      expect(report.reason).toBe('off-topic');
    });

    it('returns 404 when reporting a turn not owned by the caller', async () => {
      const turn = { id: 't1', sessionId: 's1' } as AskTurn;
      const session = { id: 's1', userId: 'other' } as AskSession;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === AskTurn) return Promise.resolve(turn);
        if (entity === AskSession) return Promise.resolve(session);
        return Promise.resolve(null);
      });

      await expect(
        service.report('u1', 't1', { reason: 'x' }),
      ).rejects.toBeInstanceOf(NotFoundException);
    });
  });
});
