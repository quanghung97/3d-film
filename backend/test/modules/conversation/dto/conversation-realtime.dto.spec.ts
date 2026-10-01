// @ts-nocheck
import { ValidationPipe } from '@nestjs/common';
import { validate } from 'class-validator';

import {
  CreateConversationDto,
  CreateMessageDto,
  ConversationDetailQueryDto,
  ReportMessageDto,
  StreamEventsQueryDto,
} from '@/modules/conversation/dto';
import { CONVERSATION_QUESTION_MAX } from '@/modules/conversation/constants';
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
