// @ts-nocheck
import fs from 'node:fs';
import path from 'node:path';
import { Test } from '@nestjs/testing';
import { I18nService } from 'nestjs-i18n';
import { I18nModule } from '@/i18n/i18n.module';
import { Language } from '@common/enums/language.enum';

const variants = {
  title: [],
  body: [],
  'body-both': ['cautionWindows', 'supportiveWindows'],
  'body-supportive': ['supportiveWindows'],
  'body-caution': ['cautionWindows'],
};
const args = {
  supportiveWindows: '09:00–11:00',
  cautionWindows: '16:00–18:00',
};
const placeholders = (text) =>
  [...text.matchAll(/\{(\w+)\}/g)].map((match) => match[1]).sort();

describe('Daily calendar localized copy', () => {
  let moduleRef, i18n;
  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({
      imports: [I18nModule],
    }).compile();
    await moduleRef.init();
    i18n = moduleRef.get(I18nService);
  });
  afterAll(async () => {
    await moduleRef?.close();
  });

  describe.each(Object.values(Language))('%s', (lang) => {
    const copy = JSON.parse(
      fs.readFileSync(
        path.join(process.cwd(), 'src', 'i18n', lang, 'notifications.json'),
        'utf8',
      ),
    )['daily-calendar'];

    it('defines every digest variant locally without relying on English fallback', () => {
      expect(Object.keys(copy ?? {}).sort()).toEqual(
        Object.keys(variants).sort(),
      );
    });

    it.each(Object.entries(variants))(
      '%s renders its timing arguments with no status emoji',
      (variant, expectedArgs) => {
        const template = copy?.[variant];
        expect(typeof template).toBe('string');
        expect(template.trim().length).toBeGreaterThan(0);
        expect(template).not.toMatch(/\p{Extended_Pictographic}/u);
        expect(placeholders(template)).toEqual(expectedArgs);
        if (lang === Language.AR) {
          for (const key of expectedArgs) {
            expect(template).toContain(`\u2066{${key}}\u2069`);
          }
        }
        const rendered = i18n.translate(
          `notifications.daily-calendar.${variant}`,
          { lang, args },
        );
        expect(rendered).toBe(
          template.replace(/\{(\w+)\}/g, (_, key) => args[key]),
        );
        expect(rendered).not.toMatch(/\{\w+\}/);
        for (const key of expectedArgs) expect(rendered).toContain(args[key]);
      },
    );
  });
});
