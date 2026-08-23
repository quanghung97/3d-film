// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';

import { AppException } from '@common/exceptions';
import { NotificationType } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { Interpretation } from '@/modules/life-map/entities/interpretation.entity';
import { AhaMoment } from '@/modules/life-map/entities/aha-moment.entity';
import { InterpretationDomain, TimeScope } from '@/modules/life-map/enums';
import { DOMAIN_TOPIC_MAP } from '@/modules/life-map/constants';

/** Build an async iterable yielding the given DeepDiveEvents. */
function deepDiveStream(events: any[]): AsyncIterable<any> {
  return (async function* () {
    for (const ev of events) yield ev;
  })();
}

function makeEm(overrides: Record<string, jest.Mock> = {}) {
  return {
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
    fork: jest.fn(),
    ...overrides,
  };
}

const FREE_TIER = { getTier: jest.fn().mockResolvedValue('free') };
const PRO_TIER = { getTier: jest.fn().mockResolvedValue('pro') };

describe('LifeMapService', () => {
  let em: any;
  let vedic: any;
  let identity: any;
  let notifications: any;
  let entitlement: any;
  let service: LifeMapService;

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
    service = new LifeMapService(
      em,
      vedic,
      identity,
      notifications,
      entitlement,
    );
  });

  describe('getOrGenerate — gating', () => {
    it('journal-mode user → AUTH-003 (REQ-INTP-001)', async () => {
      em.findOne.mockImplementation((entity: any) => {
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
      // Scope context is folded into the content (prefix), per REQ-INTP scope handling.
      expect(res.content).toBe(
        'Focus this week interpretation for the career domain on the period beginning 2026-08-22.\n\nhi',
      );
      expect(vedic.deepDive).toHaveBeenCalled();
    });
  });

  describe('getOrGenerate — cache + generation', () => {
    it('cache miss → deepDive called with mapped topic + customerId; result persisted; second call returns cached (no 2nd deepDive)', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      em.findOne.mockImplementation((entity: any) => {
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
      // Scope context is folded into the content (prefix) per REQ-INTP scope handling.
      expect(first.content).toBe(
        'Focus this week interpretation for the health domain on the period beginning 2026-08-22.\n\npart1part2',
      );
      expect(vedic.deepDive).toHaveBeenCalledTimes(1);
      const req = vedic.deepDive.mock.calls[0][0];
      expect(req.topic).toBe(DOMAIN_TOPIC_MAP[InterpretationDomain.HEALTH]); // 'health'
      expect(req.customerId).toBe('c1');
      expect(req.personaId).toBe('digital-soulmate');
      expect(em.persist).toHaveBeenCalled();

      // Second call: cache hit (findOne returns the row), no second deepDive.
      em.findOne.mockImplementation((entity: any) => {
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

    it('user-selected persona: forwarded to the engine, folded into the cache key + persisted row', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const capturedWhere: any[] = [];
      em.findOne.mockImplementation((entity: any, where: any) => {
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

      // The engine call carries the user's chosen persona (not the default).
      expect(vedic.deepDive.mock.calls[0][0].personaId).toBe(
        'classical-jyotishi',
      );
      // The cache lookup keyed the row by personaId so a different voice won't
      // be served a cached interpretation generated under another persona.
      const interpLookup = capturedWhere.find(
        (c) => c.entity === Interpretation,
      );
      expect(interpLookup.where).toMatchObject({
        personaId: 'classical-jyotishi',
      });
      // The generated row persists the persona.
      expect(em.create).toHaveBeenCalledWith(
        Interpretation,
        expect.objectContaining({ personaId: 'classical-jyotishi' }),
        expect.any(Object),
      );
      expect(res.personaId).toBe('classical-jyotishi');
    });

    it('user-selected language: forwarded to the engine, folded into the cache key + persisted row', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      const capturedWhere: any[] = [];
      em.findOne.mockImplementation((entity: any, where: any) => {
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
      // The cache lookup keyed the row by language so a different language won't
      // be served a cached interpretation generated under another language.
      const interpLookup = capturedWhere.find(
        (c) => c.entity === Interpretation,
      );
      expect(interpLookup.where).toMatchObject({ language: 'ja' });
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
      expect(interpLookup.where).toMatchObject({ language: 'vi' });
    });

    it('folds scope/date into the prompt context (no SDK date param)', async () => {
      entitlement.getTier.mockResolvedValue('pro');
      em.findOne.mockImplementation((entity: any) => {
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

  describe('getOrGenerate — engine failure', () => {
    it('JyotishError → AI-001 surfaced, no Interpretation row written', async () => {
      em.findOne.mockImplementation((entity: any) => {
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
  });

  describe('generateAhaMoment — idempotency + notify', () => {
    it('idempotent: second call is a no-op when aha_consumed', async () => {
      const u = user({ ahaConsumed: true });
      em.findOne.mockImplementation((entity: any) => {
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
  });

  describe('listInterpretations — pagination', () => {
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
  });
});
