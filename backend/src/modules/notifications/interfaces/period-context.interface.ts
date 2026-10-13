export type PeriodTier = 'maha' | 'antar' | 'pratyantar';

export interface PeriodBoundary {
  tier: PeriodTier;
  planet: string;
  startDate: string;
  endDate: string;
}

export interface PeriodContext extends PeriodBoundary {
  mode: 'vedic' | 'western';
  ancestors: PeriodBoundary[];
}
