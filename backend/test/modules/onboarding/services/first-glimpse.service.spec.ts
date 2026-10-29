// @ts-nocheck
import { jest } from '@jest/globals';
import { UnauthorizedException } from '@nestjs/common';
import { OnboardingService } from '@/modules/onboarding/services/onboarding.service';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';

describe('First Glimpse saved signatures', () => {
  const signature = {
    id: 's1',
    content: {
      en: { insight: 'English', question: 'Why?' },
      vi: { insight: 'Vietnamese', question: 'How?' },
    },
  };
  function harness(
    user = {
      onboardingCompleted: true,
      language: 'vi',
      accessMode: 'life_map',
    },
    chartResult = { signatures: [signature] },
    birthOverrides = {},
  ) {
    const em = {
      findOne: jest.fn(async (entity) =>
        entity === User
          ? user && { accessMode: 'life_map', ...user }
          : {
              birthTime: '10:30:00',
              timeVerified: true,
              chartResult,
              ...birthOverrides,
            },
      ),
      flush: jest.fn(),
    };
    const identity = { bootstrap: jest.fn(), getOrHeal: jest.fn() };
    const lifeMap = { generateAhaMoment: jest.fn() };
    return {
      em,
      identity,
      lifeMap,
      service: new OnboardingService(em, identity, null, lifeMap, {}, {}),
    };
  }
  it.each([
    ['vi', 'Vietnamese'],
    ['en', 'English'],
    ['fr', 'English'],
  ])(
    'localizes persisted signatures for %s without mutations',
    async (language, insight) => {
      const { service, em, identity, lifeMap } = harness({
        onboardingCompleted: true,
        language,
        accessMode: 'life_map',
      });
      await expect(service.getFirstGlimpse('owner')).resolves.toEqual({
        signatures: [
          { id: 's1', insight, question: language === 'vi' ? 'How?' : 'Why?' },
        ],
      });
      expect(em.findOne).toHaveBeenCalledWith(
        BirthData,
        { ownerUserId: 'owner' },
        { fields: ['id', 'birthTime', 'timeVerified', 'chartResult'] },
      );
      expect(em.flush).not.toHaveBeenCalled();
      expect(identity.bootstrap).not.toHaveBeenCalled();
      expect(identity.getOrHeal).not.toHaveBeenCalled();
      expect(lifeMap.generateAhaMoment).not.toHaveBeenCalled();
    },
  );
  it.each([
    ['journal', 'journal', { timeVerified: true }],
    ['unverified', 'life_map', { timeVerified: false }],
    ['missing birth time', 'life_map', { birthTime: undefined }],
  ])(
    'hides saved signatures for %s users',
    async (_label, accessMode, birthOverrides) => {
      const { service, identity, lifeMap, em } = harness(
        { onboardingCompleted: true, language: 'vi', accessMode },
        { signatures: [signature] },
        birthOverrides,
      );
      await expect(service.getFirstGlimpse('owner')).resolves.toEqual({
        signatures: [],
      });
      expect(identity.bootstrap).not.toHaveBeenCalled();
      expect(identity.getOrHeal).not.toHaveBeenCalled();
      expect(lifeMap.generateAhaMoment).not.toHaveBeenCalled();
      expect(em.flush).not.toHaveBeenCalled();
    },
  );
  it.each([undefined, {}, { signatures: [] }])(
    'returns an explicit empty collection for unavailable chart data',
    async (chart) => {
      const { service } = harness(
        { onboardingCompleted: true, language: 'vi' },
        chart,
      );
      // Undefined is represented by a missing snapshot, not a default fixture.
      if (chart === undefined) {
        const { service: missing, em } = harness();
        em.findOne.mockImplementation(async (entity) =>
          entity === User ? { onboardingCompleted: true } : null,
        );
        await expect(missing.getFirstGlimpse('owner')).resolves.toEqual({
          signatures: [],
        });
      } else
        await expect(service.getFirstGlimpse('owner')).resolves.toEqual({
          signatures: [],
        });
    },
  );
  it('does not query a chart before consent completes', async () => {
    const { service, em } = harness({ onboardingCompleted: false });
    await expect(service.getFirstGlimpse('owner')).resolves.toEqual({
      signatures: [],
    });
    expect(em.findOne).toHaveBeenCalledTimes(1);
  });
  it('rejects a deleted account instead of exposing chart data', async () => {
    const { service, em } = harness(null);
    await expect(service.getFirstGlimpse('owner')).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
    expect(em.findOne).toHaveBeenCalledTimes(1);
  });
});
