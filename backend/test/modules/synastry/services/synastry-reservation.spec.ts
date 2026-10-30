// @ts-nocheck
import { jest } from '@jest/globals';
import { SynastryService } from '@/modules/synastry/services/synastry.service';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SynastryProfile } from '@/modules/synastry/entities/synastry-profile.entity';

describe('Synastry durable reservation', () => {
  it('reserves, spends and records recovery work in one short transaction before any Core call', async () => {
    const profile = { id: 'p1', userId: 'u1' };
    const em = {
      findOne: jest.fn(async (entity) =>
        entity === SynastryProfile ? profile : null,
      ),
      getConnection: () => ({ execute: async () => [] }),
      getTransactionContext: () => ({}),
      create: jest.fn((_entity, data) => ({ id: 't1', ...data })),
      persist: jest.fn(),
      flush: jest.fn(async () => {}),
    };
    em.transactional = jest.fn(async (work) => work(em));
    const wallet = {
      spendInTransaction: jest.fn(async () => ({
        wallet: { id: 'w1' },
        paidTurn: true,
      })),
      spend: jest.fn(async () => ({ wallet: { id: 'w1' }, paidTurn: true })),
    };
    const outbox = { enqueue: jest.fn(), dispatch: jest.fn(async () => {}) };
    const result = await new SynastryService(em, wallet, outbox).sendTurn(
      'u1',
      {
        profileId: 'p1',
        relationshipIntent: 'love',
        readingVoice: 'warm_friend',
      },
      'vi',
    );
    expect(wallet.spendInTransaction).toHaveBeenCalledWith(em, 'u1');
    expect(outbox.enqueue).toHaveBeenCalledWith(
      em,
      'synastry-reply',
      {
        turnId: 't1',
        userId: 'u1',
        readingVoice: 'warm_friend',
        language: 'vi',
      },
      'u1',
    );
    expect(em.persist).toHaveBeenCalledWith(
      expect.objectContaining({
        compatibilityId: '',
        paidTurn: true,
        status: 'pending',
      }),
    );
    expect(result).toMatchObject({ id: 't1', status: 'pending' });
    expect(result.result).toBeUndefined();
  });

  it('projects only status/card fields for the polling route', async () => {
    const em = {
      findOne: jest.fn(async () => ({ id: 't1', status: 'pending' })),
    };
    await new SynastryService(em, {}, {}).getTurn('u1', 't1');
    const fields = em.findOne.mock.calls[0][2]?.fields;
    expect(fields).toEqual(
      expect.arrayContaining(['id', 'contentLocked', 'createdAt']),
    );
    expect(fields).not.toEqual(
      expect.arrayContaining(['result', 'resultText', 'dashaTimeline']),
    );
  });
});
