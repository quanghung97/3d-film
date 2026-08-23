// @ts-nocheck
import { validate } from 'class-validator';

import { CreateTurnDto } from '@/modules/ask/dto/create-turn.dto';
import { ReportTurnDto } from '@/modules/ask/dto/report-turn.dto';
import { ASK_QUESTION_MAX } from '@/modules/ask/constants';

async function errorsFor(dto: object): Promise<string[]> {
  const errs = await validate(dto);
  return errs.flatMap((e: any) => Object.keys(e.constraints ?? {}));
}

describe('Ask DTO validation', () => {
  it('send-ask-invalid: rejects an empty question (VAL-001, no quota deduction)', async () => {
    const dto = new CreateTurnDto();
    dto.question = '';
    const codes = await errorsFor(dto);
    expect(codes.length).toBeGreaterThan(0);
  });

  it('send-ask-invalid: rejects a question over the max length (VAL-001)', async () => {
    const dto = new CreateTurnDto();
    dto.question = 'x'.repeat(ASK_QUESTION_MAX + 1);
    const codes = await errorsFor(dto);
    expect(codes).toContain('maxLength');
  });

  it('accepts a valid question (≤ max length, non-empty)', async () => {
    const dto = new CreateTurnDto();
    dto.question = 'What does my chart say about career?';
    expect(await errorsFor(dto)).toEqual([]);
  });

  it('rejects a report with an empty reason', async () => {
    const dto = new ReportTurnDto();
    dto.reason = '';
    expect((await errorsFor(dto)).length).toBeGreaterThan(0);
  });

  it('send-ask-persona: accepts a catalog personaId and rejects an unknown one (VAL-001)', async () => {
    const valid = new CreateTurnDto();
    valid.question = 'What does my chart say about career?';
    valid.personaId = 'classical-jyotishi';
    expect(await errorsFor(valid)).toEqual([]);

    const invalid = new CreateTurnDto();
    invalid.question = 'What does my chart say about career?';
    invalid.personaId = 'unknown-voice';
    const codes = await errorsFor(invalid);
    expect(codes).toContain('isIn');
  });

  it('send-ask-persona: personaId is optional (omitted → valid)', async () => {
    const dto = new CreateTurnDto();
    dto.question = 'What does my chart say about career?';
    expect(await errorsFor(dto)).toEqual([]);
  });

  it('send-ask-language: accepts a catalog language and rejects an unknown one (VAL-001)', async () => {
    const valid = new CreateTurnDto();
    valid.question = 'What does my chart say about career?';
    valid.language = 'es';
    expect(await errorsFor(valid)).toEqual([]);

    const invalid = new CreateTurnDto();
    invalid.question = 'What does my chart say about career?';
    invalid.language = 'xx';
    const codes = await errorsFor(invalid);
    expect(codes).toContain('isIn');
  });

  it('send-ask-language: language is optional (omitted → valid)', async () => {
    const dto = new CreateTurnDto();
    dto.question = 'What does my chart say about career?';
    expect(await errorsFor(dto)).toEqual([]);
  });
});
