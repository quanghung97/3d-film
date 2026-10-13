// @ts-nocheck
import {
  canonicalPeriodPlanet,
  periodBoundary,
} from '@/modules/notifications/helpers/period-normalization.helper';

describe('period source boundary normalization', () => {
  it.each(['2026-99-99', '2026-02-30', '2026-02-29'])(
    'rejects the malformed persisted end date %s',
    (endDate) => {
      expect(
        periodBoundary(
          { planet: 'Saturn', startDate: '2026-01-01', endDate },
          'antar',
        ),
      ).toBeNull();
    },
  );
  it.each(['North Node', 'north_node', 'Rahu'])(
    'uses one northern node identity for %s',
    (alias) => {
      expect(canonicalPeriodPlanet(alias)).toBe('Rahu');
    },
  );
});
