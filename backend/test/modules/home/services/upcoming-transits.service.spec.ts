// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { getLoggerToken } from 'nestjs-pino';
import { JyotishError } from 'public-vedic-sdk';

import { UpcomingTransitsService } from '@/modules/home/services/upcoming-transits.service';
import {
  VedicGrpcClient,
  VedicGrpcTimeoutError,
} from '@/modules/vedic/services/vedic-grpc-client.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { User } from '@/modules/users/entities/user.entity';

const AS_OF = '2026-10-04T00:00:00.000Z';

/** A partner card as `public-vedic-sdk@0.2.3` maps it off the wire. */
function makeCard(overrides: Record<string, unknown> = {}) {
  return {
    id: 'card-mars-leo',
    kind: 'event',
    timing: 'future',
    eventType: 'Sign_Change',
    sortAtUtc: '2026-10-05T03:12:00.000Z',
    sortAtLocal: '2026-10-05T10:12:00+07:00',
    title: 'Mars enters Leo',
    narrative: 'Drive gathers around your creative life.',
    highlighted: true,
    resonance: 'direct',
    why: {
      transit: [{ planet: 'Mars', sign: 'Leo', house: 5, source: 'ingress' }],
      dashaPeriods: [
        {
          tier: 'maha',
          lord: 'Mars',
          governedHouses: [1, 8],
          activatedHouses: [5],
        },
      ],
      matches: [],
      houseThemes: [{ house: 5, theme: 'creativity' }],
      mode: 'western',
    },
    milestones: {
      entryAtUtc: '2026-10-05T03:12:00.000Z',
      entryAtLocal: '2026-10-05T10:12:00+07:00',
      exactAtUtc: '',
      exactAtLocal: '',
      exitAtUtc: '2026-11-20T08:00:00.000Z',
      exitAtLocal: '2026-11-20T15:00:00+07:00',
      earlierMilestoneMissing: false,
    },
    chatQuestions: [
      'How can I use this drive well?',
      'What should I focus on?',
    ],
    astroNote: 'Mars transits your 5th house during your Mars period.',
    ...overrides,
  };
}

function page(cards: unknown[], nextCursor = '') {
  return { cards, nextCursor, asOfUtc: AS_OF };
}

function cardsNumbered(count: number, from = 0) {
  return Array.from({ length: count }, (_, index) =>
    makeCard({ id: `card-${from + index}` }),
  );
}

async function setup({
  user = {
    id: 'u1',
    timezone: 'Asia/Ho_Chi_Minh',
    conversationMode: 'vedic',
  },
  birth = { ownerUserId: 'u1', customerId: 'cust-1', chartId: 'chart-1' },
  upcomingTransits = jest.fn().mockResolvedValue(page([makeCard()])),
}: Record<string, any> = {}) {
  const em = {
    findOne: jest.fn((entity) =>
      Promise.resolve(
        entity === BirthData ? birth : entity === User ? user : null,
      ),
    ),
  };
  const vedic = { upcomingTransits };
  const logger = { warn: jest.fn(), error: jest.fn(), info: jest.fn() };

  const moduleRef = await Test.createTestingModule({
    providers: [
      UpcomingTransitsService,
      { provide: EntityManager, useValue: em },
      { provide: VedicGrpcClient, useValue: vedic },
      {
        provide: getLoggerToken(UpcomingTransitsService.name),
        useValue: logger,
      },
    ],
  }).compile();
  return {
    service: moduleRef.get(UpcomingTransitsService),
    em,
    vedic,
    logger,
  };
}

describe('UpcomingTransitsService.getUpcoming', () => {
  it('preserves the narrative window separately from the sorting instant', async () => {
    const narrativeWindow = {
      startAtUtc: '2026-10-06T00:00:00.000Z',
      startAtLocal: '',
      endAtUtc: '',
      endAtLocal: '',
      precision: 'computed-transition',
      role: 'transition',
    };
    const { service } = await setup({
      upcomingTransits: jest
        .fn()
        .mockResolvedValue(page([makeCard({ narrativeWindow })])),
    });
    expect((await service.getUpcoming('u1')).cards[0]).toEqual(
      expect.objectContaining({
        narrativeWindow,
        sortAtUtc: '2026-10-05T03:12:00.000Z',
      }),
    );
  });

  it('reads all notification pages beyond the Home card cap and retains snapshots', async () => {
    const { service, vedic } = await setup({
      upcomingTransits: jest
        .fn()
        .mockResolvedValueOnce(page(cardsNumbered(20), 'cursor-1'))
        .mockResolvedValueOnce(page(cardsNumbered(20, 20), 'cursor-2'))
        .mockResolvedValueOnce(page(cardsNumbered(1, 40))),
    });
    const cards = await service.getForPlanning(
      {
        id: 'u1',
        timezone: 'UTC',
        conversationMode: 'western',
        language: 'en',
      },
      { customerId: 'cust-1', chartId: 'chart-1' },
    );
    expect(cards).toHaveLength(41);
    expect(cards[40].id).toBe('card-40');
    expect(vedic.upcomingTransits).toHaveBeenCalledTimes(3);
    expect(vedic.upcomingTransits).toHaveBeenLastCalledWith(
      expect.objectContaining({
        cursor: 'cursor-2',
        mode: 'western',
        horizonDays: 30,
      }),
    );
  });

  it('fails planning on a partial read so previously planned intents survive an outage', async () => {
    const { service } = await setup({
      upcomingTransits: jest
        .fn()
        .mockResolvedValueOnce(page(cardsNumbered(20), 'cursor-1'))
        .mockRejectedValueOnce(new Error('continuation unavailable')),
    });
    await expect(
      service.getForPlanning(
        {
          id: 'u1',
          timezone: 'UTC',
          conversationMode: 'vedic',
          language: 'vi',
        },
        { customerId: 'cust-1', chartId: 'chart-1' },
      ),
    ).rejects.toThrow('continuation unavailable');
  });

  it('rejects repeated planning cursors instead of returning an incomplete timeline', async () => {
    const { service, vedic } = await setup({
      upcomingTransits: jest
        .fn()
        .mockResolvedValue(page([makeCard()], 'same-cursor')),
    });
    await expect(
      service.getForPlanning(
        { id: 'u1' },
        { customerId: 'cust-1', chartId: 'chart-1' },
      ),
    ).rejects.toMatchObject({ code: 'AI-001' });
    expect(vedic.upcomingTransits).toHaveBeenCalledTimes(2);
    expect(vedic.upcomingTransits).toHaveBeenCalledWith(
      expect.objectContaining({
        horizonDays: 30,
        mode: 'western',
        currentTimezone: 'UTC',
      }),
    );
  });

  it.each([{ customerId: 'cust-1' }, { chartId: 'chart-1' }])(
    'does not plan an incomplete partner identity (%j)',
    async (birth) => {
      const { service, vedic } = await setup();
      expect(await service.getForPlanning({ id: 'u1' }, birth)).toEqual([]);
      expect(vedic.upcomingTransits).not.toHaveBeenCalled();
    },
  );

  it.each([
    ['vi', 'en', 'vi'],
    ['en', 'vi', 'en'],
    [undefined, 'vi', 'vi'],
    [undefined, 'en', 'en'],
    [undefined, undefined, 'en'],
    [undefined, 'fr', 'en'],
  ])(
    'uses request language %s before profile language %s, resolving to %s',
    async (language, profileLanguage, expected) => {
      const { service, vedic } = await setup({
        user: { id: 'u1', language: profileLanguage },
      });

      await service.getUpcoming('u1', language);

      expect(vedic.upcomingTransits).toHaveBeenCalledWith(
        expect.objectContaining({ language: expected }),
      );
    },
  );

  it('passes Vietnamese partner copy through without translating structured facts', async () => {
    const copy = {
      title: 'Sao Hỏa đi vào Sư Tử',
      narrative: 'Động lực sáng tạo của bạn đang tăng lên.',
      astroNote: 'Sao Hỏa đi qua nhà 5 của bạn.',
      chatQuestions: [
        'Tôi nên tập trung vào điều gì?',
        'Làm sao dùng động lực này?',
      ],
    };
    const card = makeCard(copy);
    const { service } = await setup({
      upcomingTransits: jest.fn().mockResolvedValue(page([card])),
    });

    const res = await service.getUpcoming('u1', 'vi');

    expect(res.cards[0]).toEqual(
      expect.objectContaining({
        ...copy,
        planet: 'Mars',
        sign: 'Leo',
        why: card.why,
        timing: card.timing,
        sortAtUtc: card.sortAtUtc,
      }),
    );
  });

  it.each(['just_happened', 'ongoing', 'future'])(
    'preserves the partner timing %s',
    async (timing) => {
      const { service } = await setup({
        upcomingTransits: jest
          .fn()
          .mockResolvedValue(page([makeCard({ timing })])),
      });

      const res = await service.getUpcoming('u1');

      expect(res.cards[0].timing).toBe(timing);
    },
  );

  it.each([
    {
      chatQuestions: [
        'How can I use this drive well?',
        'What should I focus on?',
      ],
    },
    { chatQuestions: [] },
  ])(
    'preserves the partner question list $chatQuestions',
    async ({ chatQuestions }) => {
      const { service } = await setup({
        upcomingTransits: jest
          .fn()
          .mockResolvedValue(page([makeCard({ chatQuestions })])),
      });

      const res = await service.getUpcoming('u1');

      expect(res.cards[0].chatQuestions).toEqual(chatQuestions);
      expect(res.cards[0]).not.toHaveProperty('chatQuestion');
    },
  );

  it('returns an empty result without calling the partner when the user has no birth data', async () => {
    const { service, vedic } = await setup({ birth: null });

    const res = await service.getUpcoming('u1');

    expect(res.cards).toEqual([]);
    expect(res.empty).toBe(true);
    expect(typeof res.asOf).toBe('string');
    expect(vedic.upcomingTransits).not.toHaveBeenCalled();
  });

  it('returns an empty result when the birth data has no partner chart yet', async () => {
    for (const birth of [
      { ownerUserId: 'u1', customerId: 'cust-1' },
      { ownerUserId: 'u1', chartId: 'chart-1' },
    ]) {
      const { service, vedic } = await setup({ birth });

      const res = await service.getUpcoming('u1');

      expect(res).toEqual(expect.objectContaining({ cards: [], empty: true }));
      expect(vedic.upcomingTransits).not.toHaveBeenCalled();
    }
  });

  it("asks for the user's 30-day window in their mode and timezone, without a cursor on the first page", async () => {
    const { service, vedic } = await setup();

    await service.getUpcoming('u1');

    expect(vedic.upcomingTransits).toHaveBeenCalledTimes(1);
    expect(vedic.upcomingTransits).toHaveBeenCalledWith({
      customerId: 'cust-1',
      chartId: 'chart-1',
      horizonDays: 30,
      mode: 'vedic',
      currentTimezone: 'Asia/Ho_Chi_Minh',
      language: 'en',
    });
  });

  it('falls back to UTC and western when the user row has neither', async () => {
    const { service, vedic } = await setup({ user: null });

    await service.getUpcoming('u1');

    expect(vedic.upcomingTransits).toHaveBeenCalledWith(
      expect.objectContaining({ mode: 'western', currentTimezone: 'UTC' }),
    );
  });

  it('maps a partner card to the contract card, including its chart connections', async () => {
    const { service } = await setup();

    const res = await service.getUpcoming('u1');

    expect(res).toEqual({
      cards: [
        {
          id: 'card-mars-leo',
          kind: 'event',
          timing: 'future',
          eventType: 'Sign_Change',
          planet: 'Mars',
          sign: 'Leo',
          house: 5,
          title: 'Mars enters Leo',
          narrative: 'Drive gathers around your creative life.',
          astroNote: 'Mars transits your 5th house during your Mars period.',
          chatQuestions: [
            'How can I use this drive well?',
            'What should I focus on?',
          ],
          highlighted: true,
          resonance: 'direct',
          why: makeCard().why,
          sortAtUtc: '2026-10-05T03:12:00.000Z',
          milestones: {
            entryAtUtc: '2026-10-05T03:12:00.000Z',
            exactAtUtc: null,
            exitAtUtc: '2026-11-20T08:00:00.000Z',
            earlierMilestoneMissing: false,
          },
        },
      ],
      asOf: AS_OF,
      empty: false,
    });
  });

  it('preserves all facts, periods, matches and house themes from the partner', async () => {
    const match = {
      tier: 'maha',
      lord: 'Saturn',
      relation: 'direct',
      planet: 'Saturn',
      sign: 'Pisces',
      house: 12,
      governedHouses: [10, 11],
      occupiedHouse: 12,
    };
    const why = {
      transit: [
        { planet: 'Sun', sign: 'Virgo', house: 6, source: 'aspect' },
        { planet: 'Saturn', sign: 'Pisces', house: 12, source: 'aspect' },
      ],
      dashaPeriods: [
        {
          tier: 'maha',
          lord: 'Saturn',
          governedHouses: [10, 11],
          occupiedHouse: 12,
          activatedHouses: [10, 11, 12],
        },
        {
          tier: 'praty',
          lord: 'North Node',
          governedHouses: [],
          occupiedHouse: 5,
          activatedHouses: [5],
        },
      ],
      matches: [match],
      primaryMatch: match,
      houseThemes: [
        { house: 6, theme: 'illness and poor health' },
        { house: 12, theme: 'expenditure' },
      ],
      mode: 'western',
    };
    const { service } = await setup({
      upcomingTransits: jest.fn().mockResolvedValue(page([makeCard({ why })])),
    });

    const res = await service.getUpcoming('u1');

    expect(res.cards[0].why).toEqual(why);
    expect(res.cards[0].planet).toBe('Sun');
  });

  it("turns every '' milestone into null", async () => {
    const { service } = await setup({
      upcomingTransits: jest.fn().mockResolvedValue(
        page([
          makeCard({
            milestones: {
              entryAtUtc: '',
              entryAtLocal: '',
              exactAtUtc: '',
              exactAtLocal: '',
              exitAtUtc: '',
              exitAtLocal: '',
              earlierMilestoneMissing: true,
            },
          }),
        ]),
      ),
    });

    const res = await service.getUpcoming('u1');

    expect(res.cards[0].milestones).toEqual({
      entryAtUtc: null,
      exactAtUtc: null,
      exitAtUtc: null,
      earlierMilestoneMissing: true,
    });
  });

  it('draws a two-planet aspect card as its first planet', async () => {
    const aspect = makeCard({
      id: 'card-saturn-venus',
      kind: 'aspect',
      eventType: 'Aspect_Exact',
      why: {
        ...makeCard().why,
        transit: [
          { planet: 'Saturn', sign: 'Pisces', house: 12, source: 'aspect' },
          { planet: 'Venus', sign: 'Virgo', house: 6, source: 'aspect' },
        ],
      },
    });
    const { service } = await setup({
      upcomingTransits: jest.fn().mockResolvedValue(page([aspect])),
    });

    const res = await service.getUpcoming('u1');

    expect(res.cards[0]).toEqual(
      expect.objectContaining({
        id: 'card-saturn-venus',
        kind: 'aspect',
        planet: 'Saturn',
        sign: 'Pisces',
        house: 12,
      }),
    );
  });

  it('drops a card that carries no transit fact and keeps the partner order', async () => {
    const { service } = await setup({
      upcomingTransits: jest.fn().mockResolvedValue(
        page([
          makeCard({ id: 'first' }),
          makeCard({
            id: 'no-planet',
            why: { ...makeCard().why, transit: [] },
          }),
          makeCard({ id: 'last' }),
        ]),
      ),
    });

    const res = await service.getUpcoming('u1');

    expect(res.cards.map((card) => card.id)).toEqual(['first', 'last']);
  });

  it('reports an empty partner timeline as empty, with the partner anchor', async () => {
    const { service } = await setup({
      upcomingTransits: jest.fn().mockResolvedValue(page([])),
    });

    const res = await service.getUpcoming('u1');

    expect(res).toEqual({ cards: [], asOf: AS_OF, empty: true });
  });

  it('follows nextCursor with the cursor-bound fields unchanged, and stops at an empty cursor', async () => {
    const upcomingTransits = jest
      .fn()
      .mockResolvedValueOnce(page(cardsNumbered(2, 0), 'cursor-2'))
      .mockResolvedValueOnce(page(cardsNumbered(2, 2), 'cursor-3'))
      .mockResolvedValueOnce(page(cardsNumbered(2, 4), ''));
    const { service } = await setup({ upcomingTransits });

    const res = await service.getUpcoming('u1', 'vi');

    expect(upcomingTransits).toHaveBeenCalledTimes(3);
    const [first, second, third] = upcomingTransits.mock.calls.map(
      ([request]) => request,
    );
    expect(first.language).toBe('vi');
    expect(second.language).toBe('vi');
    expect(third.language).toBe('vi');
    expect(first.cursor).toBeUndefined();
    expect(second).not.toBe(first);
    expect(third).not.toBe(first);
    expect(second.cursor).toBe('cursor-2');
    expect(third.cursor).toBe('cursor-3');
    const bound = ({ cursor: _cursor, ...rest }) => rest;
    expect(bound(second)).toEqual(bound(first));
    expect(bound(third)).toEqual(bound(first));
    expect(res.cards.map((card) => card.id)).toEqual([
      'card-0',
      'card-1',
      'card-2',
      'card-3',
      'card-4',
      'card-5',
    ]);
  });

  it('stops paging once it holds 20 cards and returns the first 20', async () => {
    const upcomingTransits = jest
      .fn()
      .mockResolvedValueOnce(page(cardsNumbered(15, 0), 'cursor-2'))
      .mockResolvedValueOnce(page(cardsNumbered(15, 15), 'cursor-3'));
    const { service } = await setup({ upcomingTransits });

    const res = await service.getUpcoming('u1');

    expect(upcomingTransits).toHaveBeenCalledTimes(2);
    expect(res.cards).toHaveLength(20);
    expect(res.cards[0].id).toBe('card-0');
    expect(res.cards[19].id).toBe('card-19');
  });

  it('does not count dropped cards toward the 20', async () => {
    const withoutPlanet = makeCard({
      id: 'no-planet',
      why: { ...makeCard().why, transit: [] },
    });
    const upcomingTransits = jest
      .fn()
      .mockResolvedValueOnce(
        page([...cardsNumbered(19, 0), withoutPlanet], 'cursor-2'),
      )
      .mockResolvedValueOnce(page(cardsNumbered(5, 19), 'cursor-3'));
    const { service } = await setup({ upcomingTransits });

    const res = await service.getUpcoming('u1');

    expect(upcomingTransits).toHaveBeenCalledTimes(2);
    expect(res.cards).toHaveLength(20);
    expect(res.cards.some((card) => card.id === 'no-planet')).toBe(false);
  });

  it('stops after 5 partner pages even when the timeline continues', async () => {
    const upcomingTransits = jest
      .fn()
      .mockImplementation(({ cursor }) =>
        Promise.resolve(
          page([makeCard({ id: `card-${cursor ?? 'start'}` })], 'more'),
        ),
      );
    const { service } = await setup({ upcomingTransits });

    const res = await service.getUpcoming('u1');

    expect(upcomingTransits).toHaveBeenCalledTimes(5);
    expect(res.cards).toHaveLength(5);
    expect(res.empty).toBe(false);
  });

  it('reports a partner gRPC failure as AI-001/503', async () => {
    const { service, logger } = await setup({
      upcomingTransits: jest
        .fn()
        .mockRejectedValue(new JyotishError(14, 'transport failure')),
    });

    await expect(service.getUpcoming('u1')).rejects.toMatchObject({
      response: { code: 'AI-001' },
      status: 503,
    });
    expect(logger.error).toHaveBeenCalled();
  });

  it('reports a partner timeout as AI-001/503', async () => {
    const { service } = await setup({
      upcomingTransits: jest
        .fn()
        .mockRejectedValue(new VedicGrpcTimeoutError(5000)),
    });

    await expect(service.getUpcoming('u1')).rejects.toMatchObject({
      response: { code: 'AI-001' },
      status: 503,
    });
  });

  it('keeps the cards already read when a continuation page fails, and warns', async () => {
    const failure = new VedicGrpcTimeoutError(5000);
    const upcomingTransits = jest
      .fn()
      .mockResolvedValueOnce(page(cardsNumbered(2, 0), 'cursor-2'))
      .mockResolvedValueOnce({
        ...page(cardsNumbered(2, 2), 'cursor-3'),
        asOfUtc: '2026-10-04T09:00:00.000Z',
      })
      .mockRejectedValueOnce(failure);
    const { service, logger } = await setup({ upcomingTransits });

    const res = await service.getUpcoming('u1');

    expect(upcomingTransits).toHaveBeenCalledTimes(3);
    expect(res.cards.map((card) => card.id)).toEqual([
      'card-0',
      'card-1',
      'card-2',
      'card-3',
    ]);
    expect(res.asOf).toBe(AS_OF);
    expect(res.empty).toBe(false);
    expect(logger.warn).toHaveBeenCalledWith(
      expect.objectContaining({ err: failure }),
      expect.stringContaining('keeping available cards'),
    );
    expect(logger.error).not.toHaveBeenCalled();
  });

  it('reports empty when a continuation page fails before any card was kept', async () => {
    const upcomingTransits = jest
      .fn()
      .mockResolvedValueOnce(page([], 'cursor-2'))
      .mockRejectedValueOnce(new JyotishError(14, 'transport failure'));
    const { service } = await setup({ upcomingTransits });

    await expect(service.getUpcoming('u1')).resolves.toEqual({
      cards: [],
      asOf: AS_OF,
      empty: true,
    });
  });
});
