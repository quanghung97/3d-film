/** Resolved core-vedic identity for the caller's own chart — returned by
 *  CustomerChartResolverService.bootstrap/getOrHeal/updateBirthTime. */
export interface CustomerChartRef {
  customerId: string;
  chartId: string;
}
