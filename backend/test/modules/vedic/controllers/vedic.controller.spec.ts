// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { validate } from 'class-validator';
import { DECORATORS } from '@nestjs/swagger';
import { CheckCuspDto, MuhurtaDto } from '@/modules/vedic/dto';

import { VedicController } from '@/modules/vedic/controllers/vedic.controller';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { personalizedCalendarFixture } from '../fixtures/personalized-calendar.fixture';

const USER_ID = '11111111-1111-1111-1111-111111111111';

describe('VedicController — personalized calendar / muhurta', () => {
  let controller: VedicController;
  const vedic = {
    listPersonas: jest.fn(),
    checkCusp: jest.fn(),
    personalizedCalendar: jest.fn(),
    muhurta: jest.fn(),
  };
  const identity = {
    getOrHeal: jest.fn(),
    resolveCurrentLocation: jest.fn(),
  };
  const calendar = { getRange: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [VedicController],
      providers: [
        { provide: VedicGrpcClient, useValue: vedic },
        { provide: CustomerChartResolverService, useValue: identity },
        { provide: CalendarMonthCacheService, useValue: calendar },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(VedicController);
  });

  describe('POST vedic/check-cusp', () => {
    const birth = {
      date: '1990-01-01',
      knownTime: '10:30:00',
      place: 'Hanoi',
      gender: 'other',
    };

    it('validates a request without orientation and keeps gender required', async () => {
      const dto = Object.assign(new CheckCuspDto(), birth);
      expect(await validate(dto)).toEqual([]);
      delete dto.gender;
      expect(await validate(dto)).toEqual(
        expect.arrayContaining([
          expect.objectContaining({ property: 'gender' }),
        ]),
      );
    });

    it('omits orientation from the request schema and rejects it as unknown', async () => {
      expect(
        Reflect.getMetadata(
          DECORATORS.API_MODEL_PROPERTIES_ARRAY,
          CheckCuspDto.prototype,
        ),
      ).not.toContain(':sexualOrientation');
      const dto = Object.assign(new CheckCuspDto(), birth, {
        sexualOrientation: 'other',
      });
      expect(
        await validate(dto, { whitelist: true, forbidNonWhitelisted: true }),
      ).toEqual(
        expect.arrayContaining([
          expect.objectContaining({
            property: 'sexualOrientation',
            constraints: { whitelistValidation: expect.any(String) },
          }),
        ]),
      );
    });

    it('forwards the birth probe without an orientation field', async () => {
      const result = {
        needsQa: false,
        ascSign: 'Aries',
        confidenceTier: 'Very High',
      };
      vedic.checkCusp.mockResolvedValue(result);

      await expect(controller.checkCusp(birth)).resolves.toBe(result);
      expect(vedic.checkCusp.mock.calls[0][0]).not.toHaveProperty(
        'sexualOrientation',
      );
      expect(vedic.checkCusp).toHaveBeenCalledWith(
        expect.objectContaining(birth),
      );
    });
  });

  describe('POST vedic/personalized-calendar', () => {
    it('uses the durable calendar cache instead of calling Core directly', async () => {
      const raw = personalizedCalendarFixture();
      const calendar = { getRange: jest.fn().mockResolvedValue(raw) };
      const cachedController = new VedicController(vedic, identity, calendar);
      identity.getOrHeal.mockResolvedValue({
        customerId: 'cust-1',
        chartId: 'ch-1',
      });
      vedic.personalizedCalendar.mockResolvedValue(raw);
      const dto = { from: '2026-08-01', to: '2026-08-31' };

      await expect(
        cachedController.personalizedCalendar(USER_ID, dto),
      ).resolves.toEqual(raw);

      expect(calendar.getRange).toHaveBeenCalledWith(USER_ID, dto);
      expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
    });

    it('preserves canonical month facts from the cache', async () => {
      const raw = personalizedCalendarFixture();
      calendar.getRange.mockResolvedValue(raw);

      const dto = { from: '2026-08-01', to: '2026-08-31' };
      const out = await controller.personalizedCalendar(USER_ID, dto);

      expect(calendar.getRange).toHaveBeenCalledWith(USER_ID, dto);
      expect(identity.getOrHeal).not.toHaveBeenCalled();
      expect(vedic.personalizedCalendar).not.toHaveBeenCalled();
      expect(JSON.parse(JSON.stringify(out))).toEqual(raw);
      expect(out.days[0].dayTags).toEqual(raw.days[0].dayTags);
      expect(out.days[0].personalPeriods).toEqual(raw.days[0].personalPeriods);
      expect(out.days[0]).not.toHaveProperty('personal');
      expect(out.days[0]).not.toHaveProperty('dayTag');
    });

    it('forwards explicit mode/language/timezone and every Western personal factor', async () => {
      const raw = personalizedCalendarFixture('western');
      calendar.getRange.mockResolvedValue(raw);
      const out = await controller.personalizedCalendar(USER_ID, {
        from: '2026-08-01',
        to: '2026-08-02',
        mode: 'western',
        language: 'en',
        currentTimezone: 'Asia/Tokyo',
      });
      expect(calendar.getRange).toHaveBeenCalledWith(
        USER_ID,
        expect.objectContaining({
          mode: 'western',
          language: 'en',
          currentTimezone: 'Asia/Tokyo',
        }),
      );
      expect(JSON.parse(JSON.stringify(out))).toEqual(raw);
      expect(out.days[0].personalPeriods[0]).toEqual(
        expect.objectContaining({
          moonSign: 'Aries',
          nakshatra: '',
          nakshatraLord: '',
          lunarMansion: 'The Red One',
          mansionLord: 'Moon',
        }),
      );
    });
  });

  describe('POST vedic/muhurta', () => {
    beforeEach(() => {
      identity.resolveCurrentLocation.mockImplementation(
        async (_userId, currentLatitude, currentLongitude) => ({
          currentLatitude,
          currentLongitude,
        }),
      );
    });

    it('accepts omitted coordinates so the backend can use the natal location', async () => {
      const dto = Object.assign(new MuhurtaDto(), {
        date: '2026-08-15',
        purpose: 'marriage',
      });
      expect(await validate(dto)).toEqual([]);
    });

    it.each([
      { currentLatitude: 21.0285 },
      { currentLongitude: 105.8542 },
      { currentLatitude: NaN, currentLongitude: 105.8542 },
    ])(
      'rejects an incomplete or invalid current pair: %j',
      async (location) => {
        const dto = Object.assign(new MuhurtaDto(), {
          date: '2026-08-15',
          purpose: 'marriage',
          ...location,
        });
        expect(await validate(dto)).not.toEqual([]);
      },
    );

    it('forwards resolved birth coordinates when current location is unavailable', async () => {
      identity.getOrHeal.mockResolvedValue({
        customerId: 'cust-2',
        chartId: 'ch-2',
      });
      identity.resolveCurrentLocation.mockResolvedValue({
        currentLatitude: 18.66,
        currentLongitude: 105.8,
      });
      vedic.muhurta.mockResolvedValue({ available: true, windows: [] });

      await controller.muhurta(USER_ID, {
        date: '2026-08-15',
        purpose: 'marriage',
      });

      expect(vedic.muhurta).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'cust-2',
          chartId: 'ch-2',
          currentLatitude: 18.66,
          currentLongitude: 105.8,
        }),
      );
      expect(identity.resolveCurrentLocation).toHaveBeenCalledWith(
        USER_ID,
        undefined,
        undefined,
      );
    });

    it('resolves customerId then delegates with the current location and defaults to western', async () => {
      identity.getOrHeal.mockResolvedValue({
        customerId: 'cust-2',
        chartId: 'ch-2',
      });
      const result = {
        available: true,
        windows: [],
        sunriseTime: '05:30',
        sunsetTime: '18:45',
      };
      vedic.muhurta.mockResolvedValue(result);

      const dto = {
        date: '2026-08-15',
        purpose: 'marriage',
        currentLatitude: 21.0285,
        currentLongitude: 105.8542,
      };
      const out = await controller.muhurta(USER_ID, dto);

      expect(identity.getOrHeal).toHaveBeenCalledWith(USER_ID);
      expect(vedic.muhurta).toHaveBeenCalledWith({
        customerId: 'cust-2',
        chartId: 'ch-2',
        date: '2026-08-15',
        purpose: 'marriage',
        mode: 'western',
        language: 'vi',
        currentTimezone: undefined,
        currentLatitude: 21.0285,
        currentLongitude: 105.8542,
      });
      expect(out).toBe(result);
    });

    it('does not call Core when no current or saved birth pair can be resolved', async () => {
      identity.getOrHeal.mockResolvedValue({
        customerId: 'cust-2',
        chartId: 'ch-2',
      });
      const failure = new Error('location unavailable');
      identity.resolveCurrentLocation.mockRejectedValue(failure);

      await expect(
        controller.muhurta(USER_ID, {
          date: '2026-08-15',
          purpose: 'marriage',
        }),
      ).rejects.toBe(failure);
      expect(vedic.muhurta).not.toHaveBeenCalled();
    });

    it.each(['vedic', 'western'])(
      'forwards an explicit %s mode unchanged',
      async (mode) => {
        identity.getOrHeal.mockResolvedValue({
          customerId: 'cust-2',
          chartId: 'ch-2',
        });

        await controller.muhurta(USER_ID, {
          date: '2026-08-15',
          purpose: 'marriage',
          mode,
          currentLatitude: 21.0285,
          currentLongitude: 105.8542,
        });

        expect(vedic.muhurta).toHaveBeenCalledWith(
          expect.objectContaining({ mode }),
        );
      },
    );
  });
});
