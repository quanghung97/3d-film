// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { RequestMethod } from '@nestjs/common';
import {
  GUARDS_METADATA,
  METHOD_METADATA,
  PATH_METADATA,
} from '@nestjs/common/constants';
import { DECORATORS, DocumentBuilder, SwaggerModule } from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { HomeController } from '@/modules/home/controllers/home.controller';
import { HomeService } from '@/modules/home/services/home.service';
import {
  LifeMapChartResponseDto,
  UpcomingTransitsResponseDto,
} from '@/modules/home/dto';

describe('HomeController', () => {
  let controller: HomeController;
  let moduleRef;
  const homeService = {
    getUpcomingTransits: jest.fn(),
    syncLifeMapChart: jest.fn(),
    getLifeMapChart: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    moduleRef = await Test.createTestingModule({
      controllers: [HomeController],
      providers: [{ provide: HomeService, useValue: homeService }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(HomeController);
  });

  it('publishes the Core minimum-two fallback kind in the LifeMap OpenAPI contract', async () => {
    const app = moduleRef.createNestApplication();
    try {
      const document = SwaggerModule.createDocument(
        app,
        new DocumentBuilder().build(),
      );
      const response =
        document.paths['/home/lifemap/chart'].get.responses['200'];
      expect(response.content['application/json'].schema.$ref).toBe(
        '#/components/schemas/LifeMapChartResponseDto',
      );
      const schema = document.components.schemas[LifeMapChartResponseDto.name];
      for (const route of ['/home/lifemap/chart', '/home/lifemap/chart/sync']) {
        const operation = document.paths[route].post;
        expect(operation.requestBody.required).toBe(false);
        expect(
          operation.requestBody.content['application/json'].schema.$ref,
        ).toBe('#/components/schemas/LifeMapChartRequestDto');
        expect(
          (operation.parameters ?? []).some(
            (param) =>
              param.in === 'header' && param.name === 'Accept-Language',
          ),
        ).toBe(false);
      }
      expect(
        document.components.schemas.LifeMapChartRequestDto.properties.language.enum.toSorted(),
      ).toEqual(['en', 'vi']);
      expect(
        document.components.schemas.LifeMapChartRequestDto.properties.mode.enum,
      ).toEqual(['vedic', 'western']);

      expect(
        document.paths['/home/lifemap/chart/sync'].post.responses['200']
          .content['application/json'].schema.$ref,
      ).toBe('#/components/schemas/LifeMapChartResponseDto');
      expect(schema.properties.signatures.items.properties.kind.enum).toEqual(
        expect.arrayContaining(['house_influence', 'ascendant_segment']),
      );
    } finally {
      await app.close();
    }
  });

  it('exposes chart sync as an authenticated POST and delegates only the signed-in user id', async () => {
    const handler = HomeController.prototype.syncLifeMapChart;
    expect(Reflect.getMetadata(PATH_METADATA, handler)).toBe(
      'home/lifemap/chart/sync',
    );
    expect(Reflect.getMetadata(METHOD_METADATA, handler)).toBe(
      RequestMethod.POST,
    );
    expect(Reflect.getMetadata(GUARDS_METADATA, HomeController)).toContain(
      JwtAuthGuard,
    );
    const expected = { chartResult: { mode: 'vedic' }, signatures: [] };
    homeService.syncLifeMapChart.mockResolvedValue(expected);
    await expect(controller.syncLifeMapChart('u1')).resolves.toBe(expected);
    expect(homeService.syncLifeMapChart).toHaveBeenCalledWith(
      'u1',
      undefined,
      undefined,
    );
  });

  it('delegates body language and mode for cache queries and sync', async () => {
    const dto = { language: 'vi', mode: 'western' };
    await controller.queryLifeMapChart('u1', dto);
    expect(homeService.getLifeMapChart).toHaveBeenCalledWith(
      'u1',
      'vi',
      'western',
    );
    await controller.syncLifeMapChart('u1', dto);
    expect(homeService.syncLifeMapChart).toHaveBeenCalledWith(
      'u1',
      'vi',
      'western',
    );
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
