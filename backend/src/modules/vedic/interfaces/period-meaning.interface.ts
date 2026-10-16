/** Core supplies both locales; saved/app projections retain the user's locale. */
export interface PeriodMeaning {
  en?: string;
  vi?: string;
}

/** Existing period fields are preserved as Core adds personalized meaning. */
export interface PartnerChartPeriod extends Record<string, unknown> {
  meaning?: PeriodMeaning;
}
