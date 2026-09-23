// @ts-nocheck
import { jest } from '@jest/globals';

import { SynastryReplyJob } from '@/worker/jobs/handlers/synastry-reply.job';
import { NotificationType } from '@common/enums/notification-type.enum';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SynastryWallet } from '@/modules/synastry/entities/synastry-wallet.entity';
import { SynastryTurnStatus } from '@/modules/synastry/enums';
import { User } from '@/modules/users/entities/user.entity';

function narrativeStream(events: object[]) {
  return {
    async *[Symbol.asyncIterator]() {
      for (const e of events) yield e;
    },
  };
}

function makeEm(turn: any, user: any, synastryWallet: any = null) {
  const em = {
    findOne: jest.fn().mockImplementation((entity: any) => {
      if (entity === SynastryTurn) return Promise.resolve(turn);
      if (entity === User) return Promise.resolve(user);
      if (entity === SynastryWallet) return Promise.resolve(synastryWallet);
      return Promise.resolve(null);
    }),
    find: jest.fn().mockResolvedValue([]),
    create: jest.fn((_e: any, d: any) => ({ ...d })),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    remove: jest.fn(),
  };
  em.fork = jest.fn().mockReturnValue(em);
  return em;
}

describe('SynastryReplyJob', () => {
  let wallet: any;
  let notifications: any;
  let outbox: any;
  let logger: any;

  beforeEach(() => {
    jest.clearAllMocks();
    wallet = {
      refund: jest.fn().mockResolvedValue(undefined),
    };
    notifications = { sendToUser: jest.fn().mockResolvedValue(undefined) };
    outbox = { enqueue: jest.fn() };
    logger = { warn: jest.fn(), error: jest.fn() };
  });

  function build(em: any, vedic: any) {
    return new SynastryReplyJob(
      em,
      vedic,
      wallet,
      notifications,
      outbox,
      logger,
    );
  }

  it('success: streams the narrative, seals the answer, notifies, no refund', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
      dashaWindowPreset: '7y',
    };
    const user: any = { id: 'u1', language: 'en' };
    const em = makeEm(turn, user, { id: 'w1', contentLocked: false });
    const vedic = {
      compatibilityNarrative: jest.fn().mockReturnValue(
        narrativeStream([
          { kind: 'text_delta', event: { content: 'Hello' } },
          { kind: 'text_delta', event: { content: ' world' } },
        ]),
      ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.compatibilityNarrative).toHaveBeenCalledWith(
      expect.objectContaining({
        compatibilityId: 'comp-1',
        mode: 'vedic',
        language: 'en',
        windowPreset: '7y',
      }),
    );
    expect(vedic.compatibilityNarrative.mock.calls[0][0]).not.toHaveProperty(
      'relationshipIntent',
    );
    expect(turn.resultText).toBe('Hello world');
    expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
    expect(turn.answeredAt).toBeDefined();
    expect(wallet.refund).not.toHaveBeenCalled();
    expect(outbox.enqueue).not.toHaveBeenCalled();
    // The sealed narrative never rides in the SQS payload or the push body;
    // only the turn identifier is passed for in-app navigation.
    expect(notifications.sendToUser).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: 'u1',
        type: NotificationType.SYNASTRY_ANSWERED,
        args: { turnId: 't1' },
      }),
    );
    expect(
      JSON.stringify(notifications.sendToUser.mock.calls[0][0]),
    ).not.toContain('Hello world');
  });

  it('success after a Pro entitlement drop persists the answer as locked', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const user: any = { id: 'u1', language: 'en' };
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([
            { kind: 'text_delta', event: { content: 'Hello' } },
          ]),
        ),
    };
    const synastryWallet = { id: 'w1', contentLocked: true };
    const em = makeEm(turn, user, synastryWallet);

    await build(em, vedic).handle({ turnId: 't1' });

    expect(turn.resultText).toBe('Hello');
    expect(turn.contentLocked).toBe(true);
    expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
  });

  it('success for a Free wallet without a drop keeps the sealed turn unlocked', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      walletId: 'w1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const em = makeEm(
      turn,
      { id: 'u1', language: 'en' },
      { id: 'w1', contentLocked: false },
    );
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([
            { kind: 'text_delta', event: { content: 'Hello' } },
          ]),
        ),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(turn.status).toBe(SynastryTurnStatus.ANSWERED_SEALED);
    expect(turn.contentLocked).toBe(false);
  });

  it('failure: narrative error refunds the pool, records outbox, returns (no throw)', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      status: SynastryTurnStatus.PENDING,
      compatibilityId: 'comp-1',
      astrologyMode: 'vedic',
    };
    const user: any = { id: 'u1', language: 'en' };
    const em = makeEm(turn, user);
    const vedic = {
      compatibilityNarrative: jest
        .fn()
        .mockReturnValue(
          narrativeStream([
            { kind: 'error', event: { code: 'X', message: 'boom' } },
          ]),
        ),
    };

    await expect(
      build(em, vedic).handle({ turnId: 't1' }),
    ).resolves.toBeUndefined();

    expect(wallet.refund).toHaveBeenCalledWith(turn);
    expect(outbox.enqueue).toHaveBeenCalled();
    const [, typeArg, payloadArg] = outbox.enqueue.mock.calls[0];
    expect(typeArg).toBe('synastry-reply-failed');
    expect(payloadArg).toEqual({ turnId: 't1', userId: 'u1' });
    expect(notifications.sendToUser).not.toHaveBeenCalled();
  });

  it('idempotent: a non-pending turn is skipped (no narrative, no notify, no refund)', async () => {
    const turn: any = {
      id: 't1',
      userId: 'u1',
      status: SynastryTurnStatus.ANSWERED_SEALED,
    };
    const em = makeEm(turn, null);
    const vedic = {
      compatibilityNarrative: jest.fn().mockReturnValue(narrativeStream([])),
    };

    await build(em, vedic).handle({ turnId: 't1' });

    expect(vedic.compatibilityNarrative).not.toHaveBeenCalled();
    expect(notifications.sendToUser).not.toHaveBeenCalled();
    expect(wallet.refund).not.toHaveBeenCalled();
  });

  it('missing turn returns without error', async () => {
    const em = makeEm(null, null);
    const vedic = {
      compatibilityNarrative: jest.fn().mockReturnValue(narrativeStream([])),
    };

    await expect(
      build(em, vedic).handle({ turnId: 'ghost' }),
    ).resolves.toBeUndefined();
    expect(vedic.compatibilityNarrative).not.toHaveBeenCalled();
    expect(logger.warn).toHaveBeenCalled();
  });
});
