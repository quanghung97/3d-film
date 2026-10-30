// @ts-nocheck
import { ValidationPipe } from '@nestjs/common';
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import {
  ConversationTransitDto,
  CreateConversationDto,
  CreateMessageDto,
  ConversationDetailQueryDto,
  MarkConversationReadDto,
  ReportMessageDto,
  StreamEventsQueryDto,
} from '@/modules/conversation/dto';
import {
  CONVERSATION_QUESTION_MAX,
  CONVERSATION_QUOTE_MAX,
} from '@/modules/conversation/constants';
import {
  ConversationMode,
  ConversationPersonaId,
} from '@/modules/conversation/enums';

async function errorsFor(dto: object): Promise<string[]> {
  const errors = await validate(dto);
  return errors.flatMap((error: any) => Object.keys(error.constraints ?? {}));
}

const UUID = '2f1c2d7e-6e72-44ba-bc2e-1ac8e3f76d53';

function validConversationDto(): CreateConversationDto {
  const dto = new CreateConversationDto();
  dto.clientMessageId = UUID;
  dto.message = 'Help me understand this season of my life.';
  dto.mode = ConversationMode.WESTERN;
  dto.readingVoice = 'beginner_friendly';
  dto.readingLength = 'brief';
  dto.language = 'en';
  dto.currentLatitude = 10.8231;
  dto.currentLongitude = 106.6297;
  return dto;
}

describe('Conversation realtime DTO validation', () => {
  it('accepts the complete first-turn request, including zero coordinates', async () => {
    const dto = validConversationDto();
    dto.currentLatitude = 0;
    dto.currentLongitude = 0;

    expect(await errorsFor(dto)).toEqual([]);
  });

  it('accepts a first-turn request without location coordinates', async () => {
    const dto = validConversationDto();
    dto.currentLatitude = undefined;
    dto.currentLongitude = undefined;

    expect(await errorsFor(dto)).toEqual([]);
  });

  it('requires readingVoice on the first turn', async () => {
    const dto = validConversationDto();
    dto.readingVoice = undefined;
    expect(await errorsFor(dto)).toContain('isEnum');
  });

  it('requires a UUID client message id, mode, language, and an all-or-none coordinate pair', async () => {
    const dto = new CreateConversationDto();
    dto.clientMessageId = 'not-a-uuid';
    dto.message = 'A question';

    const codes = await errorsFor(dto);
    expect(codes).toEqual(expect.arrayContaining(['isUuid', 'isEnum']));

    const partial = validConversationDto();
    partial.currentLongitude = undefined;
    expect(await errorsFor(partial)).toContain('isNumber');
  });

  it('rejects empty, whitespace-only, and overlong messages', async () => {
    const empty = validConversationDto();
    empty.message = '';
    expect(await errorsFor(empty)).toEqual(
      expect.arrayContaining(['isNotEmpty', 'matches']),
    );

    const whitespace = validConversationDto();
    whitespace.message = '   \n\t';
    expect(await errorsFor(whitespace)).toContain('matches');

    const tooLong = validConversationDto();
    tooLong.message = 'x'.repeat(CONVERSATION_QUESTION_MAX + 1);
    expect(await errorsFor(tooLong)).toContain('maxLength');
  });

  it('rejects non-finite coordinates', async () => {
    const dto = validConversationDto();
    dto.currentLatitude = Number.NaN;
    dto.currentLongitude = Number.POSITIVE_INFINITY;

    const codes = await errorsFor(dto);
    expect(codes.filter((code) => code === 'isNumber')).toHaveLength(2);
  });

  it('accepts mode and reading preferences while rejecting persona overrides', async () => {
    const dto = validConversationDto();
    const pipe = new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    });

    await expect(
      pipe.transform(
        { ...dto, personaId: ConversationPersonaId.DIGITAL_SOULMATE },
        { type: 'body', metatype: CreateConversationDto },
      ),
    ).rejects.toBeDefined();
  });

  it('requires only client message id and message for follow-ups', async () => {
    const dto = new CreateMessageDto();
    dto.clientMessageId = UUID;
    dto.message = 'And what should I focus on next?';
    expect(await errorsFor(dto)).toEqual([]);

    const invalid = new CreateMessageDto();
    invalid.clientMessageId = UUID;
    invalid.message = ' ';
    expect(await errorsFor(invalid)).toContain('matches');
  });

  it('rejects an empty report reason', async () => {
    const dto = new ReportMessageDto();
    dto.reason = ' ';
    expect(await errorsFor(dto)).toContain('matches');
  });

  it('rejects a stream cursor that exceeds JavaScript safe integer precision', async () => {
    const dto = new StreamEventsQueryDto();
    dto.after = Number.MAX_SAFE_INTEGER + 1;
    expect(await errorsFor(dto)).toContain('max');
  });

  it('rejects the legacy before cursor for conversation detail queries', async () => {
    const pipe = new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    });

    await expect(
      pipe.transform(
        { before: 'legacy-cursor', limit: 20 },
        {
          type: 'query',
          metatype: ConversationDetailQueryDto,
        },
      ),
    ).rejects.toBeDefined();
  });
});

const TRANSIT = {
  eventId: 'evt-mars-leo-20261005',
  title: 'Mars enters Leo',
  planet: 'Mars',
  occursAt: '2026-10-05T03:12:00Z',
  description: 'Mars brings **drive** to your creative house.',
};
const QUOTE = 'Mars brings drive to your creative house.';
const CARD_CONTEXT = {
  astroNote: 'Mars transits your 5th house during your Mars period.',
  entryAt: '2026-10-05T03:12:00.000Z',
  exitAt: '2026-11-20T08:00:00.000Z',
};

function transitBody(overrides: object = {}) {
  return {
    ...validConversationDto(),
    transit: { ...TRANSIT },
    quote: QUOTE,
    ...overrides,
  };
}

/** Validates like the global pipe does: transform, then whitelist nested objects. */
async function bodyErrorsFor(
  body: object,
  metatype = CreateConversationDto,
): Promise<string[]> {
  const errors = await validate(plainToInstance(metatype, body), {
    whitelist: true,
    forbidNonWhitelisted: true,
  });
  return constraintPaths(errors);
}

/** Flattens nested errors to `path:constraint`, e.g. `transit.title:maxLength`. */
function constraintPaths(errors: any[], parent = ''): string[] {
  return errors.flatMap((error) => {
    const path = parent ? `${parent}.${error.property}` : error.property;
    return [
      ...Object.keys(error.constraints ?? {}).map(
        (constraint) => `${path}:${constraint}`,
      ),
      ...constraintPaths(error.children ?? [], path),
    ];
  });
}

describe('Conversation transit and quote DTO validation', () => {
  const pipe = new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
  });

  it('accepts a first turn with a transit snapshot and a quote, and a transit without description or quote', async () => {
    expect(await bodyErrorsFor(transitBody())).toEqual([]);

    const { description: _description, ...withoutDescription } = TRANSIT;
    expect(
      await bodyErrorsFor(
        transitBody({ transit: withoutDescription, quote: undefined }),
      ),
    ).toEqual([]);

    const transformed = await pipe.transform(transitBody(), {
      type: 'body',
      metatype: CreateConversationDto,
    });
    expect(transformed.transit).toBeInstanceOf(ConversationTransitDto);
    expect(transformed.transit).toEqual(TRANSIT);
    expect(transformed.quote).toBe(QUOTE);
  });

  it('rejects a blank or overlong quote', async () => {
    expect(await bodyErrorsFor(transitBody({ quote: '' }))).toContain(
      'quote:matches',
    );
    expect(await bodyErrorsFor(transitBody({ quote: '  \n\t' }))).toContain(
      'quote:matches',
    );
    expect(
      await bodyErrorsFor(
        transitBody({ quote: 'x'.repeat(CONVERSATION_QUOTE_MAX + 1) }),
      ),
    ).toEqual(['quote:maxLength']);
    expect(
      await bodyErrorsFor(
        transitBody({ quote: 'x'.repeat(CONVERSATION_QUOTE_MAX) }),
      ),
    ).toEqual([]);
  });

  it('rejects a blank or overlong transit title and the other transit limits', async () => {
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, title: 'x'.repeat(201) } }),
      ),
    ).toEqual(['transit.title:maxLength']);
    expect(
      await bodyErrorsFor(transitBody({ transit: { ...TRANSIT, title: ' ' } })),
    ).toContain('transit.title:matches');
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, eventId: 'x'.repeat(129) } }),
      ),
    ).toEqual(['transit.eventId:maxLength']);
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, planet: 'x'.repeat(33) } }),
      ),
    ).toEqual(['transit.planet:maxLength']);
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, description: 'x'.repeat(4001) } }),
      ),
    ).toEqual(['transit.description:maxLength']);
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, occursAt: 'next Tuesday' } }),
      ),
    ).toEqual(['transit.occursAt:isIso8601']);
  });

  it('accepts the upcoming-transit card context: astroNote, entryAt and exitAt, each optional', async () => {
    const withCardContext = { ...TRANSIT, ...CARD_CONTEXT };
    expect(
      await bodyErrorsFor(transitBody({ transit: withCardContext })),
    ).toEqual([]);
    for (const field of Object.keys(CARD_CONTEXT)) {
      const { [field]: _omitted, ...transit } = withCardContext;
      expect(await bodyErrorsFor(transitBody({ transit }))).toEqual([]);
    }
    expect(
      await bodyErrorsFor(
        transitBody({
          transit: { ...TRANSIT, astroNote: 'x'.repeat(2000) },
        }),
      ),
    ).toEqual([]);

    const transformed = await pipe.transform(
      transitBody({ transit: withCardContext }),
      { type: 'body', metatype: CreateConversationDto },
    );
    expect(transformed.transit).toEqual(withCardContext);
  });

  it('rejects an overlong astroNote and a non-ISO window', async () => {
    expect(
      await bodyErrorsFor(
        transitBody({
          transit: { ...TRANSIT, astroNote: 'x'.repeat(2001) },
        }),
      ),
    ).toEqual(['transit.astroNote:maxLength']);
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, astroNote: 42 } }),
      ),
    ).toContain('transit.astroNote:isString');
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, entryAt: 'next Tuesday' } }),
      ),
    ).toEqual(['transit.entryAt:isIso8601']);
    expect(
      await bodyErrorsFor(
        transitBody({ transit: { ...TRANSIT, exitAt: 'in a month' } }),
      ),
    ).toEqual(['transit.exitAt:isIso8601']);
  });

  it('rejects an unknown key inside transit', async () => {
    const body = transitBody({ transit: { ...TRANSIT, mood: 'fiery' } });

    expect(await bodyErrorsFor(body)).toEqual([
      'transit.mood:whitelistValidation',
    ]);
    await expect(
      pipe.transform(body, { type: 'body', metatype: CreateConversationDto }),
    ).rejects.toBeDefined();
  });

  it('rejects a transit missing a required field, or one that is not an object', async () => {
    for (const field of ['eventId', 'title', 'planet', 'occursAt']) {
      const { [field]: _omitted, ...transit } = TRANSIT;
      const codes = await bodyErrorsFor(transitBody({ transit }));
      expect(codes.length).toBeGreaterThan(0);
      expect(codes.every((code) => code.startsWith(`transit.${field}:`))).toBe(
        true,
      );
    }

    expect(await bodyErrorsFor(transitBody({ transit: [] }))).toContain(
      'transit:isObject',
    );
  });

  it('keeps follow-ups free of transit and quote', async () => {
    expect(
      await bodyErrorsFor(
        { clientMessageId: UUID, message: 'And next?', quote: QUOTE },
        CreateMessageDto,
      ),
    ).toEqual(['quote:whitelistValidation']);
  });
});

describe('MarkConversationReadDto', () => {
  it('accepts an empty body and a UUID assistantMessageId', async () => {
    expect(await errorsFor(new MarkConversationReadDto())).toEqual([]);
    const dto = new MarkConversationReadDto();
    dto.assistantMessageId = UUID;
    expect(await errorsFor(dto)).toEqual([]);
  });

  it('rejects a non-UUID assistantMessageId', async () => {
    const dto = new MarkConversationReadDto();
    dto.assistantMessageId = 'not-a-uuid';
    expect(await errorsFor(dto)).toContain('isUuid');
  });
});
