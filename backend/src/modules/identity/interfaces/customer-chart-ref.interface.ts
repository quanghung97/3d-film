import type { PartnerChartResult } from '../../vedic/interfaces';

/** Resolved core-vedic identity for the caller's own chart — returned by
 *  CustomerChartResolverService.bootstrap/getOrHeal/syncChart/updateBirthTime. */
export interface CustomerChartRef {
  customerId: string;
  chartId: string;
  /**
   * The full native chart the partner REST `createChart` returns alongside
   * `id`. Persisted verbatim on `BirthData.chartResult` (mirrors
   * `SynastryTurn.result`) — NOT a secret, unlike the sealed narrative text.
   */
  chartResult?: PartnerChartResult;
}
