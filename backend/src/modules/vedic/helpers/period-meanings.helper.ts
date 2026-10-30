import { Language } from '@common/enums';
import type { PartnerChartResult, PeriodMeaning } from '../interfaces';

export function resolvePeriodLanguage(language?: string): Language {
  return language === Language.VI ? Language.VI : Language.EN;
}

export function localizePeriodMeaning<T extends { meaning?: PeriodMeaning }>(
  period: T,
  language: Language,
): T {
  const { meaning, ...facts } = period;
  const text = meaning?.[language];
  return {
    ...facts,
    ...(text === undefined ? {} : { meaning: { [language]: text } }),
  } as T;
}

/** Only period meanings are projected; the rest of the natal chart is preserved. */
export function localizeChartPeriodMeanings(
  chart: PartnerChartResult,
  language: Language,
): PartnerChartResult {
  if (chart.mode === 'western') {
    const navigation = chart.period?.planetaryPeriods;
    if (!navigation) return chart;
    return {
      ...chart,
      period: {
        ...chart.period,
        planetaryPeriods: {
          ...navigation,
          currentPeriod:
            navigation.currentPeriod &&
            localizePeriodMeaning(navigation.currentPeriod, language),
          majorPeriods: navigation.majorPeriods.map((period) => ({
            ...localizePeriodMeaning(period, language),
            ...(period.subPeriods
              ? {
                  subPeriods: period.subPeriods.map((child) =>
                    localizePeriodMeaning(child, language),
                  ),
                }
              : {}),
          })),
        },
      },
    };
  }
  const navigation = chart.dasha?.vimshottariDasha;
  if (!navigation) return chart;
  return {
    ...chart,
    dasha: {
      ...chart.dasha,
      vimshottariDasha: {
        ...navigation,
        currentDasha:
          navigation.currentDasha &&
          localizePeriodMeaning(navigation.currentDasha, language),
        mahadashas: navigation.mahadashas.map((period) => ({
          ...localizePeriodMeaning(period, language),
          ...(period.antardasas
            ? {
                antardasas: period.antardasas.map((child) =>
                  localizePeriodMeaning(child, language),
                ),
              }
            : {}),
        })),
      },
    },
  };
}
