// @ts-nocheck
import config from '@/config/mikro-orm.config';

describe('migration transaction boundaries', () => {
  it('commits prerequisites before non-transactional concurrent index migrations', () => {
    expect(config.migrations.allOrNothing).toBe(false);
    expect(config.migrations.transactional).not.toBe(false);
  });
});
