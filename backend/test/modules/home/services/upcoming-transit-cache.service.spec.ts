// @ts-nocheck
import { createHash } from 'node:crypto';
import { jest } from '@jest/globals';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { User } from '@/modules/users/entities/user.entity';
import { HomeUpcomingTransitCache } from '@/modules/home/entities/home-upcoming-transit-cache.entity';
import { UpcomingTransitCacheService } from '@/modules/home/services/upcoming-transit-cache.service';

const NOW = new Date('2026-10-19T09:00:00.000Z');
const request = {
  customerId: 'customer',
  chartId: 'chart',
  mode: 'vedic',
  currentTimezone: 'UTC',
  language: 'en',
  horizonDays: 30,
};
const response = (cards = []) => ({
  cards,
  asOf: NOW.toISOString(),
  empty: !cards.length,
});
const card = (start, end = '', sortAtUtc = start) => ({
  sortAtUtc,
  narrativeWindow: { startAtUtc: start, endAtUtc: end },
});

function setup() {
  const snapshots = new Map();
  const user = {
    deletionState: AccountDeletionState.ACTIVE,
    notificationPlanVersion: 0,
  };
  const em = {
    findOne: jest.fn(async (entity, query) => {
      if (entity === User) return user;
      const cached = snapshots.get(query.cacheKey);
      return cached &&
        cached.fetchedAt <= new Date() &&
        cached.expiresAt > new Date()
        ? cached
        : null;
    }),
    upsert: jest.fn(async (_entity, value) => {
      snapshots.set(value.cacheKey, value);
    }),
    nativeDelete: jest.fn().mockResolvedValue(0),
    getConnection: () => ({ execute: jest.fn().mockResolvedValue([]) }),
    getTransactionContext: () => ({}),
  };
  em.fork = () => em;
  em.transactional = (callback) => callback(em);
  return { em, snapshots, user, cache: new UpcomingTransitCacheService(em) };
}

describe('UpcomingTransitCacheService freshness', () => {
  beforeEach(() => {
    jest.useFakeTimers();
    jest.setSystemTime(NOW);
  });
  afterEach(() => jest.useRealTimers());

  it.each([
    ['empty window', [], '2026-10-20T09:00:00.000Z'],
    [
      'earliest start across cards',
      [
        card('2026-10-19T15:00:00Z', '2026-10-19T18:00:00Z'),
        card('2026-10-19T12:00:00Z', '2026-10-20T15:00:00Z'),
      ],
      '2026-10-19T12:00:00.000Z',
    ],
    [
      'ongoing end',
      [card('2026-10-18T15:00:00Z', '2026-10-19T18:00:00Z')],
      '2026-10-19T18:00:00.000Z',
    ],
    ['point equality', [card(NOW.toISOString())], '2026-10-19T09:00:01.000Z'],
    [
      'point sort fallback',
      [{ sortAtUtc: '2026-10-19T12:00:00Z' }],
      '2026-10-19T12:00:01.000Z',
    ],
    ['past event', [card('2026-10-18T15:00:00Z')], '2026-10-20T09:00:00.000Z'],
    ['later event', [card('2026-10-21T15:00:00Z')], '2026-10-20T09:00:00.000Z'],
  ])(
    'expires at the correct deadline for %s',
    async (_name, cards, expected) => {
      const { cache, em } = setup();
      await cache.getOrFetch('user', 0, request, async () => response(cards));
      expect(em.upsert).toHaveBeenCalledWith(
        HomeUpcomingTransitCache,
        expect.objectContaining({
          fetchedAt: NOW,
          expiresAt: new Date(expected),
        }),
        expect.anything(),
      );
    },
  );

  it('reuses a snapshot until exact expiry, then renews it', async () => {
    const { cache } = setup();
    const fetch = jest.fn(async () => response());
    await cache.getOrFetch('user', 0, request, fetch);
    jest.setSystemTime(new Date('2026-10-20T08:59:59.999Z'));
    await cache.getOrFetch('user', 0, request, fetch);
    expect(fetch).toHaveBeenCalledTimes(1);
    jest.setSystemTime(new Date('2026-10-20T09:00:00.000Z'));
    await cache.getOrFetch('user', 0, request, fetch);
    expect(fetch).toHaveBeenCalledTimes(2);
  });

  it('refetches a valid version-1 snapshot so new topic responses are not shadowed', async () => {
    const { cache, snapshots } = setup();
    const oldCacheKey = createHash('sha256')
      .update(
        JSON.stringify({
          version: 1,
          userId: 'user',
          sourceVersion: 0,
          ...request,
        }),
      )
      .digest('hex');
    snapshots.set(oldCacheKey, {
      cacheKey: oldCacheKey,
      response: response([{ id: 'legacy-card' }]),
      fetchedAt: NOW,
      expiresAt: new Date('2026-10-20T09:00:00.000Z'),
    });
    const topics = [
      {
        topicId: 'creativity',
        label: 'Creativity',
        title: 'Make room for bold ideas',
        narrative: 'Your creative life gets a fresh burst of energy.',
        chatQuestion: 'How can I use this energy creatively?',
      },
    ];
    const freshResponse = response([
      { id: 'topic-card', masterTitle: 'Mars in your fifth house', topics },
    ]);
    const fetch = jest.fn(async () => freshResponse);

    const result = await cache.getOrFetch('user', 0, request, fetch);

    expect(fetch).toHaveBeenCalledTimes(1);
    expect(result.cards[0]).toEqual(
      expect.objectContaining({ id: 'topic-card', topics }),
    );
    expect(snapshots.size).toBe(2);
  });

  it('coalesces simultaneous triggers within one instance', async () => {
    const { cache } = setup();
    const fetch = jest.fn(async () => response());
    await Promise.all(
      Array.from({ length: 20 }, () =>
        cache.getOrFetch('user', 0, request, fetch),
      ),
    );
    expect(fetch).toHaveBeenCalledTimes(1);
  });

  it('retains the request-start deadline when Core crosses an event boundary', async () => {
    const { cache, em } = setup();
    await cache.getOrFetch('user', 0, request, async () => {
      jest.setSystemTime(new Date('2026-10-19T09:00:05Z'));
      return response([card('2026-10-19T09:00:02Z', '2026-10-19T09:00:10Z')]);
    });
    expect(em.upsert.mock.calls[0][1].expiresAt).toEqual(
      new Date('2026-10-19T09:00:02Z'),
    );
  });

  it('refetches after clock rollback instead of trusting a future fetchedAt', async () => {
    const { cache } = setup();
    const fetch = jest.fn(async () => response());
    await cache.getOrFetch('user', 0, request, fetch);
    jest.setSystemTime(new Date('2026-10-19T08:59:00Z'));
    await cache.getOrFetch('user', 0, request, fetch);
    expect(fetch).toHaveBeenCalledTimes(2);
  });
});
