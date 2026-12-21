// @ts-nocheck
import { jest } from '@jest/globals';
import { RequestMethod } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { DECORATORS } from '@nestjs/swagger';

import { OnboardingController } from '@/modules/onboarding/controllers/onboarding.controller';
import { OnboardingService } from '@/modules/onboarding/services/onboarding.service';
import { BirthPlaceSearchService } from '@/modules/onboarding/services/birth-place-search.service';
import { LegacyBirthTimeService } from '@/modules/onboarding/services/legacy-birth-time.service';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';

const USER_ID = '11111111-1111-1111-1111-111111111111';

describe('OnboardingController', () => {
  let controller: OnboardingController;
  const onboardingService = {
    update: jest.fn(),
    updatePreferences: jest.fn(),
  };
  const birthPlaceSearch = {
    search: jest.fn(),
  };
  const legacyBirthTime = {
    completeBirthTime: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [OnboardingController],
      providers: [
        { provide: OnboardingService, useValue: onboardingService },
        { provide: BirthPlaceSearchService, useValue: birthPlaceSearch },
        { provide: LegacyBirthTimeService, useValue: legacyBirthTime },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(OnboardingController);
  });

  describe('GET onboarding/birth-places/search', () => {
    it('delegates the validated query to BirthPlaceSearchService', async () => {
      const query = { q: 'Tiên Điền' };
      const expected = [{ placeId: 1, displayName: 'Tiên Điền' }];
      birthPlaceSearch.search.mockResolvedValue(expected);

      const result = await controller.searchBirthPlaces(query);

      expect(birthPlaceSearch.search).toHaveBeenCalledWith(query.q);
      expect(result).toBe(expected);
    });
  });

  describe('PATCH onboarding', () => {
    it('documents the two 200 response variants', () => {
      const responses = Reflect.getMetadata(
        DECORATORS.API_RESPONSE,
        OnboardingController.prototype.update,
      );

      expect(responses[200].description).toContain(
        'profile through readingLength: canonical standard envelope',
      );
      expect(responses[200].description).toContain(
        'consent: raw full auth session',
      );
    });

    it('delegates the declared checkpoint to OnboardingService.update', async () => {
      const dto = { checkpoint: 'profile', name: 'Alice' };
      const expected = {
        success: true,
        message: 'Onboarding checkpoint saved',
        data: { next_required_checkpoint: 'birthDate' },
      };
      onboardingService.update.mockResolvedValue(expected);

      const result = await controller.update(USER_ID, dto);

      expect(onboardingService.update).toHaveBeenCalledWith(USER_ID, dto);
      expect(result).toBe(expected);
    });
  });

  describe('PATCH onboarding/birth-time', () => {
    it('delegates the validated dto to LegacyBirthTimeService', async () => {
      const dto = { birth_time: '10:30:00' };
      const expected = { access_mode: 'life_map' };
      legacyBirthTime.completeBirthTime.mockResolvedValue(expected);

      const result = await controller.completeBirthTime(USER_ID, dto);

      expect(legacyBirthTime.completeBirthTime).toHaveBeenCalledWith(
        USER_ID,
        dto,
      );
      expect(result).toBe(expected);
    });

    it('is routed as PATCH onboarding/birth-time with HTTP 200', () => {
      const handler = OnboardingController.prototype.completeBirthTime;
      expect(Reflect.getMetadata('path', handler)).toBe(
        'onboarding/birth-time',
      );
      expect(Reflect.getMetadata('method', handler)).toBe(RequestMethod.PATCH);
      expect(Reflect.getMetadata('__httpCode__', handler)).toBe(200);
    });
  });

  describe('PATCH users/me/preferences', () => {
    it('delegates to OnboardingService.updatePreferences with the caller id and dto', async () => {
      const dto = { preferred_interpretation_style: 'warm_friend' };
      const expected = {
        preferred_interpretation_style: 'warm_friend',
        preferred_interpretation_length: 'brief',
      };
      onboardingService.updatePreferences.mockResolvedValue(expected);

      const result = await controller.updatePreferences(USER_ID, dto);

      expect(onboardingService.updatePreferences).toHaveBeenCalledWith(
        USER_ID,
        dto,
      );
      expect(result).toBe(expected);
    });
  });
});
