/** MVP life-map interpretation domains (F05). The full ERD enum also lists
 *  `family`/`lifestyle`, but Wave-2 MVP uses only these six (REQ-INTP-002). */
export enum InterpretationDomain {
  HEALTH = 'health',
  CAREER = 'career',
  FINANCE = 'finance',
  LOVE = 'love',
  SPIRITUAL = 'spiritual',
  SUMMARY = 'summary',
}

/** Time horizon a cached interpretation covers (REQ-INTP-003). */
export enum TimeScope {
  /** Internal unscoped reading; HTTP clients omit both scope and date. */
  ALL_TIME = 'all_time',
  DAY = 'day',
  WEEK = 'week',
  MONTH = 'month',
  YEAR = 'year',
}

/** Astrology-system axis the deep-dive engine runs under (mirrors F03/F11).
 *  F05 previously hardcoded 'vedic'; it is now user-selectable via the DTO. */
export enum LifeMapMode {
  VEDIC = 'vedic',
  WESTERN = 'western',
}
