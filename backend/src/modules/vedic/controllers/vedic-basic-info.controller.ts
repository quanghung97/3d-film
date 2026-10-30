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
import { Language } from '@common/enums';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import {
  BasicMansionsQueryDto,
  BasicPlanetsQueryDto,
  BasicTwelveQueryDto,
} from '../dto';
import type { BasicInfoLanguage } from '../interfaces';
import { VedicBasicInfoService } from '../services/vedic-basic-info.service';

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
          language: { type: 'string', enum: Object.values(Language) },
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
    'Supported app language; a valid authenticated user language takes precedence.',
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
  status: 500,
  description: 'SRV-001 — internal catalog error',
  schema: errorSchema,
})
@Controller('vedic/basic-info')
@UseGuards(JwtAuthGuard)
export class VedicBasicInfoController {
  constructor(private readonly basicInfo: VedicBasicInfoService) {}

  @Get('houses')
  @ApiOperation({ summary: 'Read localized house meanings from backend cache' })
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
    return this.basicInfo.getCatalog(
      'houses',
      query,
      this.language(user, language),
    );
  }

  @Get('signs')
  @ApiOperation({ summary: 'Read localized sign meanings from backend cache' })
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
    return this.basicInfo.getCatalog(
      'signs',
      query,
      this.language(user, language),
    );
  }

  @Get('planets')
  @ApiOperation({
    summary: 'Read localized meanings for nine planets from backend cache',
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
    return this.basicInfo.getCatalog(
      'planets',
      query,
      this.language(user, language),
    );
  }

  @Get('mansions')
  @ApiOperation({
    summary:
      'Read localized mansion meanings with all four segments from backend cache',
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
    return this.basicInfo.getCatalog(
      'mansions',
      query,
      this.language(user, language),
    );
  }

  private language(
    user: { language?: unknown } | undefined,
    resolved: string,
  ): BasicInfoLanguage {
    const supported = Object.values(Language) as string[];
    if (typeof user?.language === 'string' && supported.includes(user.language))
      return user.language as BasicInfoLanguage;
    const language = resolved.toLowerCase().split('-')[0];
    return supported.includes(language)
      ? (language as BasicInfoLanguage)
      : Language.EN;
  }
}
