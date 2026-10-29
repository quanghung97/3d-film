// @ts-nocheck
import { jest } from '@jest/globals';
import { VedicDashaService } from '@/modules/vedic/services/vedic-dasha.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { User } from '@/modules/users/entities/user.entity';

describe('VedicDashaService birth-time eligibility', () => {
  const dto = {
    antarPlanet: 'Sun',
    antarStartDate: '2026-01-01',
    antarEndDate: '2027-01-01',
  };
  function harness(accessMode = 'life_map', overrides = {}) {
    const birthData = {
      chartId: 'saved-chart',
      birthTime: '10:30:00',
      timeVerified: true,
      ...overrides,
    };
    const em = {
      findOne: jest.fn(async (entity) =>
        entity === User
          ? { accessMode, language: 'en' }
          : entity === BirthData
            ? birthData
            : null,
      ),
    };
    const periods = {
      computePratyantardasha: jest
        .fn()
        .mockResolvedValue({ pratyantardasas: [] }),
    };
    return { service: new VedicDashaService(em, periods), periods };
  }

  it.each([
    ['journal', 'journal', { timeVerified: true }],
    ['unverified', 'life_map', { timeVerified: false }],
    ['missing birth time', 'life_map', { birthTime: undefined }],
  ])(
    'blocks %s users before the personalized period cache or Core call',
    async (_label, accessMode, overrides) => {
      const { service, periods } = harness(accessMode, overrides);
      await expect(
        service.computePratyantardasha('u1', dto),
      ).rejects.toMatchObject({ code: 'AUTH-003', status: 401 });
      expect(periods.computePratyantardasha).not.toHaveBeenCalled();
    },
  );

  it('allows a verified rectified chart without consulting the original onboarding answer', async () => {
    const { service, periods } = harness();
    await expect(service.computePratyantardasha('u1', dto)).resolves.toEqual({
      pratyantardasas: [],
    });
    expect(periods.computePratyantardasha).toHaveBeenCalledWith(
      { ...dto, chartId: 'saved-chart' },
      expect.objectContaining({ userId: 'u1', language: 'en' }),
    );
  });

  it('preserves the legacy calculation for eligible users without a chart reference', async () => {
    const { service, periods } = harness('life_map', { chartId: undefined });
    await service.computePratyantardasha('u1', dto);
    expect(periods.computePratyantardasha).toHaveBeenCalledWith(dto, undefined);
  });
});
