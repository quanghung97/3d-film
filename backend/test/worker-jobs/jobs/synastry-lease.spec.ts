// @ts-nocheck
import { jest } from '@jest/globals';
import { getSqsJobMetadata } from '@common/sqs/decorators';
import { SynastryReplyJob } from '@/worker/jobs/handlers/synastry-reply.job';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';

function fixture(turn) {
  const em = {
    findOne: jest.fn(async (entity) => (entity === SynastryTurn ? turn : null)),
    create: jest.fn((_entity, data) => data),
    persist: jest.fn(),
    nativeDelete: jest.fn(async () => 0),
    nativeUpdate: jest.fn(async () => 1),
    flush: jest.fn(async () => {}),
  };
  em.fork = () => em;
  em.transactional = async (work) => work(em);
  const vedic = { compatibilityNarrative: jest.fn(async function* () {}) };
  const wallet = {
    isPremiumTier: async () => true,
    refundInTransaction: jest.fn(),
  };
  const notifications = {
    recordIntent: jest.fn(async () => 'n1'),
    dispatchPending: async () => {},
  };
  const outbox = { enqueue: jest.fn() };
  const job = new SynastryReplyJob(em, vedic, wallet, notifications, outbox, {
    warn() {},
    error() {},
  });
  return { job, em, vedic, wallet, notifications, outbox };
}

describe('Synastry generation ownership', () => {
  it('uses the turn lease without the worker transaction wrapper', () => {
    expect(getSqsJobMetadata(SynastryReplyJob).unique).toBe(false);
  });
  it('does not generate or refund while a different worker owns an unexpired lease', async () => {
    const f = fixture({
      id: 't1',
      status: 'pending',
      compatibilityId: 'comp',
      generationOwnerId: 'another-owner',
      generationLeaseExpiresAt: new Date(Date.now() + 60_000),
    });
    await expect(f.job.handle({ turnId: 't1' })).rejects.toThrow(/lease/i);
    expect(f.vedic.compatibilityNarrative).not.toHaveBeenCalled();
    expect(f.wallet.refundInTransaction).not.toHaveBeenCalled();
  });

  it('defers the crash redelivery past the remaining lease so a third delivery can recover', async () => {
    const now = jest.spyOn(Date, 'now').mockReturnValue(90_000);
    try {
      const f = fixture({
        id: 't1',
        status: 'pending',
        compatibilityId: 'comp',
        generationOwnerId: 'crashed-owner',
        generationLeaseExpiresAt: new Date(150_000),
      });
      await expect(f.job.handle({ turnId: 't1' })).rejects.toMatchObject({
        retryAfterSeconds: 61,
      });
      now.mockReturnValue(151_000);
      await f.job.handle({ turnId: 't1' });
      expect(f.notifications.recordIntent).toHaveBeenCalledTimes(1);
    } finally {
      now.mockRestore();
    }
  });

  it('does not seal or refund after execution is aborted', async () => {
    const f = fixture({ id: 't1', status: 'pending', compatibilityId: 'comp' });
    const controller = new AbortController();
    f.vedic.compatibilityNarrative.mockImplementation(async function* () {
      controller.abort(new Error('job deadline'));
      yield { kind: 'text_delta', event: { content: 'late answer' } };
    });
    await expect(
      f.job.handle({ turnId: 't1' }, { signal: controller.signal }),
    ).rejects.toThrow();
    expect(f.wallet.refundInTransaction).not.toHaveBeenCalled();
    expect(f.notifications.recordIntent).not.toHaveBeenCalled();
  });
});
