// @ts-nocheck
import fs from 'node:fs';
import path from 'node:path';

import { NotificationType } from '@common/enums/notification-type.enum';

describe('NotificationType (Wave-2 additions)', () => {
  it('AHA_MOMENT_READY resolves to aha-moment-ready', () => {
    expect(NotificationType.AHA_MOMENT_READY).toBe('aha-moment-ready');
  });

  it('adds synastry notification types', () => {
    expect(NotificationType.SYNASTRY_ANSWERED).toBe('synastry-answered');
    expect(NotificationType.SYNASTRY_FAILED).toBe('synastry-failed');
  });

  it('does not drop existing types', () => {
    expect(NotificationType.ASK_ANSWERED).toBe('ask-answered');
    expect(NotificationType.ASK_FAILED).toBe('ask-failed');
  });

  it('adds the engagement push types', () => {
    expect(NotificationType.PRO_UPSELL).toBe('pro-upsell');
    expect(NotificationType.VEDIC_TIP).toBe('vedic-tip');
    expect(NotificationType.CAREER_UPDATE).toBe('career-update');
  });

  describe('i18n copy parity', () => {
    // A type with no copy silently ships its raw key to the user — exactly the
    // bug aha-moment-ready had (absent from BOTH locale files). Assert the
    // locale files against the enum so the next added type cannot repeat it.
    const LOCALES = ['en', 'vi'];

    // Ships deliberately without copy: the "bạn có biết" tip list does not
    // exist in the repo yet (SRS 10-notifications §7b). The sweep sends
    // nothing for this type until content lands — see EngagementPushTask.
    const AWAITING_CONTENT = new Set([NotificationType.VEDIC_TIP]);

    const load = (lang: string) =>
      JSON.parse(
        fs.readFileSync(
          path.join(process.cwd(), 'src', 'i18n', lang, 'notifications.json'),
          'utf-8',
        ),
      );

    it.each(LOCALES)('%s has a title and body for every type', (lang) => {
      const copy = load(lang);

      for (const type of Object.values(NotificationType)) {
        if (AWAITING_CONTENT.has(type)) continue;
        expect(copy[type]?.title).toEqual(expect.any(String));
        expect(copy[type]?.body).toEqual(expect.any(String));
      }
    });

    it('keeps en and vi on the identical key set', () => {
      expect(Object.keys(load('vi')).sort()).toEqual(
        Object.keys(load('en')).sort(),
      );
    });
  });
});
