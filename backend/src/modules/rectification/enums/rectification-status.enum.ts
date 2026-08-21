/** RECTIFICATION_SESSION state machine (docs/biz-flow/07-state-machines.md §3). */
export enum RectificationStatus {
  COLLECTING = 'collecting',
  PROCESSING = 'processing',
  PROPOSED = 'proposed',
  APPLIED = 'applied',
  ABANDONED = 'abandoned',
}
