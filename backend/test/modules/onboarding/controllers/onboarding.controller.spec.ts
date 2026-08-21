// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { OnboardingController } from '@/modules/onboarding/controllers/onboarding.controller';
import { OnboardingService } from '@/modules/onboarding/services/onboarding.service';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';

const USER_ID = '11111111-1111-1111-1111-111111111111';

describe('OnboardingController', () => {
  let controller: OnboardingController;
  const onboardingService = {
    complete: jest.fn(),
    updatePreferences: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [OnboardingController],
      providers: [{ provide: OnboardingService, useValue: onboardingService }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(OnboardingController);
  });

  describe('POST onboarding/complete', () => {
    it('delegates to OnboardingService.complete with the caller id and dto', async () => {
      const dto = { name: 'Alice' };
      const expected = { onboarding_completed: true, access_mode: 'life_map' };
      onboardingService.complete.mockResolvedValue(expected);

      const result = await controller.complete(USER_ID, dto);

      expect(onboardingService.complete).toHaveBeenCalledWith(USER_ID, dto);
      expect(result).toBe(expected);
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
