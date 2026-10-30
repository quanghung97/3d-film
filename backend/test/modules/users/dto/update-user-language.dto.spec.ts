// @ts-nocheck
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { UpdateUserLanguageDto } from '@/modules/users/dto/update-user-language.dto';
import { Language } from '@common/enums';

describe('UpdateUserLanguageDto', () => {
  it.each(Object.values(Language))(
    'accepts shared language %s',
    async (language) => {
      expect(
        await validate(plainToInstance(UpdateUserLanguageDto, { language })),
      ).toEqual([]);
    },
  );
  it.each([
    {},
    { language: null },
    { language: '' },
    { language: 'FR' },
    { language: 'fr-FR' },
    { language: 'xx' },
    { language: ['fr'] },
    { language: {} },
    { language: 1 },
  ])('rejects invalid input %j using VAL-001', async (body) => {
    const errors = await validate(plainToInstance(UpdateUserLanguageDto, body));
    expect(errors).not.toHaveLength(0);
    expect(Object.values(errors[0].constraints)).toContain('VAL-001');
  });
});
