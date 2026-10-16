import type { PeriodMeaning } from './period-meaning.interface';

/** Partner calculation input; the containing Antardasha is already in chartResult. */
export interface ComputePratyantardashaInput {
  /** Server-resolved partner chart id; never accepted from an end-user body. */
  chartId?: string;
  antarPlanet: string;
  antarStartDate: string;
  antarEndDate: string;
  mode?: 'vedic' | 'western';
}

/** One computed tier-3 period, with UTC calendar-date boundaries. */
export interface PratyantardashaPeriod {
  planet: string;
  startDate: string;
  endDate: string;
  meaning?: PeriodMeaning;
}

/** POST /partner/dasha/pratyantardasha response. */
export interface PratyantardashaResult {
  pratyantardasas: PratyantardashaPeriod[];
}
