// @ts-nocheck
import fs from 'node:fs';
import path from 'node:path';

import { NotificationType } from '@common/enums/notification-type.enum';
import { Language } from '@common/enums/language.enum';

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

  it('adds scheduled period and transit event wire types', () => {
    expect(NotificationType.DASHA_UPCOMING).toBe('dasha-upcoming');
    expect(NotificationType.UPCOMING_EVENT).toBe('upcoming-event');
  });

  describe('i18n copy parity', () => {
    // A type with no copy silently ships its raw key to the user — exactly the
    // bug aha-moment-ready had (absent from BOTH locale files). Assert the
    // locale files against the enum so the next added type cannot repeat it.
    const LOCALES = Object.values(Language);

    const load = (lang: string) =>
      JSON.parse(
        fs.readFileSync(
          path.join(process.cwd(), 'src', 'i18n', lang, 'notifications.json'),
          'utf-8',
        ),
      );

    it.each(LOCALES)('%s has a title and body for every type', (lang) => {
      const copy = load(lang);
      expect(Object.keys(copy).sort()).toEqual(
        Object.values(NotificationType).sort(),
      );

      for (const type of Object.values(NotificationType)) {
        expect(copy[type]?.title).toEqual(expect.any(String));
        expect(copy[type]?.body).toEqual(expect.any(String));
      }
    });

    it.each(LOCALES)('%s keeps The Priest in the answer notification', (lang) => {
      expect(load(lang)[NotificationType.ASK_ANSWERED].title).toContain(
        'The Priest',
      );
    });

    it.each(LOCALES)(
      '%s keeps the same categories as the fallback locale',
      (lang) => {
        expect(Object.keys(load(lang)).sort()).toEqual(
          Object.keys(load('en')).sort(),
        );
      },
    );
  });
});
