import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiHeader,
  ApiOperation,
  ApiQuery,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import type { ApiResponseSchemaHost } from '@nestjs/swagger';
import { I18nLang } from 'nestjs-i18n';
import { CurrentUser } from '@common/decorators';
import { AppException } from '@common/exceptions';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import {
  BasicMansionsQueryDto,
  BasicPlanetsQueryDto,
  BasicTwelveQueryDto,
} from '../dto';
import type { BasicInfoLanguage } from '../interfaces';
import {
  VedicRestClient,
  VedicRestError,
} from '../services/vedic-rest-client.service';

const errorSchema: ApiResponseSchemaHost['schema'] = {
  type: 'object',
  required: ['success', 'message', 'data', 'error'],
  properties: {
    success: { type: 'boolean', example: false },
    message: { type: 'string' },
    data: { type: 'object', nullable: true, example: null },
    error: {
      type: 'object',
      required: ['code', 'fields'],
      properties: {
        code: { type: 'string', example: 'VAL-001' },
        fields: {
          type: 'object',
          additionalProperties: { type: 'array', items: { type: 'string' } },
        },
      },
    },
  },
};

function responseSchema(
  idType: 'integer' | 'string',
  mansions = false,
): ApiResponseSchemaHost['schema'] {
  const properties: Record<string, ApiResponseSchemaHost['schema']> = {
    id: { type: idType },
    name: { type: 'string' },
    meaning: { type: 'string' },
  };
  if (mansions)
    properties.segments = {
      type: 'array',
      minItems: 4,
      maxItems: 4,
      items: {
        type: 'object',
        required: ['number', 'meaning'],
        properties: {
          number: { type: 'integer', enum: [1, 2, 3, 4] },
          meaning: { type: 'string' },
        },
      },
    };
  return {
    type: 'object',
    required: ['success', 'message', 'data'],
    properties: {
      success: { type: 'boolean', example: true },
      message: { type: 'string', example: 'OK' },
      data: {
        type: 'object',
        required: ['mode', 'language', 'items'],
        properties: {
          mode: { type: 'string', enum: ['vedic', 'western'] },
          language: { type: 'string', enum: ['en', 'vi'] },
          items: {
            type: 'array',
            items: {
              type: 'object',
              required: Object.keys(properties),
              properties,
            },
          },
        },
      },
    },
  };
}

@ApiTags('Vedic')
@ApiBearerAuth()
@ApiQuery({
  name: 'mode',
  required: true,
  enum: ['vedic', 'western'],
  examples: { vedic: { value: 'vedic' }, western: { value: 'western' } },
})
@ApiHeader({
  name: 'Accept-Language',
  required: false,
  description:
    'English or Vietnamese; a valid authenticated user language takes precedence.',
})
@ApiResponse({
  status: 400,
  description: 'VAL-001 — invalid mode or IDs',
  schema: errorSchema,
})
@ApiResponse({
  status: 401,
  description: 'App user authentication required',
  schema: errorSchema,
})
@ApiResponse({
  status: 429,
  description: 'QUOTA-001 — partner rate limit exceeded',
  schema: errorSchema,
})
@ApiResponse({
  status: 502,
  description: 'SRV-001 — core-vedic request failed',
  schema: errorSchema,
})
@ApiResponse({
  status: 504,
  description: 'SRV-001 — core-vedic request timed out',
  schema: errorSchema,
})
@Controller('vedic/basic-info')
@UseGuards(JwtAuthGuard)
export class VedicBasicInfoController {
  constructor(private readonly vedic: VedicRestClient) {}

  @Get('houses')
  @ApiOperation({ summary: 'Read basic house meanings from core-vedic' })
  @ApiQuery({
    name: 'ids',
    required: false,
    style: 'form',
    explode: false,
    schema: {
      type: 'array',
      items: { type: 'integer', minimum: 1, maximum: 12 },
    },
  })
  @ApiResponse({ status: 200, schema: responseSchema('integer') })
  houses(
    @Query() query: BasicTwelveQueryDto,
    @I18nLang() language: string,
    @CurrentUser() user: { language?: unknown } | undefined,
  ) {
    return this.forward(
      this.vedic.getBasicHouses(query, this.language(user, language)),
    );
  }

  @Get('signs')
  @ApiOperation({ summary: 'Read basic zodiac sign meanings from core-vedic' })
  @ApiQuery({
    name: 'ids',
    required: false,
    style: 'form',
    explode: false,
    schema: {
      type: 'array',
      items: { type: 'integer', minimum: 1, maximum: 12 },
    },
  })
  @ApiResponse({ status: 200, schema: responseSchema('integer') })
  signs(
    @Query() query: BasicTwelveQueryDto,
    @I18nLang() language: string,
    @CurrentUser() user: { language?: unknown } | undefined,
  ) {
    return this.forward(
      this.vedic.getBasicSigns(query, this.language(user, language)),
    );
  }

  @Get('planets')
  @ApiOperation({
    summary: 'Read basic meanings for nine planets from core-vedic',
  })
  @ApiQuery({
    name: 'ids',
    required: false,
    style: 'form',
    explode: false,
    schema: {
      type: 'array',
      items: {
        type: 'string',
        enum: [
          'sun',
          'moon',
          'mars',
          'mercury',
          'jupiter',
          'venus',
          'saturn',
          'rahu',
          'ketu',
        ],
      },
    },
  })
  @ApiResponse({ status: 200, schema: responseSchema('string') })
  planets(
    @Query() query: BasicPlanetsQueryDto,
    @I18nLang() language: string,
    @CurrentUser() user: { language?: unknown } | undefined,
  ) {
    return this.forward(
      this.vedic.getBasicPlanets(query, this.language(user, language)),
    );
  }

  @Get('mansions')
  @ApiOperation({
    summary:
      'Read nakshatra/lunar mansion meanings with all four segments from core-vedic',
  })
  @ApiQuery({
    name: 'ids',
    required: false,
    style: 'form',
    explode: false,
    schema: {
      type: 'array',
      items: { type: 'integer', minimum: 1, maximum: 27 },
    },
  })
  @ApiResponse({ status: 200, schema: responseSchema('integer', true) })
  mansions(
    @Query() query: BasicMansionsQueryDto,
    @I18nLang() language: string,
    @CurrentUser() user: { language?: unknown } | undefined,
  ) {
    return this.forward(
      this.vedic.getBasicMansions(query, this.language(user, language)),
    );
  }

  private language(
    user: { language?: unknown } | undefined,
    resolved: string,
  ): BasicInfoLanguage {
    if (user?.language === 'vi' || user?.language === 'en')
      return user.language;
    return resolved.toLowerCase().split('-')[0] === 'vi' ? 'vi' : 'en';
  }

  private async forward<T>(request: Promise<T>): Promise<T> {
    try {
      return await request;
    } catch (error) {
      if (!(error instanceof VedicRestError)) throw error;
      if (error.status === 400) throw new AppException('VAL-001', 400);
      if (error.status === 429) throw new AppException('QUOTA-001', 429);
      throw new AppException('SRV-001', error.status === 504 ? 504 : 502);
    }
  }
}
