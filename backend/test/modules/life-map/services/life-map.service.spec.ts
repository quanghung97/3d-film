// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { AppException } from '@common/exceptions';
import { NotificationType } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { LockMode } from '@mikro-orm/postgresql';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { Interpretation } from '@/modules/life-map/entities/interpretation.entity';
import { AhaMoment } from '@/modules/life-map/entities/aha-moment.entity';
import { InterpretationDomain, TimeScope } from '@/modules/life-map/enums';
import { DOMAIN_TOPIC_MAP } from '@/modules/life-map/constants';
import { VedicRestError } from '@/modules/vedic/services/vedic-rest-client.service';
import { HomeService } from '@/modules/home/services/home.service';
import { InterpretationController } from '@/modules/life-map/controllers/interpretation.controller';

/** Build an engine stream; successful fixtures include the required terminal event. */
function deepDiveStream(events: any[], complete = true): AsyncIterable<any> {
  return (async function* () {
    for (const ev of events) yield ev;
    if (
      complete &&
      !events.some((event) => event.kind === 'done' || event.kind === 'error')
    ) {
      yield { kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } };
    }
  })();
}

function makeEm(overrides: Record<string, jest.Mock> = {}) {
  const em: any = {
    findOne: jest.fn().mockResolvedValue(null),
    find: jest.fn().mockResolvedValue([]),
    findAndCount: jest.fn().mockResolvedValue([[], 0]),
    create: jest.fn().mockImplementation((Entity: any, data: any) =>
      Object.assign(Object.create(Entity?.prototype ?? Object.prototype), {
        id: 'gen-' + Math.random().toString(36).slice(2),
        ...data,
      }),
    ),
    persist: jest.fn(),
    flush: jest.fn().mockResolvedValue(undefined),
    remove: jest.fn(),
    nativeDelete: jest.fn().mockResolvedValue(0),
    fork: jest.fn(),
    // #7 — generateAhaMoment wraps its write in a transactional advisory
    // lock (`em.transactional(async (tx) => {...})`). Reuse this same mock
    // EM as the "tx" so existing findOne/create/persist/flush expectations
    // (set on `em` directly by each test) keep working unchanged.
    transactional: jest.fn((cb: (tx: any) => unknown) => cb(em)),
    getConnection: () => ({
      execute: jest.fn().mockResolvedValue(undefined),
    }),
    getTransactionContext: jest.fn(),
    ...overrides,
  };
  em.fork.mockReturnValue(em);
  return em;
}

const FREE_TIER = { getTier: jest.fn().mockResolvedValue('free') };
const PRO_TIER = { getTier: jest.fn().mockResolvedValue('pro') };
const defaultBirthData = {
  ownerUserId: 'u1',
  customerId: 'c1',
  chartId: 'chart1',
  birthTime: '10:30:00',
  timeVerified: true,
};

describe('LifeMapService', () => {
  let em: any;
  let vedic: any;
  let identity: any;
  let notifications: any;
  let entitlement: any;
  let i18n: any;
  let service: LifeMapService;
  let generationLease: any;

  const user = (over: Partial<User> = {}): User =>
    ({
      id: 'u1',
      accessMode: 'life_map',
      language: 'vi',
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
      timezone: 'UTC',
      ahaConsumed: false,
      ...over,
    }) as User;

  beforeEach(() => {
    jest.clearAllMocks();
    em = makeEm();
    vedic = { deepDive: jest.fn() };
    identity = {
      getOrHeal: jest
        .fn()
        .mockResolvedValue({ customerId: 'c1', chartId: 'chart1' }),
    };
    notifications = { sendToUser: jest.fn().mockResolvedValue(undefined) };
    entitlement = FREE_TIER;
    i18n = {
      translate: jest.fn((key: string, options?: any) => {
        const language = options?.lang === 'vi' ? 'vi' : 'en';
        const args = options?.args ?? {};
        const translations: Record<string, Record<string, string>> = {
          en: {
            'life-map.scope-context':
              'Focus this {scope} interpretation for the {domain} domain on the period beginning {date}.',
            'life-map.scopes.day': 'day',
            'life-map.scopes.week': 'week',
            'life-map.scopes.month': 'month',
            'life-map.scopes.year': 'year',
            'life-map.domains.summary': 'summary',
            'life-map.domains.career': 'career',
            'life-map.domains.health': 'health',
          },
          vi: {
            'life-map.scope-context':
              'Tập trung vào diễn giải {scope} này cho lĩnh vực {domain} trong khoảng thời gian bắt đầu từ {date}.',
            'life-map.scopes.day': 'ngày',
            'life-map.scopes.week': 'tuần',
            'life-map.scopes.month': 'tháng',
            'life-map.scopes.year': 'năm',
            'life-map.domains.summary': 'tổng quan',
            'life-map.domains.career': 'sự nghiệp',
            'life-map.domains.health': 'sức khỏe',
          },
        };
        if (key === 'life-map.scope-context') {
          return translations[language][key]
            .replace('{scope}', args.scope)
            .replace('{domain}', args.domain)
            .replace('{date}', args.date);
        }
        return translations[language][key] ?? key;
      }),
    };
    generationLease = {
      run: jest.fn(async (_key, _cached, generate, persist) => {
        const content = await generate(new AbortController().signal);
        return em.transactional((tx) => persist(tx, content));
      }),
    };
    service = new LifeMapService(
      em,
      vedic,
      identity,
      notifications,
      entitlement,
      i18n,
      generationLease,
    );
  });

  it.each([
    ['journal', 'journal', { timeVerified: true }],
    ['unverified', 'life_map', { timeVerified: false }],
    ['missing birth time', 'life_map', { birthTime: undefined }],
  ])(
    'blocks cached topics, listing, and AHA for %s users before Core access',
    async (_label, accessMode, birthOverrides) => {
      em.findOne.mockImplementation(async (entity) => {
        if (entity === User) return user({ accessMode });
        if (entity === BirthData)
          return { ...defaultBirthData, ...birthOverrides };
        if (entity === Interpretation)
          return { id: 'legacy', content: 'Legacy personalized reading' };
        return { selectedInterest: 'career', birthTimeKnown: false };
      });
      await expect(
        service.getOrGenerate('u1', { domain: InterpretationDomain.SUMMARY }),
      ).rejects.toMatchObject({ code: 'AUTH-003', status: 401 });
      await expect(
        service.listInterpretations('u1', { page: 1, limit: 20, offset: 0 }),
      ).rejects.toMatchObject({ code: 'AUTH-003', status: 401 });
      await expect(service.generateAhaMoment('u1')).resolves.toBeNull();
      expect(
        em.findOne.mock.calls.some(([entity]) => entity === Interpretation),
      ).toBe(false);
      expect(em.findAndCount).not.toHaveBeenCalled();
      expect(identity.getOrHeal).not.toHaveBeenCalled();
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(em.persist).not.toHaveBeenCalled();
      expect(notifications.sendToUser).not.toHaveBeenCalled();
    },
  );

  it.each(['10:30:00', '00:00:00'])(
    'allows a rectified birth time %s whose original onboarding knowledge remains unknown',
    async (birthTime) => {
      const cached = { id: 'rectified-reading', content: 'Verified reading' };
      em.findOne.mockImplementation(async (entity) => {
        if (entity === User) return user();
        if (entity === BirthData) return { ...defaultBirthData, birthTime };
        if (entity === UserOnboarding)
          return { selectedInterest: 'career', birthTimeKnown: false };
        if (entity === Interpretation) return cached;
        return null;
      });
      await expect(
        service.getOrGenerate('u1', { domain: InterpretationDomain.CAREER }),
      ).resolves.toBe(cached);
      expect(vedic.deepDive).not.toHaveBeenCalled();
    },
  );

  it('coalesces simultaneous misses and replays the completed reading to each SSE follower', async () => {
    em.findOne.mockImplementation(async (entity) =>
      entity === BirthData ? defaultBirthData : entity === User ? user() : null,
    );
    let release;
    const held = new Promise<void>((resolve) => {
      release = resolve;
    });
    vedic.deepDive.mockImplementation(() =>
      (async function* () {
        await held;
        yield { kind: 'text_delta', event: { content: 'Shared reading' } };
        yield { kind: 'done', event: {} };
      })(),
    );
    const callbacks = Array.from({ length: 4 }, () => jest.fn());
    const requests = callbacks.map((callback) =>
      service.getOrGenerate(
        'u1',
        {
          domain: InterpretationDomain.SUMMARY,
        },
        callback,
      ),
    );
    await new Promise((resolve) => setImmediate(resolve));
    expect(vedic.deepDive).toHaveBeenCalledTimes(1);
    release();
    const readings = await Promise.all(requests);
    expect(new Set(readings.map((reading) => reading.id)).size).toBe(1);
    expect(
      callbacks.every(
        (callback) => callback.mock.calls.flat().join('') === 'Shared reading',
      ),
    ).toBe(true);
  });

  it('separates generations after chart invalidation and refuses stale-chart publication', async () => {
    let chartId = 'chart-a';
    const rows = [];
    em.findOne.mockImplementation(async (entity) => {
      if (entity === User) return user();
      if (entity === BirthData) return { ...defaultBirthData, chartId };
      if (entity === Interpretation) return rows[0] ?? null;
      return null;
    });
    em.persist.mockImplementation((row) => rows.push(row));
    em.nativeDelete.mockImplementation(async () => {
      rows.splice(0);
    });
    identity.getOrHeal.mockImplementation(async () => ({
      customerId: 'c1',
      chartId,
    }));
    let releaseA;
    let releaseB;
    const heldA = new Promise<void>((resolve) => {
      releaseA = resolve;
    });
    const heldB = new Promise<void>((resolve) => {
      releaseB = resolve;
    });
    vedic.deepDive.mockImplementation((request) =>
      (async function* () {
        await (request.chartId === 'chart-a' ? heldA : heldB);
        yield {
          kind: 'text_delta',
          event: { content: request.chartId + ' reading' },
        };
        yield { kind: 'done', event: {} };
      })(),
    );
    const oldResult = service
      .getOrGenerate('u1', { domain: InterpretationDomain.SUMMARY })
      .then(
        (value) => ({ value }),
        (error) => ({ error }),
      );
    await new Promise((resolve) => setImmediate(resolve));
    chartId = 'chart-b';
    await service.invalidateInterpretations('u1');
    const newResult = service.getOrGenerate('u1', {
      domain: InterpretationDomain.SUMMARY,
    });
    await new Promise((resolve) => setImmediate(resolve));
    const startsBeforeOldFinished = vedic.deepDive.mock.calls.map(
      ([request]) => request.chartId,
    );
    releaseA();
    const old = await oldResult;
    const publishedBeforeB = rows.length;
    releaseB();
    const current = await newResult;
    expect(startsBeforeOldFinished).toEqual(['chart-a', 'chart-b']);
    expect(old).toMatchObject({ error: { code: 'AI-001', status: 503 } });
    expect(publishedBeforeB).toBe(0);
    expect(current.content).toBe('chart-b reading');
    expect(rows).toHaveLength(1);
    expect(identity.getOrHeal).toHaveBeenCalledTimes(2);
    expect(generationLease.run.mock.calls[0][0]).not.toBe(
      generationLease.run.mock.calls[1][0],
    );
    expect(em.findOne).toHaveBeenCalledWith(
      BirthData,
      { ownerUserId: 'u1' },
      expect.objectContaining({
        refresh: true,
        lockMode: LockMode.PESSIMISTIC_READ,
      }),
    );
  });

  it('replays a reading generated by another replica to the requesting SSE callback', async () => {
    em.findOne.mockImplementation(async (entity) =>
      entity === BirthData ? defaultBirthData : entity === User ? user() : null,
    );
    generationLease.run.mockResolvedValue({
      id: 'remote',
      content: 'Remote reading',
    });
    const callback = jest.fn();
    const reading = await service.getOrGenerate(
      'u1',
      { domain: InterpretationDomain.SUMMARY },
      callback,
    );
    expect(reading.content).toBe('Remote reading');
    expect(callback).toHaveBeenCalledWith('Remote reading');
    expect(vedic.deepDive).not.toHaveBeenCalled();
  });

  it('keeps access checks ahead of an already running generation and releases failed singleflight state', async () => {
    let profile = user();
    em.findOne.mockImplementation(async (entity) =>
      entity === BirthData
        ? defaultBirthData
        : entity === User
          ? profile
          : null,
    );
    let release;
    const held = new Promise<void>((resolve) => {
      release = resolve;
    });
    vedic.deepDive.mockImplementation(() =>
      (async function* () {
        await held;
        yield { kind: 'error', event: { code: 'UNAVAILABLE' } };
      })(),
    );
    const running = service.getOrGenerate('u1', {
      domain: InterpretationDomain.SUMMARY,
    });
    const rejected = expect(running).rejects.toMatchObject({ code: 'AI-001' });
    await new Promise((resolve) => setImmediate(resolve));
    profile = user({ accessMode: 'journal' });
    await expect(
      service.getOrGenerate('u1', { domain: InterpretationDomain.SUMMARY }),
    ).rejects.toMatchObject({ code: 'AUTH-003' });
    expect(vedic.deepDive).toHaveBeenCalledTimes(1);
    release();
    await rejected;
    profile = user();
    vedic.deepDive.mockReturnValue(
      deepDiveStream([
        { kind: 'text_delta', event: { content: 'Retry works' } },
      ]),
    );
    expect(
      (
        await service.getOrGenerate('u1', {
          domain: InterpretationDomain.SUMMARY,
        })
      ).content,
    ).toBe('Retry works');
    expect(vedic.deepDive).toHaveBeenCalledTimes(2);
  });

  it.each([TimeScope.ALL_TIME, TimeScope.DAY])(
    'rechecks a %s cache after obtaining the lease before calling the provider',
    async (scope) => {
      const row = {
        id: 'concurrent-winner',
        content: 'Committed reading',
        generatedAt: new Date(0),
      };
      let reads = 0;
      em.findOne.mockImplementation(async (entity) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return user();
        if (entity === Interpretation) return ++reads === 1 ? null : row;
        return null;
      });
      generationLease.run.mockImplementation(async (_key, cached) =>
        cached(em),
      );
      const callback = jest.fn();
      expect(
        await service.getOrGenerate(
          'u1',
          { domain: InterpretationDomain.SUMMARY, scope },
          callback,
        ),
      ).toBe(row);
      expect(callback).toHaveBeenCalledWith('Committed reading');
      expect(vedic.deepDive).not.toHaveBeenCalled();
    },
  );

  it.each([null, { content: '' }])(
    'rejects an unusable lease-time cache and generates again',
    async (cache) => {
      em.findOne.mockImplementation(async (entity) =>
        entity === BirthData
          ? defaultBirthData
          : entity === User
            ? user()
            : entity === Interpretation
              ? cache
              : null,
      );
      generationLease.run.mockImplementation(
        async (_key, cached, generate, persist) => {
          expect(await cached(em)).toBeNull();
          return em.transactional((tx) =>
            generate(new AbortController().signal).then((content) =>
              persist(tx, content),
            ),
          );
        },
      );
      vedic.deepDive.mockReturnValue(
        deepDiveStream([
          { kind: 'text_delta', event: { content: 'Fresh reading' } },
        ]),
      );
      expect(
        (
          await service.getOrGenerate('u1', {
            domain: InterpretationDomain.SUMMARY,
          })
        ).content,
      ).toBe('Fresh reading');
    },
  );

  it.each([
    ...Object.values(InterpretationDomain).map((domain) => [
      domain,
      undefined,
      1,
    ]),
    [InterpretationDomain.SUMMARY, TimeScope.DAY, 1],
    [InterpretationDomain.HEALTH, TimeScope.DAY, 1],
  ])(
    'shares each all-time topic across concurrent mode/language changes (%s, %s)',
    async (domain, scope, calls) => {
      entitlement.getTier
        .mockResolvedValueOnce('pro')
        .mockResolvedValueOnce('pro');
      em.findOne.mockImplementation(async (entity) =>
        entity === BirthData
          ? defaultBirthData
          : entity === User
            ? user()
            : null,
      );
      vedic.deepDive.mockImplementation((request) =>
        deepDiveStream([
          { kind: 'text_delta', event: { content: request.language } },
        ]),
      );
      const [en, vi] = await Promise.all(
        ['en', 'vi'].map((language, index) =>
          service.getOrGenerate('u1', {
            domain,
            scope,
            language,
            mode: index === 0 ? 'western' : 'vedic',
          }),
        ),
      );
      expect(en.content).toBe('en');
      expect(vi.content).toBe(calls === 1 ? 'en' : 'vi');
      expect(vi.mode).toBe(calls === 1 ? 'western' : 'vedic');
      expect(vedic.deepDive).toHaveBeenCalledTimes(calls);
      expect(generationLease.run).toHaveBeenCalledTimes(calls);
    },
  );

  describe('getOrGenerate — gating', () => {
    it('journal-mode user → AUTH-003 (REQ-INTP-001)', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'journal' }));
        return Promise.resolve(null);
      });

      await expect(
        service.getOrGenerate('u1', {
          domain: InterpretationDomain.SUMMARY,
          scope: TimeScope.WEEK,
          date: new Date('2026-08-22'),
        }),
      ).rejects.toMatchObject({ code: 'AUTH-003', status: 401 });
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });

    it('free user requesting a domain ∉ {summary, selected_interest} → AUTH-003 (REQ-INTP-002)', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        return Promise.resolve(null);
      });

      await expect(
        service.getOrGenerate('u1', {
          domain: InterpretationDomain.LOVE, // not summary, not selected career
          scope: TimeScope.WEEK,
          date: new Date('2026-08-22'),
        }),
      ).rejects.toMatchObject({ code: 'AUTH-003', status: 401 });
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });

    it('free user requesting their selected_interest domain is allowed', async () => {
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
      );
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.CAREER,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
      });
      expect(res.content).toBe('hi');
      expect(vedic.deepDive).toHaveBeenCalled();
    });
  });

  describe('getOrGenerate — cache + generation', () => {
    describe('failed or empty engine streams', () => {
      beforeEach(() => {
        entitlement.getTier.mockResolvedValue('pro');
        em.findOne.mockImplementation(async (entity: any) =>
          entity === BirthData
            ? defaultBirthData
            : entity === User
              ? user({ preferredInterpretationStyle: 'poetic_storyteller' })
              : null,
        );
      });

      it.each([
        [
          'engine error',
          [
            {
              kind: 'error',
              event: { code: 'MODEL_FAILED', message: 'failed' },
            },
          ],
        ],
        [
          'empty done',
          [{ kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } }],
        ],
        [
          'whitespace done',
          [
            { kind: 'text_delta', event: { content: '  \n' } },
            { kind: 'done', event: { sessionId: 'engine-1', tokenUsage: {} } },
          ],
        ],
        [
          'premature EOF',
          [{ kind: 'text_delta', event: { content: 'Partial answer' } }],
        ],
        [
          'partial then error',
          [
            { kind: 'text_delta', event: { content: 'Partial answer' } },
            {
              kind: 'error',
              event: { code: 'MODEL_FAILED', message: 'failed' },
            },
          ],
        ],
      ])('does not cache %s as a successful reading', async (_name, events) => {
        vedic.deepDive.mockReturnValue(deepDiveStream(events, false));
        await expect(
          service.getOrGenerate('u1', { domain: InterpretationDomain.SUMMARY }),
        ).rejects.toMatchObject({ code: 'AI-001', status: 503 });
        expect(em.persist).not.toHaveBeenCalled();
        expect(em.flush).not.toHaveBeenCalled();
      });
    });

    it('forwards each generated text delta to the streaming caller', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([
          { kind: 'text_delta', event: { content: 'first' } },
          { kind: 'text_delta', event: { content: ' second' } },
        ]),
      );
      const deltas: string[] = [];

      const res = await service.getOrGenerate(
        'u1',
        {
          domain: InterpretationDomain.SUMMARY,
          scope: TimeScope.DAY,
          date: new Date('2026-09-22'),
        },
        (content) => {
          deltas.push(content);
        },
      );

      expect(deltas).toEqual(['first', ' second']);
      expect(res.content).toBe('first second');
    });

    it('normalizes repeated ATX markers in generated headings', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(user());
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });
      const generatedMarkdown =
        '## ## Sự nghiệp và vị thế xã hội\n\n' +
        '```markdown\n## ## literal in code\n```';
      vedic.deepDive.mockReturnValue(
        deepDiveStream([
          {
            kind: 'text_delta',
            event: { content: generatedMarkdown },
          },
        ]),
      );

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.DAY,
        date: new Date('2026-09-22'),
      });

      expect(res.content).toBe(
        '## Sự nghiệp và vị thế xã hội\n\n' +
          '```markdown\n## ## literal in code\n```',
      );
    });

    it('strips the legacy English scope prefix on a cache hit', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const cached = {
        domain: InterpretationDomain.SUMMARY,
        timeScope: TimeScope.DAY,
        scopeDate: new Date('2026-09-22'),
        content:
          'Focus this day interpretation for the summary domain on the period beginning 2026-09-22.\n\nlegacy reading',
      } as Interpretation;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(user());
        if (entity === Interpretation) return Promise.resolve(cached);
        return Promise.resolve(null);
      });

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.DAY,
        date: new Date('2026-09-22'),
      });

      expect(res.content).toBe('legacy reading');
      expect(em.flush).toHaveBeenCalled();
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });

    it('strips unresolved scope placeholders on a cache hit', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const cached = {
        domain: InterpretationDomain.SUMMARY,
        timeScope: TimeScope.DAY,
        scopeDate: new Date('2026-09-22'),
        content:
          'Tập trung vào diễn giải {scope} này cho lĩnh vực {domain} trong khoảng thời gian bắt đầu từ {date}.\n\nlegacy reading',
      } as Interpretation;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(user());
        if (entity === Interpretation) return Promise.resolve(cached);
        return Promise.resolve(null);
      });

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.DAY,
        date: new Date('2026-09-22'),
      });

      expect(res.content).toBe('legacy reading');
      expect(em.flush).toHaveBeenCalled();
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });

    it('strips the literal scope-context key and repeated headings on a cache hit', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const cached = {
        domain: InterpretationDomain.SUMMARY,
        timeScope: TimeScope.DAY,
        scopeDate: new Date('2026-09-22'),
        content:
          'life-map.scope-context\n\n## ## Sự nghiệp và vị thế xã hội\n\nlegacy reading',
      } as Interpretation;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(user());
        if (entity === Interpretation) return Promise.resolve(cached);
        return Promise.resolve(null);
      });

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.DAY,
        date: new Date('2026-09-22'),
      });

      expect(res.content).toBe(
        '## Sự nghiệp và vị thế xã hội\n\nlegacy reading',
      );
      expect(em.flush).toHaveBeenCalled();
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });

    it('cache miss → deepDive called with mapped topic + customerId; result persisted; second call returns cached (no 2nd deepDive)', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(null); // miss first
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([
          { kind: 'text_delta', event: { content: 'part1' } },
          { kind: 'text_delta', event: { content: 'part2' } },
        ]),
      );

      const first = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.HEALTH,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
      });
      expect(first.content).toBe('part1part2');
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
      const req = vedic.deepDive.mock.calls[0][0];
      expect(req.topic).toBe(DOMAIN_TOPIC_MAP[InterpretationDomain.HEALTH]); // 'health'
      expect(req.customerId).toBe('c1');
      expect(req.chartId).toBe('chart1');
      expect(req.personaId).toBe('beginner-friendly');
      expect(em.persist).toHaveBeenCalled();

      // Second call: cache hit (findOne returns the row), no second deepDive.
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(first);
        return Promise.resolve(null);
      });
      const second = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.HEALTH,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
      });
      expect(second).toBe(first);
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
    });

    it('uses beginner-friendly for first generation and storage while excluding persona from cache identity', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const capturedWhere: any[] = [];
      em.findOne.mockImplementation((entity: any, where: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        capturedWhere.push({ entity, where });
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(null); // miss
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
      );

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.HEALTH,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
        personaId: 'classical-jyotishi',
      });

      expect(vedic.deepDive.mock.calls[0][0].personaId).toBe(
        'beginner-friendly',
      );
      const interpLookup = capturedWhere.find(
        (c) => c.entity === Interpretation,
      );
      expect(interpLookup.where).not.toHaveProperty('personaId');
      // The generated row persists the persona.
      expect(em.create).toHaveBeenCalledWith(
        Interpretation,
        expect.objectContaining({ personaId: 'beginner-friendly' }),
        expect.any(Object),
      );
      expect(res.personaId).toBe('beginner-friendly');
    });

    it('user-selected language is forwarded on first generation and stored without changing cache identity', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const capturedWhere: any[] = [];
      em.findOne.mockImplementation((entity: any, where: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        capturedWhere.push({ entity, where });
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(null); // miss
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
      );

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.HEALTH,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
        language: 'ja',
      });

      // The engine call carries the user's chosen language (not the profile one).
      expect(vedic.deepDive.mock.calls[0][0].language).toBe('ja');
      // Later language changes keep the original chart reading.
      const interpLookup = capturedWhere.find(
        (c) => c.entity === Interpretation,
      );
      expect(interpLookup.where).not.toHaveProperty('language');
      // The generated row persists the language.
      expect(em.create).toHaveBeenCalledWith(
        Interpretation,
        expect.objectContaining({ language: 'ja' }),
        expect.any(Object),
      );
      expect(res.language).toBe('ja');
    });

    it('default language: falls back to user.language when the client omits it', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const capturedWhere: any[] = [];
      em.findOne.mockImplementation((entity: any, where: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        capturedWhere.push({ entity, where });
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(null); // miss
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
      );

      await service.getOrGenerate('u1', {
        domain: InterpretationDomain.HEALTH,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
      });

      // No language supplied → the engine gets the profile language.
      expect(vedic.deepDive.mock.calls[0][0].language).toBe('vi');
      const interpLookup = capturedWhere.find(
        (c) => c.entity === Interpretation,
      );
      expect(interpLookup.where).not.toHaveProperty('language');
    });

    it('does not forward legacy scope/date into the engine request', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'body' } }]),
      );
      await service.getOrGenerate('u1', {
        domain: InterpretationDomain.HEALTH,
        scope: TimeScope.MONTH,
        date: new Date('2026-08-22'),
      });
      const req = vedic.deepDive.mock.calls[0][0];
      expect(req.topic).toBe('health');
      expect(req).not.toHaveProperty('date');
      expect(req).not.toHaveProperty('scope');
    });
  });

  describe('getOrGenerate — HIGH-11 length tier cap (re-checked at generate-time)', () => {
    it('free user with a stale non-brief preference is capped to brief, not the stored value', async () => {
      entitlement.getTier.mockResolvedValue('free');
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(
            user({
              accessMode: 'life_map',
              preferredInterpretationLength: 'deep', // stale — set while Pro/Lifetime
            }),
          );
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.SUMMARY,
          });
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
      );

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
      });

      expect(res.interpretationLength).toBe('brief');
      expect(em.create).toHaveBeenCalledWith(
        Interpretation,
        expect.objectContaining({ interpretationLength: 'brief' }),
        expect.any(Object),
      );
    });

    it('pro user keeps their non-brief preference', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(
            user({
              accessMode: 'life_map',
              preferredInterpretationLength: 'balanced',
            }),
          );
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.SUMMARY,
          });
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
      );

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
      });

      expect(res.interpretationLength).toBe('balanced');
    });
  });

  describe('getOrGenerate — engine failure', () => {
    it('JyotishError → AI-001 surfaced, no Interpretation row written', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.CAREER,
          });
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });
      // Stream throws JyotishError (transport/auth failure).
      vedic.deepDive.mockReturnValue({
        [Symbol.asyncIterator]() {
          return {
            async next(): Promise<IteratorResult<any>> {
              throw new Error('JyotishError: UNAVAILABLE');
            },
          };
        },
      } as AsyncIterable<any>);

      await expect(
        service.getOrGenerate('u1', {
          domain: InterpretationDomain.SUMMARY,
          scope: TimeScope.WEEK,
          date: new Date('2026-08-22'),
        }),
      ).rejects.toMatchObject({ code: 'AI-001', status: 503 });
      expect(em.persist).not.toHaveBeenCalled();
    });

    it('customer lookup transport failure → AI-001 surfaced, no Interpretation row written', async () => {
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === Interpretation) return Promise.resolve(null);
        return Promise.resolve(null);
      });
      identity.getOrHeal.mockRejectedValue(
        new VedicRestError('core-vedic unavailable', 503),
      );

      await expect(
        service.getOrGenerate('u1', {
          domain: InterpretationDomain.SUMMARY,
          scope: TimeScope.DAY,
          date: new Date('2026-09-22'),
        }),
      ).rejects.toMatchObject({ code: 'AI-001', status: 503 });
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(em.persist).not.toHaveBeenCalled();
    });
  });

  describe('getOrGenerate — #18 duplicate-cache-key race', () => {
    it('two concurrent requests racing the same cache key: the loser catches UniqueConstraintViolationException on flush and returns the winner row instead of throwing', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const winningRow = { id: 'winner-row', content: 'winner-content' };
      let interpretationLookups = 0;
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User)
          return Promise.resolve(user({ accessMode: 'life_map' }));
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.SUMMARY,
          });
        if (entity === Interpretation) {
          interpretationLookups += 1;
          // 1st lookup (cache-hit check) misses; 2nd lookup (post-flush-
          // failure re-fetch) finds the concurrent winner's row.
          return Promise.resolve(
            interpretationLookups === 1 ? null : winningRow,
          );
        }
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'hi' } }]),
      );
      em.flush.mockImplementationOnce(() =>
        Promise.reject(new UniqueConstraintViolationException('duplicate')),
      );

      const res = await service.getOrGenerate('u1', {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.WEEK,
        date: new Date('2026-08-22'),
      });

      expect(res).toBe(winningRow);
    });
  });

  describe('getOrGenerate — permanent all-time topic cache', () => {
    const DAY_MS = 24 * 60 * 60 * 1000;
    let rows: any[];
    let profile: User;
    let chartId: string;
    const args = { domain: InterpretationDomain.SUMMARY };

    beforeEach(() => {
      jest.useFakeTimers();
      jest.setSystemTime(new Date('2026-12-31T23:30:00.000Z'));
      entitlement.getTier.mockResolvedValue('pro');
      rows = [];
      chartId = 'chart1';
      profile = user({ timezone: 'America/Los_Angeles' });
      identity.getOrHeal.mockImplementation(async () => ({
        customerId: 'c1',
        chartId,
      }));
      em.findOne.mockImplementation((entity, where, options) => {
        if (entity === BirthData)
          return Promise.resolve({ ...defaultBirthData, chartId });
        if (entity === User) return Promise.resolve(profile);
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.HEALTH,
          });
        if (entity !== Interpretation) return Promise.resolve(null);
        if (where.id)
          return Promise.resolve(
            rows.find((row) => row.id === where.id) ?? null,
          );
        const matches = rows.filter((row) =>
          Object.entries(where).every(([key, value]) =>
            value instanceof Date
              ? row[key]?.getTime() === value.getTime()
              : row[key] === value,
          ),
        );
        if (options?.orderBy) {
          matches.sort((a, b) => {
            for (const [key, direction] of Object.entries(options.orderBy)) {
              if (a[key] < b[key]) return direction === 'DESC' ? 1 : -1;
              if (a[key] > b[key]) return direction === 'DESC' ? -1 : 1;
            }
            return 0;
          });
        }
        return Promise.resolve(matches[0] ?? null);
      });
      em.persist.mockImplementation((row) => rows.push(row));
      em.nativeDelete.mockImplementation(async (_entity, where) => {
        const removed = rows.filter((row) => row.userId === where.userId);
        rows = rows.filter((row) => row.userId !== where.userId);
        return removed.length;
      });
      vedic.deepDive.mockImplementation(() =>
        deepDiveStream([
          { kind: 'text_delta', event: { content: 'new reading' } },
        ]),
      );
    });

    afterEach(() => jest.useRealTimers());

    function stored(overrides = {}) {
      return {
        id: 'old-row',
        userId: 'u1',
        domain: InterpretationDomain.SUMMARY,
        timeScope: 'all_time',
        scopeDate: new Date('2025-12-31'),
        generatedAt: new Date(Date.now() - 365 * DAY_MS),
        mode: 'vedic',
        interpretationStyle: 'beginner_friendly',
        interpretationLength: 'brief',
        personaId: 'digital-soulmate',
        language: 'vi',
        content: 'old reading',
        ...overrides,
      };
    }

    it('defaults a new overview to western', async () => {
      const overview = await service.getOrGenerate('u1', args);

      expect(overview.mode).toBe('western');
      expect(overview.timeScope).toBe(TimeScope.ALL_TIME);
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
      expect(vedic.deepDive).toHaveBeenCalledWith(
        expect.objectContaining({ mode: 'western' }),
        expect.anything(),
      );
      expect(rows).toHaveLength(1);
    });

    it.each(Object.values(InterpretationDomain))(
      'reuses %s after service restart despite mode, scope, date, and preference changes',
      async (domain) => {
        const first = await service.getOrGenerate('u1', { domain });
        profile.language = 'en';
        profile.preferredInterpretationStyle = 'technical';
        profile.preferredInterpretationLength = 'deep';
        const restarted = new LifeMapService(
          em,
          vedic,
          identity,
          notifications,
          entitlement,
          i18n,
          generationLease,
        );

        for (const scope of [
          TimeScope.DAY,
          TimeScope.WEEK,
          TimeScope.MONTH,
          TimeScope.YEAR,
        ]) {
          const next = await restarted.getOrGenerate('u1', {
            domain,
            mode: 'vedic',
            language: 'en',
            personaId: 'classical-jyotishi',
            scope,
            date: new Date('2030-01-01'),
          });
          expect(next).toBe(first);
        }

        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(1);
        expect(identity.getOrHeal).toHaveBeenCalledTimes(1);
      },
    );

    it.each(Object.values(InterpretationDomain))(
      'generates a new %s after chart replacement clears the old readings',
      async (domain) => {
        const first = await service.getOrGenerate('u1', { domain });
        chartId = 'chart2';
        await service.invalidateInterpretations('u1');
        const second = await service.getOrGenerate('u1', {
          domain,
          mode: 'vedic',
        });
        expect(second.id).not.toBe(first.id);
        expect(
          await service.getOrGenerate('u1', {
            domain,
            mode: 'western',
            language: 'en',
          }),
        ).toBe(second);
        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(2);
        expect(vedic.deepDive.mock.calls[1][0].chartId).toBe('chart2');
      },
    );

    it.each([
      ['transport timeout', null],
      ['engine error', [{ kind: 'error', event: { code: 'MODEL_FAILED' } }]],
      ['empty done', [{ kind: 'done', event: {} }]],
      [
        'blank done',
        [
          { kind: 'text_delta', event: { content: '  \n' } },
          { kind: 'done', event: {} },
        ],
      ],
      [
        'truncated response',
        [{ kind: 'text_delta', event: { content: 'Partial answer' } }],
      ],
      [
        'partial then error',
        [
          { kind: 'text_delta', event: { content: 'Partial answer' } },
          { kind: 'error', event: { code: 'MODEL_FAILED' } },
        ],
      ],
    ])(
      'retries a %s and permanently reuses only the completed career reading',
      async (_failure, events) => {
        vedic.deepDive.mockImplementationOnce(() =>
          events == null
            ? (async function* () {
                throw new Error('Core timeout');
              })()
            : deepDiveStream(events, false),
        );
        const request = { domain: InterpretationDomain.CAREER };
        await expect(
          service.getOrGenerate('u1', request),
        ).rejects.toMatchObject({ code: 'AI-001' });
        expect(rows).toHaveLength(0);
        expect(em.persist).not.toHaveBeenCalled();

        const completed = await service.getOrGenerate('u1', {
          ...request,
          mode: 'vedic',
          language: 'en',
        });
        const reused = await service.getOrGenerate('u1', {
          ...request,
          mode: 'western',
          language: 'vi',
          scope: TimeScope.YEAR,
          date: new Date('2030-01-01'),
        });
        expect(completed.content).toBe('new reading');
        expect(completed.mode).toBe('vedic');
        expect(completed.language).toBe('en');
        expect(reused).toBe(completed);
        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(2);
        expect(identity.getOrHeal).toHaveBeenCalledTimes(2);
      },
    );

    it.each(
      Object.values(InterpretationDomain).flatMap((domain) =>
        ['reading first', 'aha first', 'concurrent'].map((order) => [
          domain,
          order,
        ]),
      ),
    )('shares the %s cache with automatic AHA: %s', async (domain, order) => {
      const findOne = em.findOne.getMockImplementation();
      em.findOne.mockImplementation((entity, ...params) =>
        entity === UserOnboarding
          ? Promise.resolve(
              domain === InterpretationDomain.SUMMARY
                ? {}
                : { selectedInterest: domain },
            )
          : findOne(entity, ...params),
      );
      let overview;
      let aha;
      if (order === 'reading first') {
        overview = await service.getOrGenerate('u1', { domain });
        aha = await service.generateAhaMoment('u1');
      } else if (order === 'aha first') {
        aha = await service.generateAhaMoment('u1');
        overview = await service.getOrGenerate('u1', { domain });
      } else {
        [overview, aha] = await Promise.all([
          service.getOrGenerate('u1', { domain }),
          service.generateAhaMoment('u1'),
        ]);
      }
      expect(aha.content).toBe(overview.content);
      expect(rows.filter((row) => row instanceof Interpretation)).toHaveLength(
        1,
      );
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
    });

    it.each(['home first', 'life map first', 'concurrent'])(
      'shares one western overview between first Home visit and Life Map: %s',
      async (order) => {
        const home = new HomeService(
          em,
          service,
          {},
          {},
          identity,
          {},
          entitlement,
        );
        const controller = new InterpretationController(service);
        const readLifeMap = () =>
          controller.getInterpretation('u1', {
            domain: InterpretationDomain.SUMMARY,
            personaId: 'beginner-friendly',
            mode: 'western',
          });
        let hero;
        let overview;
        if (order === 'home first') {
          hero = await home.getHero('u1');
          overview = await readLifeMap();
        } else if (order === 'life map first') {
          overview = await readLifeMap();
          hero = await home.getHero('u1');
        } else {
          [hero, overview] = await Promise.all([
            home.getHero('u1'),
            readLifeMap(),
          ]);
        }

        expect(hero.hero).toBe('summary');
        expect(hero.content).toBe(rows[0]);
        expect(overview).toMatchObject({
          mode: 'western',
          timeScope: TimeScope.ALL_TIME,
          content: hero.content.content,
        });
        expect(profile.lifeMapHomeVisited).toBe(true);
        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(1);
        expect(vedic.deepDive).toHaveBeenCalledWith(
          expect.objectContaining({ mode: 'western' }),
          expect.anything(),
        );
      },
    );

    it.each(Object.values(InterpretationDomain))(
      'keeps a permanent %s topic cache across settings changes and service restarts',
      async (domain) => {
        const first = await service.getOrGenerate('u1', {
          domain,
          mode: 'western',
          language: 'en',
          personaId: 'warm-friend',
        });
        jest.setSystemTime(new Date('2030-01-01T00:00:00Z'));
        profile.language = 'vi';
        profile.preferredInterpretationStyle = 'technical';
        profile.preferredInterpretationLength = 'deep';
        const restarted = new LifeMapService(
          em,
          vedic,
          identity,
          notifications,
          entitlement,
          i18n,
          generationLease,
        );
        const next = await restarted.getOrGenerate('u1', {
          domain,
          mode: 'vedic',
          language: 'vi',
          personaId: 'digital-soulmate',
        });
        expect(next).toBe(first);
        expect(next.mode).toBe('western');
        expect(next.language).toBe('en');
        expect(next.personaId).toBe('beginner-friendly');
        expect(next.interpretationStyle).toBe('beginner_friendly');
        expect(next.interpretationLength).toBe('brief');
        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(1);
      },
    );

    it.each(['mode', 'language', 'profile language', 'mode and language'])(
      'reuses the first summary after changing %s',
      async (axis) => {
        const first = await service.getOrGenerate('u1', {
          ...args,
          mode: 'western',
          language: 'en',
        });
        if (axis === 'profile language') profile.language = 'vi';
        const next = await service.getOrGenerate('u1', {
          ...args,
          mode: axis.includes('mode') ? 'vedic' : 'western',
          ...(axis === 'profile language'
            ? {}
            : { language: axis.includes('language') ? 'vi' : 'en' }),
        });
        expect(next).toBe(first);
        expect(next.mode).toBe('western');
        expect(next.language).toBe('en');
        expect(next.content).toBe(first.content);
        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(1);
      },
    );

    it.each(['', '  \n'])(
      'regenerates an empty cached reading after changing the voice',
      async (content) => {
        profile.preferredInterpretationStyle = 'poetic_storyteller';
        const poisoned = stored({
          interpretationStyle: 'poetic_storyteller',
          content,
          generatedAt: new Date(),
          scopeDate: new Date('2026-12-31'),
        });
        rows.push(poisoned);
        const result = await service.getOrGenerate('u1', args);
        expect(result.content).toBe('new reading');
        expect(result.id).toBe(poisoned.id);
        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(1);
      },
    );

    it('reuses an older complete reading when the newest legacy row is blank', async () => {
      const poisoned = stored({ content: '', generatedAt: new Date() });
      const previous = stored({
        id: 'previous-beginner-row',
        personaId: 'beginner-friendly',
      });
      rows.push(previous, poisoned);
      em.find.mockResolvedValue([poisoned, previous]);
      const result = await service.getOrGenerate('u1', {
        ...args,
        mode: 'western',
        language: 'en',
        personaId: 'classical-jyotishi',
      });
      expect(result).toBe(previous);
      expect(poisoned.content).toBe('');
      expect(result.content).toBe('old reading');
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(rows).toHaveLength(2);
      expect(em.create).not.toHaveBeenCalled();
    });

    it('checks older legacy rows in bounded pages before retrying Core', async () => {
      const poisoned = stored({ content: '  ', generatedAt: new Date() });
      const complete = stored({ id: 'complete-reading' });
      rows.push(poisoned);
      em.find
        .mockResolvedValueOnce(Array.from({ length: 50 }, () => poisoned))
        .mockResolvedValueOnce([complete]);

      expect(await service.getOrGenerate('u1', args)).toBe(complete);
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(identity.getOrHeal).not.toHaveBeenCalled();
      expect(em.find).toHaveBeenNthCalledWith(
        2,
        Interpretation,
        { userId: 'u1', domain: InterpretationDomain.SUMMARY },
        expect.objectContaining({ limit: 50, offset: 50 }),
      );
    });

    it('discards the old blank repair candidate when rectification replaces the chart before generation', async () => {
      const poisoned = stored({ content: '', generatedAt: new Date() });
      rows.push(poisoned);
      const findOne = em.findOne.getMockImplementation();
      em.findOne.mockImplementation((entity, where, options) => {
        if (entity === BirthData && chartId === 'chart1') {
          chartId = 'chart2';
          rows = [];
        }
        return findOne(entity, where, options);
      });
      generationLease.run.mockImplementation(
        async (_key, cached, generate, persist) => {
          const existing = await cached(em);
          if (existing) return existing;
          const content = await generate(new AbortController().signal);
          return em.transactional((tx) => persist(tx, content));
        },
      );

      const reading = await service.getOrGenerate('u1', {
        ...args,
        mode: 'western',
        language: 'en',
      });

      expect(vedic.deepDive).toHaveBeenCalledWith(
        expect.objectContaining({
          chartId: 'chart2',
          mode: 'western',
          language: 'en',
        }),
        expect.anything(),
      );
      expect(reading).toMatchObject({
        mode: 'western',
        language: 'en',
        content: 'new reading',
      });
      expect(reading.id).not.toBe(poisoned.id);
      expect(rows).toHaveLength(1);
    });

    it('repairs a blank scoped row without inserting a duplicate key', async () => {
      const poisoned = stored({
        content: '',
        personaId: 'beginner-friendly',
        timeScope: TimeScope.DAY,
        scopeDate: new Date('2026-12-31'),
        generatedAt: new Date(),
      });
      rows.push(poisoned);
      const result = await service.getOrGenerate('u1', {
        ...args,
        scope: TimeScope.DAY,
        date: new Date('2026-12-31T12:00:00Z'),
        mode: 'vedic',
      });
      expect(result.id).toBe(poisoned.id);
      expect(result.content).toBe('new reading');
      expect(rows).toHaveLength(1);
      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(em.create).not.toHaveBeenCalled();
    });

    it('does not overwrite a concurrent completed repair of an empty cached row', async () => {
      const poisoned = stored({ content: '', generatedAt: new Date() });
      rows.push(poisoned);
      let flushes = 0;
      em.flush.mockImplementation(async () => {
        flushes++;
      });
      vedic.deepDive.mockImplementation(() => {
        poisoned.content = 'concurrent completed answer';
        return deepDiveStream([
          { kind: 'text_delta', event: { content: 'our generated answer' } },
        ]);
      });
      const result = await service.getOrGenerate('u1', args);
      expect(result.content).toBe('concurrent completed answer');
      expect(rows).toHaveLength(1);
      expect(flushes).toBe(0);
      expect(em.create).not.toHaveBeenCalled();
    });

    it('keeps an empty cache unchanged if regeneration fails', async () => {
      const poisoned = stored({ content: '', generatedAt: new Date() });
      rows.push(poisoned);
      vedic.deepDive.mockReturnValue(
        deepDiveStream(
          [{ kind: 'error', event: { code: 'MODEL_FAILED' } }],
          false,
        ),
      );
      await expect(service.getOrGenerate('u1', args)).rejects.toMatchObject({
        code: 'AI-001',
      });
      expect(poisoned.content).toBe('');
      expect(rows).toEqual([poisoned]);
      expect(em.flush).not.toHaveBeenCalled();
    });

    it('retains the same row after 365 days without changing the stored content', async () => {
      const old = stored();
      const snapshot = { ...old };
      rows.push(old);
      // Explicit internal all_time also ignores any supplied date as a lookup axis.
      const result = await service.getOrGenerate('u1', {
        ...args,
        scope: 'all_time',
        date: new Date('2026-12-31'),
      });
      expect(result).toBe(old);
      expect(result.timeScope).toBe('all_time');
      expect(rows).toHaveLength(1);
      expect(old).toEqual(snapshot);
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(em.create).not.toHaveBeenCalled();
      expect(em.nativeDelete).not.toHaveBeenCalled();
    });

    it.each(Object.values(InterpretationDomain))(
      'omitted scope/date reuses %s across midnight and year changes',
      async (domain) => {
        const first = await service.getOrGenerate('u1', { domain });
        jest.setSystemTime(new Date('2027-01-02T01:00:00Z'));
        const second = await service.getOrGenerate('u1', { domain });
        expect(first.timeScope).toBe('all_time');
        expect(first.scopeDate).toEqual(new Date('2026-12-31'));
        expect(second).toBe(first);
        expect(rows).toHaveLength(1);
        expect(vedic.deepDive).toHaveBeenCalledTimes(1);
        expect(vedic.deepDive.mock.calls[0][0]).not.toHaveProperty('scope');
        expect(vedic.deepDive.mock.calls[0][0]).not.toHaveProperty('date');
      },
    );

    it('reuses content on both sides of the former annual expiry', async () => {
      const old = stored();
      rows.push(old);
      jest.setSystemTime(
        new Date(old.generatedAt.getTime() + 365 * DAY_MS - 1),
      );
      expect(await service.getOrGenerate('u1', args)).toBe(old);
      jest.setSystemTime(
        new Date(old.generatedAt.getTime() + 365 * DAY_MS + 1),
      );
      expect(await service.getOrGenerate('u1', args)).toBe(old);
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });

    it('selects the latest non-date identity with deterministic descending order', async () => {
      const older = stored({
        generatedAt: new Date(Date.now() - DAY_MS),
        mode: 'western',
        language: 'en',
      });
      const latest = stored({
        id: 'z',
        scopeDate: new Date('2026-12-30'),
        generatedAt: new Date(),
      });
      rows.push(older, { ...latest, id: 'a' }, latest, {
        ...latest,
        id: 'y',
        generatedAt: new Date(Date.now() - 1),
      });
      expect(await service.getOrGenerate('u1', args)).toBe(latest);
      expect(em.findOne).toHaveBeenCalledWith(
        Interpretation,
        {
          userId: 'u1',
          domain: InterpretationDomain.SUMMARY,
        },
        { orderBy: { scopeDate: 'DESC', generatedAt: 'DESC', id: 'DESC' } },
      );
    });

    it.each([
      ['persona', { personaId: 'warm-friend' }, {}],
      ['style', {}, { preferredInterpretationStyle: 'technical' }],
      ['length', {}, { preferredInterpretationLength: 'deep' }],
    ])(
      'retains the cached reading after changing %s',
      async (_axis, overrides, preferences) => {
        rows.push(stored({ generatedAt: new Date() }));
        Object.assign(profile, preferences);
        const result = await service.getOrGenerate('u1', {
          ...args,
          ...overrides,
        });
        expect(result.id).toBe('old-row');
        expect(vedic.deepDive).not.toHaveBeenCalled();
      },
    );

    it.each([{ mode: 'western' }, { language: 'en' }])(
      'reuses a non-summary topic across mode and language changes (%j)',
      async (overrides) => {
        rows.push(
          stored({
            domain: InterpretationDomain.HEALTH,
            generatedAt: new Date(),
          }),
        );
        const result = await service.getOrGenerate('u1', {
          domain: InterpretationDomain.HEALTH,
          ...overrides,
        });
        expect(result.id).toBe('old-row');
        expect(vedic.deepDive).not.toHaveBeenCalled();
      },
    );

    it('isolates users and domains', async () => {
      rows.push(
        stored({ userId: 'u2', generatedAt: new Date() }),
        stored({
          domain: InterpretationDomain.HEALTH,
          generatedAt: new Date(),
        }),
      );
      expect((await service.getOrGenerate('u1', args)).id).not.toBe('old-row');
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
    });

    it('retains a previously generated reading after downgrading to free', async () => {
      entitlement.getTier.mockResolvedValue('free');
      profile.preferredInterpretationLength = 'deep';
      const original = stored({
        interpretationLength: 'deep',
        generatedAt: new Date(),
      });
      rows.push(original);
      expect(await service.getOrGenerate('u1', args)).toBe(original);
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });

    it('caps a first unscoped generation to brief for free users', async () => {
      entitlement.getTier.mockResolvedValue('free');
      profile.preferredInterpretationLength = 'deep';
      const result = await service.getOrGenerate('u1', args);
      expect(result.interpretationLength).toBe('brief');
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
    });

    it.each(['journal', 'disallowed free domain'])(
      'gates %s before any cache read',
      async (gate) => {
        rows.push(stored({ generatedAt: new Date() }));
        if (gate === 'journal') profile.accessMode = 'journal';
        else entitlement.getTier.mockResolvedValue('free');
        await expect(
          service.getOrGenerate('u1', {
            domain:
              gate === 'journal'
                ? InterpretationDomain.SUMMARY
                : InterpretationDomain.FINANCE,
          }),
        ).rejects.toMatchObject({ code: 'AUTH-003' });
        expect(
          em.findOne.mock.calls.some(([entity]) => entity === Interpretation),
        ).toBe(false);
        expect(vedic.deepDive).not.toHaveBeenCalled();
      },
    );

    it('returns an old cached reading without contacting an unavailable engine', async () => {
      const old = stored();
      rows.push(old);
      vedic.deepDive.mockImplementation(() => {
        throw new Error('engine unavailable');
      });
      expect(await service.getOrGenerate('u1', args)).toBe(old);
      expect(rows).toEqual([old]);
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(em.create).not.toHaveBeenCalled();
      expect(em.persist).not.toHaveBeenCalled();
    });

    it.each([true, false])(
      'conflict recovery returns a valid winner regardless of age (recent=%s)',
      async (fresh) => {
        const winner = stored({
          generatedAt: fresh ? new Date() : new Date(Date.now() - 365 * DAY_MS),
        });
        let lookups = 0;
        const original = em.findOne.getMockImplementation();
        em.findOne.mockImplementation((entity, ...rest) => {
          if (entity === BirthData) return Promise.resolve(defaultBirthData);
          if (entity === Interpretation)
            return Promise.resolve(++lookups === 1 ? null : winner);
          return original(entity, ...rest);
        });
        const conflict = new UniqueConstraintViolationException('duplicate');
        em.flush.mockRejectedValueOnce(conflict);
        expect(await service.getOrGenerate('u1', args)).toBe(winner);
        const queries = em.findOne.mock.calls.filter(
          ([entity]) => entity === Interpretation,
        );
        expect(queries).toHaveLength(2);
        expect(queries[1]).toEqual(queries[0]);
      },
    );

    it.each([
      { scope: TimeScope.DAY },
      { date: new Date('2026-08-22T12:00:00Z') },
    ])(
      'accepts legacy scope/date without changing chart reading metadata: %j',
      async (partial) => {
        const result = await service.getOrGenerate('u1', {
          domain: InterpretationDomain.HEALTH,
          ...partial,
        });
        expect(result.timeScope).toBe(TimeScope.ALL_TIME);
        expect(result.scopeDate).toEqual(new Date('2026-12-31'));
      },
    );

    it('reuses a migrated legacy scoped reading without annual expiry', async () => {
      const old = stored({
        personaId: 'beginner-friendly',
        timeScope: TimeScope.DAY,
        scopeDate: new Date('2025-12-31'),
      });
      rows.push(old);
      expect(
        await service.getOrGenerate('u1', {
          ...args,
          scope: TimeScope.DAY,
          date: new Date('2025-12-31T12:00:00Z'),
          mode: 'vedic',
        }),
      ).toBe(old);
      expect(vedic.deepDive).not.toHaveBeenCalled();
    });
  });

  describe('generateAhaMoment — idempotency + notify', () => {
    it('idempotent: second call is a no-op when aha_consumed', async () => {
      const u = user({ ahaConsumed: true });
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(u);
        return Promise.resolve(null);
      });

      const res = await service.generateAhaMoment('u1');
      expect(res).toBeNull();
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(notifications.sendToUser).not.toHaveBeenCalled();
    });

    it('first call: generates, persists AhaMoment (encrypted), sets flag, notifies AHA_MOMENT_READY', async () => {
      const u = user({ ahaConsumed: false });
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(u);
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.LOVE,
          });
        return Promise.resolve(null);
      });
      vedic.deepDive.mockReturnValue(
        deepDiveStream([{ kind: 'text_delta', event: { content: 'aha!' } }]),
      );

      const res = await service.generateAhaMoment('u1');
      expect(res).toBeInstanceOf(AhaMoment);
      expect(res.content).toBe('aha!');
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
      expect(vedic.deepDive.mock.calls[0][0].mode).toBe('western');
      expect(vedic.deepDive.mock.calls[0][0].personaId).toBe(
        'beginner-friendly',
      );
      // topic maps selected_interest (love → 'relationship')
      expect(vedic.deepDive.mock.calls[0][0].topic).toBe(
        DOMAIN_TOPIC_MAP[InterpretationDomain.LOVE],
      );
      expect(em.persist).toHaveBeenCalled();
      // flag set on the resolved user instance
      expect(u.ahaConsumed).toBe(true);
      expect(notifications.sendToUser).toHaveBeenCalledWith(
        expect.objectContaining({
          type: NotificationType.AHA_MOMENT_READY,
          userId: 'u1',
        }),
      );
    });

    it('#7: a concurrent winner finishing while this call generated content is a no-op under the lock re-check (no duplicate AhaMoment / notification)', async () => {
      const u = user({ ahaConsumed: false });
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(u);
        if (entity === UserOnboarding)
          return Promise.resolve({
            selectedInterest: InterpretationDomain.LOVE,
          });
        return Promise.resolve(null);
      });
      // Simulate a concurrent call winning the race while THIS call's
      // deep-dive is in flight — by the time the transactional re-check
      // runs, aha_consumed is already true.
      vedic.deepDive.mockImplementation(() => {
        u.ahaConsumed = true;
        return deepDiveStream([
          { kind: 'text_delta', event: { content: 'aha!' } },
        ]);
      });

      const res = await service.generateAhaMoment('u1');

      expect(res).toBeNull();
      expect(
        em.persist.mock.calls.some(([row]) => row instanceof AhaMoment),
      ).toBe(false);
      expect(
        em.persist.mock.calls.some(([row]) => row instanceof Interpretation),
      ).toBe(true);
      expect(notifications.sendToUser).not.toHaveBeenCalled();
    });

    it('#11: journal-mode user is a no-op without generating a deep-dive (no chart yet)', async () => {
      const u = user({ accessMode: 'journal', ahaConsumed: false });
      em.findOne.mockImplementation((entity: any) => {
        if (entity === BirthData) return Promise.resolve(defaultBirthData);
        if (entity === User) return Promise.resolve(u);
        return Promise.resolve(null);
      });

      const res = await service.generateAhaMoment('u1');

      expect(res).toBeNull();
      expect(vedic.deepDive).not.toHaveBeenCalled();
      expect(identity.getOrHeal).not.toHaveBeenCalled();
      expect(notifications.sendToUser).not.toHaveBeenCalled();
      expect(em.findOne).not.toHaveBeenCalledWith(
        UserOnboarding,
        expect.anything(),
      );
    });
  });

  describe('listInterpretations — pagination', () => {
    beforeEach(() => {
      em.findOne.mockImplementation(async (entity) =>
        entity === User
          ? user()
          : entity === BirthData
            ? defaultBirthData
            : null,
      );
    });
    it('returns a paginated list mapped to InterpretationSummaryDto (no content)', async () => {
      const interpretations = [
        {
          id: 'i1',
          userId: 'u1',
          domain: InterpretationDomain.CAREER,
          timeScope: TimeScope.WEEK,
          scopeDate: new Date('2026-08-22'),
          interpretationStyle: 'beginner_friendly',
          interpretationLength: 'brief',
          content: 'secret-encrypted-content',
          generatedAt: new Date('2026-08-22'),
          createdAt: new Date('2026-08-22'),
          updatedAt: new Date('2026-08-22'),
        },
      ];
      em.findAndCount.mockResolvedValue([interpretations, 1]);

      const res = await service.listInterpretations('u1', {
        page: 1,
        limit: 20,
        offset: 0,
      });

      expect(em.findAndCount).toHaveBeenCalledWith(
        Interpretation,
        { userId: 'u1' },
        expect.objectContaining({ limit: 20, offset: 0 }),
      );
      expect(res.meta.total).toBe(1);
      expect(res.data[0].id).toBe('i1');
      // content is omitted from the summary DTO
      expect(res.data[0]).not.toHaveProperty('content');
    });

    it('returns empty meta when the user has no interpretations', async () => {
      em.findAndCount.mockResolvedValue([[], 0]);

      const res = await service.listInterpretations('u1', {
        page: 1,
        limit: 20,
        offset: 0,
      });

      expect(res.data).toHaveLength(0);
      expect(res.meta.total).toBe(0);
    });

    it('#20: filters by domain when the query provides one (index-friendly exact filter)', async () => {
      em.findAndCount.mockResolvedValue([[], 0]);

      await service.listInterpretations('u1', {
        page: 1,
        limit: 20,
        offset: 0,
        domain: InterpretationDomain.CAREER,
      });

      expect(em.findAndCount).toHaveBeenCalledWith(
        Interpretation,
        { userId: 'u1', domain: InterpretationDomain.CAREER },
        expect.objectContaining({ limit: 20, offset: 0 }),
      );
    });
  });
});
