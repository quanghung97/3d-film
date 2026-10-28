import { Migrator } from '@mikro-orm/migrations';
import { defineConfig } from '@mikro-orm/postgresql';
import { NotificationPlanningSubscriber } from '@/modules/notifications/subscribers/notification-planning.subscriber';

export default defineConfig({
  host: process.env.DATABASE_HOST ?? 'localhost',
  port: Number(process.env.DATABASE_PORT ?? 5432),
  user: process.env.DATABASE_USER ?? 'postgres',
  password: process.env.DATABASE_PASSWORD ?? 'postgres',
  dbName: process.env.DATABASE_NAME ?? 'life_light',
  schema: 'public',
  driverOptions:
    process.env.DATABASE_SSL === 'true'
      ? { ssl: { rejectUnauthorized: false } }
      : {},
  entities: ['dist/**/*.entity.js'],
  entitiesTs: ['src/**/*.entity.ts'],
  // Bound the connection pool explicitly: with N worker/API instances the
  // total open connections is instances × pool.max, which must stay under
  // Postgres max_connections. Defaults match config.validation (2/10).
  pool: {
    min: Number(process.env.DATABASE_POOL_MIN ?? 2),
    max: Number(process.env.DATABASE_POOL_MAX ?? 10),
  },
  extensions: [Migrator],
  subscribers: [NotificationPlanningSubscriber],
  migrations: {
    path: 'dist/migrations',
    pathTs: 'src/migrations',
    // Commit prerequisites before migrations that build indexes concurrently.
    allOrNothing: false,
  },
  // softDelete filter is declared on baseEntitySchema (src/common/entities/base.entity.ts) so it travels with every entity that extends it
  debug: process.env.NODE_ENV === 'development',
});
