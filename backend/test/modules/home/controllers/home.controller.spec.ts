// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { RequestMethod } from '@nestjs/common';
import {
  GUARDS_METADATA,
  METHOD_METADATA,
  PATH_METADATA,
} from '@nestjs/common/constants';
import { DECORATORS } from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { HomeController } from '@/modules/home/controllers/home.controller';
import { HomeService } from '@/modules/home/services/home.service';
import { UpcomingTransitsResponseDto } from '@/modules/home/dto';

describe('HomeController', () => {
  let controller: HomeController;
  const homeService = { getUpcomingTransits: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [HomeController],
      providers: [{ provide: HomeService, useValue: homeService }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(HomeController);
  });

  describe('GET home/upcoming-transits', () => {
    const handler = () => HomeController.prototype.getUpcomingTransits;

    it('is a JWT-protected GET on home/upcoming-transits', () => {
      expect(Reflect.getMetadata(PATH_METADATA, handler())).toBe(
        'home/upcoming-transits',
      );
      expect(Reflect.getMetadata(METHOD_METADATA, handler())).toBe(
        RequestMethod.GET,
      );
      expect(Reflect.getMetadata(GUARDS_METADATA, HomeController)).toContain(
        JwtAuthGuard,
      );
    });

    it('documents the 200 body and the 503 engine failure', () => {
      const responses = Reflect.getMetadata(DECORATORS.API_RESPONSE, handler());

      expect(responses[200].type).toBe(UpcomingTransitsResponseDto);
      expect(responses[503].description).toContain('AI-001');
    });

    it('delegates to HomeService with the authenticated user id', async () => {
      const expected = { cards: [], asOf: 't', empty: true };
      homeService.getUpcomingTransits.mockResolvedValue(expected);

      const result = await controller.getUpcomingTransits('u1', {});

      expect(homeService.getUpcomingTransits).toHaveBeenCalledWith(
        'u1',
        undefined,
      );
      expect(result).toBe(expected);
    });
  });
});
