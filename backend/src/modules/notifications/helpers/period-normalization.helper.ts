import type {
  PeriodBoundary,
  PeriodTier,
} from '../interfaces/period-context.interface';

/** Identity is independent of the chart mode, locale and Core's node aliases. */
export function canonicalPeriodPlanet(planet: string): string {
  const key = planet.toLowerCase().replace(/[\s_-]/g, '');
  if (key === 'northnode' || key === 'rahu') return 'Rahu';
  if (key === 'southnode' || key === 'ketu') return 'Ketu';
  return planet.charAt(0).toUpperCase() + planet.slice(1).toLowerCase();
}

export function periodBoundary(
  value: Record<string, unknown>,
  tier: PeriodTier,
): PeriodBoundary | null {
  const { planet, startDate, endDate } = value;
  if (
    typeof planet !== 'string' ||
    !planet ||
    typeof startDate !== 'string' ||
    typeof endDate !== 'string'
  )
    return null;
  if (
    !/^\d{4}-\d{2}-\d{2}$/.test(startDate) ||
    !/^\d{4}-\d{2}-\d{2}$/.test(endDate)
  )
    return null;
  if (
    ![startDate, endDate].every(
      (date) =>
        Number.isFinite(Date.parse(date)) &&
        new Date(date).toISOString().slice(0, 10) === date,
    ) ||
    Date.parse(endDate) <= Date.parse(startDate)
  )
    return null;
  return { tier, planet: canonicalPeriodPlanet(planet), startDate, endDate };
}
