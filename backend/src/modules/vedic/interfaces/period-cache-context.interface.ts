import type { Language } from '@common/enums';

/** Server-resolved owner and natal snapshot used by a personalized calculation. */
export interface PeriodCacheContext {
  userId: string;
  language: Language;
  accountLanguage: Language;
  chartResultExpiresAt?: Date;
}
