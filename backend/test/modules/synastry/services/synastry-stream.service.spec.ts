// @ts-nocheck
import { jest } from '@jest/globals';
import { ForbiddenException, NotFoundException } from '@nestjs/common';

import { SynastryStreamService } from '@/modules/synastry/services/synastry-stream.service';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SynastryStreamEvent } from '@/modules/synastry/entities/synastry-stream-event.entity';
import {
  SynastryStreamEventKind,
  SynastryTurnStatus,
} from '@/modules/synastry/enums';

function makeEm(turn: any, rows: any[][] = [[]]) {
  const batches = [...rows];
  const em: any = {
    findOne: jest
      .fn()
      .mockImplementation((entity: any) =>
        entity === SynastryTurn ? Promise.resolve(turn) : Promise.resolve(null),
      ),
    find: jest
      .fn()
      .mockImplementation(() => Promise.resolve(batches.shift() ?? [])),
    clear: jest.fn(),
  };
  em.fork = jest.fn().mockReturnValue(em);
  return em;
}

const openedTurn = (over: Record<string, unknown> = {}) => ({
  id: 't1',
  userId: 'u1',
  status: SynastryTurnStatus.ANSWERED_OPENED,
  contentLocked: false,
  ...over,
});

const frame = (sequence: number, kind: string, content?: string) => ({
  turnId: 't1',
  sequence,
  kind,
  content,
  payload: undefined,
});

describe('SynastryStreamService', () => {
  let wallet: any;

  beforeEach(() => {
    jest.clearAllMocks();
    wallet = { isPremiumTier: jest.fn().mockResolvedValue(true) };
  });

  const build = (em: any) => new SynastryStreamService(em, wallet);

  describe('assertStreamable — the paywall gate', () => {
    it('refuses a sealed turn: streaming must not bypass the envelope', async () => {
      const em = makeEm(
        openedTurn({ status: SynastryTurnStatus.ANSWERED_SEALED }),
      );
      await expect(
        build(em).assertStreamable('u1', 't1'),
      ).rejects.toBeInstanceOf(ForbiddenException);
    });

    it('refuses a pending turn', async () => {
      const em = makeEm(openedTurn({ status: SynastryTurnStatus.PENDING }));
      await expect(
        build(em).assertStreamable('u1', 't1'),
      ).rejects.toBeInstanceOf(ForbiddenException);
    });

    it('refuses a locked turn after an entitlement loss', async () => {
      const em = makeEm(openedTurn({ contentLocked: true }));
      await expect(
        build(em).assertStreamable('u1', 't1'),
      ).rejects.toBeInstanceOf(ForbiddenException);
    });

    it('refuses a Free caller: its entitlement is the teaser openTurn gave it', async () => {
      wallet.isPremiumTier.mockResolvedValue(false);
      const em = makeEm(openedTurn());
      await expect(
        build(em).assertStreamable('u1', 't1'),
      ).rejects.toBeInstanceOf(ForbiddenException);
    });

    it('refuses a turn owned by someone else', async () => {
      const em = makeEm(null);
      await expect(
        build(em).assertStreamable('u1', 't1'),
      ).rejects.toBeInstanceOf(NotFoundException);
    });

    it('allows an opened, unlocked, paid turn', async () => {
      const em = makeEm(openedTurn());
      await expect(
        build(em).assertStreamable('u1', 't1'),
      ).resolves.toMatchObject({ id: 't1' });
    });
  });

  describe('events', () => {
    it('replays frames in sequence order and stops at the terminal frame', async () => {
      const em = makeEm(openedTurn(), [
        [
          frame(1, SynastryStreamEventKind.TEXT_DELTA, 'Hello'),
          frame(2, SynastryStreamEventKind.TEXT_DELTA, ' world'),
          frame(3, SynastryStreamEventKind.DONE),
        ],
      ]);

      const seen: any[] = [];
      for await (const event of build(em).events('u1', 't1', 0)) {
        seen.push(event);
      }

      expect(seen.map((e) => e.sequence)).toEqual([1, 2, 3]);
      expect(seen.map((e) => e.content)).toEqual([
        'Hello',
        ' world',
        undefined,
      ]);
      expect(seen.at(-1).kind).toBe(SynastryStreamEventKind.DONE);
    });

    it('resumes after a cursor rather than replaying from the start', async () => {
      const em = makeEm(openedTurn(), [
        [frame(3, SynastryStreamEventKind.DONE)],
      ]);

      const seen: any[] = [];
      for await (const event of build(em).events('u1', 't1', 2)) {
        seen.push(event);
      }

      expect(em.find).toHaveBeenCalledWith(
        SynastryStreamEvent,
        { turnId: 't1', sequence: { $gt: 2 } },
        expect.objectContaining({ orderBy: { sequence: 'ASC' } }),
      );
      expect(seen.map((e) => e.sequence)).toEqual([3]);
    });

    it('enforces the same gate as assertStreamable', async () => {
      wallet.isPremiumTier.mockResolvedValue(false);
      const em = makeEm(openedTurn());
      const iterator = build(em).events('u1', 't1', 0);
      await expect(iterator.next()).rejects.toBeInstanceOf(ForbiddenException);
    });

    it('stops instead of polling forever once the turn has failed', async () => {
      const turn = openedTurn();
      const em = makeEm(turn, [[]]);
      em.findOne.mockImplementation((entity: any) => {
        if (entity !== SynastryTurn) return Promise.resolve(null);
        // First call authorizes; the reader's follow-up sees a failed turn.
        const current = { ...turn, status: turn.status };
        turn.status = SynastryTurnStatus.FAILED;
        return Promise.resolve(current);
      });

      const seen: any[] = [];
      for await (const event of build(em).events('u1', 't1', 0)) {
        seen.push(event);
      }

      expect(seen).toEqual([]);
    });

    it('returns immediately when the signal is already aborted', async () => {
      const em = makeEm(openedTurn(), [[frame(1, 'text_delta', 'x')]]);
      const controller = new AbortController();
      controller.abort();

      const seen: any[] = [];
      for await (const event of build(em).events(
        'u1',
        't1',
        0,
        controller.signal,
      )) {
        seen.push(event);
      }

      expect(seen).toEqual([]);
    });
  });
});
