// @ts-nocheck
import { Test } from '@nestjs/testing';
import { I18nService } from 'nestjs-i18n';

import { I18nModule } from '@/i18n/i18n.module';

describe('Life Map translations', () => {
  it('interpolates scope context values in Vietnamese', async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [I18nModule],
    }).compile();
    await moduleRef.init();

    try {
      const i18n = moduleRef.get(I18nService);

      expect(
        i18n.translate('life-map.scope-context', {
          lang: 'vi',
          args: {
            scope: 'tuần',
            domain: 'sự nghiệp',
            date: '2026-08-17',
          },
        }),
      ).toBe(
        'Tập trung vào diễn giải tuần này cho lĩnh vực sự nghiệp trong khoảng thời gian bắt đầu từ 2026-08-17.',
      );
    } finally {
      await moduleRef.close();
    }
  });
});
