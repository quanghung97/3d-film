export const QUOTA_STORE = 'QUOTA_STORE';

export interface QuotaStore {
  incr(key: string): Promise<number>;
  decr(key: string): Promise<number>;
  get(key: string): Promise<number>;
  expire(key: string, seconds: number): Promise<void>;
}
