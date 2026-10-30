// @ts-nocheck
import { Language } from '@common/enums';
import {
  localizeChartPeriodMeanings,
  localizePeriodMeaning,
  resolvePeriodLanguage,
} from '@/modules/vedic/helpers/period-meanings.helper';

describe('period meaning locale projections', () => {
  const meaning = {
    en: '**Focus** in English',
    vi: '**Trọng tâm** tiếng Việt',
  };
  it.each(['vedic', 'western'])(
    'retains only selected locale at all %s chart levels without mutating Core facts',
    (mode) => {
      const p = { planet: 'Sun', startDate: '2026-01-01', meaning };
      const chart = {
        mode,
        houses: [{ meaning: 'Self' }],
        signatures: [
          { content: { en: { insight: 'E' }, vi: { insight: 'V' } } },
        ],
        ...(mode === 'vedic'
          ? {
              dasha: {
                vimshottariDasha: {
                  currentDasha: p,
                  mahadashas: [{ ...p, antardasas: [p] }],
                },
              },
            }
          : {
              period: {
                planetaryPeriods: {
                  currentPeriod: p,
                  majorPeriods: [{ ...p, subPeriods: [p] }],
                },
              },
            }),
      };
      const original = structuredClone(chart);
      const result = localizeChartPeriodMeanings(chart, Language.VI);
      const nav =
        mode === 'vedic'
          ? result.dasha.vimshottariDasha
          : result.period.planetaryPeriods;
      const current = mode === 'vedic' ? nav.currentDasha : nav.currentPeriod;
      const major = (mode === 'vedic' ? nav.mahadashas : nav.majorPeriods)[0];
      const minor = (mode === 'vedic' ? major.antardasas : major.subPeriods)[0];
      for (const item of [current, major, minor])
        expect(item).toMatchObject({
          planet: 'Sun',
          meaning: { vi: meaning.vi },
        });
      expect(result.houses).toEqual(chart.houses);
      expect(result.signatures).toEqual(chart.signatures);
      expect(chart).toEqual(original);
    },
  );

  it('omits unavailable locale rather than retaining the other language', () => {
    expect(
      localizePeriodMeaning(
        { planet: 'Sun', meaning: { vi: meaning.vi } },
        Language.EN,
      ),
    ).toEqual({ planet: 'Sun' });
    expect(localizePeriodMeaning({ planet: 'Sun' }, Language.VI)).toEqual({
      planet: 'Sun',
    });
  });

  it.each(['vedic', 'western'])(
    'keeps a %s legacy chart without period navigation',
    (mode) => {
      const chart = { mode, houses: [] };
      expect(localizeChartPeriodMeanings(chart, Language.EN)).toEqual(chart);
    },
  );

  it('preserves null current and missing child arrays', () => {
    expect(
      localizeChartPeriodMeanings(
        {
          mode: 'vedic',
          dasha: {
            vimshottariDasha: {
              currentDasha: null,
              mahadashas: [{ planet: 'Sun', meaning }],
            },
          },
        },
        Language.EN,
      ),
    ).toEqual({
      mode: 'vedic',
      dasha: {
        vimshottariDasha: {
          currentDasha: null,
          mahadashas: [{ planet: 'Sun', meaning: { en: meaning.en } }],
        },
      },
    });
  });

  it('uses supported stored locales with English fallback', () => {
    expect(resolvePeriodLanguage('vi')).toBe(Language.VI);
    for (const value of ['en', 'fr', undefined])
      expect(resolvePeriodLanguage(value)).toBe(Language.EN);
  });
});
