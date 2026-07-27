import { Migrator } from '@mikro-orm/migrations';
import { defineConfig } from '@mikro-orm/postgresql';

export default defineConfig({
  host: process.env.DB_HOST ?? 'localhost',
  port: Number(process.env.DB_PORT ?? 5432),
  user: process.env.DB_USER ?? 'postgres',
  password: process.env.DB_PASSWORD ?? 'postgres',
  dbName: process.env.DB_NAME ?? 'life_light',
  schema: 'public',
  entities: ['dist/**/*.entity.js'],
  entitiesTs: ['src/**/*.entity.ts'],
  // Bound the connection pool explicitly: with N worker/API instances the
  // total open connections is instances × pool.max, which must stay under
  // Postgres max_connections. Defaults match config.validation (2/10).
  pool: {
    min: Number(process.env.DB_POOL_MIN ?? 2),
    max: Number(process.env.DB_POOL_MAX ?? 10),
  },
  extensions: [Migrator],
  migrations: { path: 'src/migrations', pathTs: 'src/migrations' },
  // softDelete filter is declared on baseEntitySchema (src/common/entities/base.entity.ts) so it travels with every entity that extends it
  debug: process.env.NODE_ENV === 'development',
});
