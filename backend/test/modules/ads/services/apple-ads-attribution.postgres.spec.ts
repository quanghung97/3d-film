// @ts-nocheck
import { randomUUID } from 'node:crypto';
import { MikroORM } from '@mikro-orm/postgresql';
import {
  AppleAdsAttribution,
  appleAdsAttributionSchema,
} from '@/modules/ads/entities/apple-ads-attribution.entity';
import { AppleAdsAttributionService } from '@/modules/ads/services/apple-ads-attribution.service';
import { userSchema } from '@/modules/users/entities/user.entity';

const dbName = process.env.DATABASE_NAME;
const enabled = process.env.APPLE_ADS_DATABASE_TEST === 'true';
if (enabled && !dbName?.startsWith('astara_ads_check_')) {
  throw new Error(
    'Apple Ads tests require a disposable astara_ads_check_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;

describeDatabase('Apple Ads attribution on migrated PostgreSQL', () => {
  let orm;

  beforeAll(async () => {
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST,
      user: process.env.DATABASE_USER,
      dbName,
      entities: [appleAdsAttributionSchema, userSchema],
    });
  });

  afterAll(async () => orm?.close(true));

  it('keeps a single result across concurrent submissions and erases it with its owner', async () => {
    const em = orm.em.fork();
    const owners = [randomUUID(), randomUUID()];
    const installationId = randomUUID();
    for (const owner of owners) {
      await em.execute(
        'insert into users (id, language, created_at, updated_at) values (?, ?, now(), now())',
        [owner, 'en'],
      );
    }
    const client = {
      exchange: async () => ({ attributed: true, campaignId: '42' }),
    };
    await Promise.all(
      owners.map((owner) =>
        new AppleAdsAttributionService(orm.em.fork(), client).record(
          owner,
          installationId,
          'opaque',
        ),
      ),
    );
    const rows = await em.find(AppleAdsAttribution, { installationId });
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({ attributed: true, campaignId: '42' });
    expect(owners).toContain(rows[0].userId);
    await em.execute('delete from users where id = ?', [rows[0].userId]);
    expect(await em.count(AppleAdsAttribution, { installationId })).toBe(0);
  });
});
