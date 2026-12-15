export const PREPARE_CHART_FILM = 'prepare-chart-film';
export const FILM_PREPARATION_WINDOW_MS = 15 * 60_000;

export interface ChartFilmPreparationCommand extends Record<string, unknown> {
  userId: string;
  chartId: string;
  locale?: string;
  mode?: 'vedic' | 'western';
  expiresAt: number;
}

export function filmPollDelay(retryAfterMs: number): number {
  return Math.min(30, Math.max(5, Math.ceil((retryAfterMs || 5000) / 1000)));
}

/** Core expects base language codes, even if the caller sends a locale tag. */
export function filmRequestLocale(locale?: string): string | undefined {
  return locale?.trim().toLowerCase().split(/[-_]/, 1)[0] || undefined;
}
