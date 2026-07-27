// @ts-nocheck
import 'reflect-metadata';
import { throttlerConfigFactory } from '@/config/throttler.config';
import type { ConfigService } from '@nestjs/config';

describe('throttlerConfigFactory', () => {
  const makeConfig = (values: Record<string, unknown>) =>
    ({ get: (key: string) => values[key] }) as unknown as ConfigService;

  it('returns throttler options with defaults', () => {
    const result = throttlerConfigFactory(makeConfig({}));
    expect(result.throttlers).toHaveLength(1);
    expect(result.throttlers[0].limit).toBe(100);
  });

  it('uses env values when set', () => {
    const result = throttlerConfigFactory(
      makeConfig({
        RATE_LIMIT_WINDOW_S: 30,
        RATE_LIMIT_MAX_REQUESTS: 50,
      }),
    );
    expect(result.throttlers[0].limit).toBe(50);
  });
});
