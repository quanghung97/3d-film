import type { EntityManager } from '@mikro-orm/core';

export const QUOTA_STORE = 'QUOTA_STORE';

/**
 * Optional transaction manager for a quota operation. When supplied, the
 * operation must use this manager's connection and transaction context so it
 * participates in the caller's transaction.
 */
export type QuotaTransaction = EntityManager;

export interface QuotaStore {
  incr(key: string, transaction?: QuotaTransaction): Promise<number>;
  decr(key: string, transaction?: QuotaTransaction): Promise<number>;
  get(key: string, transaction?: QuotaTransaction): Promise<number>;
  expire(
    key: string,
    seconds: number,
    transaction?: QuotaTransaction,
  ): Promise<void>;
}
