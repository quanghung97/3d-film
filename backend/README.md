# Life Light — Backend

NestJS 11 backend foundation for a multi-tenant (schema-per-tenant) platform. It ships the
cross-cutting plumbing — config, auth, caching, queues, API docs — so feature modules can be
added on top without re-wiring infrastructure.

> **Status:** Foundation / scaffold. The infrastructure layer (config, security, cache, queues,
> Swagger) is in place; the root `AppModule` is intentionally empty and some pieces (the MikroORM
> data source in `config/mikro-orm.config.ts`, the per-request `TenantMiddleware`) are stubbed
> out, ready to be enabled as feature modules land.

## Tech Stack

| Concern         | Choice                                             |
| --------------- | -------------------------------------------------- |
| Framework       | [NestJS](https://nestjs.com) 11 + TypeScript 5.7   |
| Runtime         | Node.js 24                                         |
| Package manager | Npm (classic, `package-lock.json`)                        |
| Database        | PostgreSQL, schema-per-tenant (MikroORM — planned) |
| Cache           | Redis via `@nestjs/cache-manager`                  |
| Queues          | BullMQ (`@nestjs/bullmq`) on Redis                 |
| Auth            | JWT (`passport-jwt`) + `bcryptjs` hashing          |
| Validation      | `class-validator` / `class-transformer`            |
| API docs        | Swagger (`@nestjs/swagger`)                        |
| Tests           | Jest + Supertest                                   |

## Requirements

- Node.js 24
- Npm
- PostgreSQL 14+
- Redis 6+ (used by both cache and BullMQ)

## Getting Started

```bash
# 1. Install dependencies
npm install

# 2. Create your local env file (see .env.example for every variable)
cp .env.example .env
#    At minimum set JWT_SECRET and JWT_REFRESH_SECRET — they have no default.

# 3. Run in watch mode
npm run start:dev
```

On boot the app logs its URL and Swagger location:

- API base: `http://0.0.0.0:3000/api/v1` (`APP_HOST` + `APP_PORT` + `API_PREFIX`)
- Swagger UI: `http://0.0.0.0:3000/api/docs`

## Scripts

| Command            | Description                                      |
| ------------------ | ------------------------------------------------ |
| `npm run start:dev`   | Start with hot reload                            |
| `npm run start:debug` | Start with `--debug --watch`                     |
| `npm run build`       | Compile to `dist/` (`nest build`)                |
| `npm run start:prod`  | Run the compiled build (`node dist/main`)        |
| `npm run lint`        | ESLint with `--fix`                              |
| `npm run format`      | Prettier over `src/` and `test/`                 |
| `npm run test`        | Unit tests (`*.spec.ts`)                         |
| `npm run test:watch`  | Unit tests in watch mode                         |
| `npm run test:cov`    | Coverage report (thresholds enforced, see below) |
| `npm run test:e2e`    | E2E tests (`test/jest-e2e.json`)                 |

## Configuration

All configuration is environment-driven and **validated at startup**. On boot,
`config/config.validation.ts` runs `class-validator` over `process.env`; if a required variable
is missing or has the wrong type, the app throws `Config validation error: …` and exits — fail
fast rather than run misconfigured.

- `.env.example` documents every variable, grouped by concern (app, database, Redis, JWT, email,
  logging, rate limiting). Copy it to `.env`.
- `ConfigModule` (in `config/global-config.module.ts`) is global and loads, in order:
  `.env`, `.env.development`, `.env.production`.
- A typed `APP_CONFIG` provider (`config/app.config.ts`) exposes the resolved config as a
  structured object for injection.

Key variables (full list in `.env.example`):

| Variable                            | Default                                     | Notes                    |
| ----------------------------------- | ------------------------------------------- | ------------------------ |
| `APP_PORT` / `APP_HOST`             | `3000` / `0.0.0.0`                          | Listen address           |
| `API_PREFIX`                        | `/api/v1`                                   | Global route prefix      |
| `DATABASE_HOST` / `DATABASE_PORT` / `DATABASE_NAME`   | `localhost` / `5432` / `life_light` | PostgreSQL connection    |
| `SCHEMA_PREFIX` / `PUBLIC_SCHEMA`   | `company_` / `public`                       | Schema-per-tenant naming |
| `REDIS_HOST` / `REDIS_PORT`         | `localhost` / `6379`                        | Cache + queue backend    |
| `JWT_SECRET` / `JWT_REFRESH_SECRET` | — (**required**)                            | No default; must be set  |
| `JWT_ACCESS_EXPIRATION`             | `3600` (s)                                  | Access token TTL         |
| `JWT_REFRESH_EXPIRATION`            | `604800` (s)                                | Refresh token TTL        |
| `GOOGLE_SERVICE_ACCOUNT_JSON_BASE64` | —                                         | Google Play Billing SA JSON (base64); its `client_email` verifies the RTDN OIDC push token, and the token `aud` is the live webhook URL (no separate RTDN vars) |

## Project Structure

```
src/
├── main.ts                 # Bootstrap: global prefix, Swagger, listen
├── app.module.ts           # Root module (compose feature modules here)
├── config/                 # Global config, validation & infra wiring
│   ├── global-config.module.ts   # ConfigModule + Cache + BullMQ registration
│   ├── config.validation.ts      # Startup env validation (class-validator)
│   ├── app.config.ts             # Typed APP_CONFIG factory
│   ├── cache.config.ts           # Redis cache factory
│   ├── bull.config.ts            # BullMQ connection + QueueNames
│   ├── jwt-config.module.ts      # JWT module config
│   ├── mikro-orm.config.ts       # Postgres data source (scaffold)
│   └── swagger.config.ts         # Swagger / OpenAPI setup
└── common/                 # Cross-cutting building blocks
    ├── security/           # JWT strategy, guards, hash & token services
    ├── feature-flags/      # Simple in-memory feature flag service
    ├── middleware/         # TenantMiddleware (schema-per-tenant, scaffold)
    ├── decorators/         # e.g. @CurrentUser
    ├── filters/ interceptors/ pipes/ exceptions/   # Request lifecycle
    └── dto/ entities/ types/ constants/ utils/ helpers/
```

### Path Aliases

Configured in `tsconfig.json` and mirrored in the Jest `moduleNameMapper`:

- `@/*` → `src/*`
- `@common/*` → `src/common/*`

## Infrastructure Highlights

- **Multi-tenancy** — schema-per-tenant on PostgreSQL. `TenantMiddleware` resolves the tenant
  from the `x-tenant-id` header and switches the MikroORM schema per request (currently stubbed
  in `common/middleware/tenant.middleware.ts`).
- **Queues** — BullMQ queues are pre-registered in `global-config.module.ts`: payroll, salary
  sheet, notifications, attendance sync, reports, backup, cleanup (see `config/bull.config.ts`
  `QueueNames`).
- **Auth** — bearer JWT, wired into Swagger as `JWT-auth` so the UI can authorize requests.
  Hashing and token issuance live in `common/security/services`.

## Vedic SDK Integration (Core Vedic)

This backend acts as a **third-party partner backend** toward the separate
`core-vedic` project — the same role core-vedic's own `backend_demo` reference
app plays. It calls core-vedic's interpretation engine over gRPC via the
`public-vedic-sdk` package (already in `package.json`), plus a few partner REST
endpoints the SDK doesn't cover (customer/chart/compatibility/numerology
bootstrap). See **[docs/vedic-sdk-integration.md](docs/vedic-sdk-integration.md)**
for the architecture, a compatibility check of the pinned SDK version, required
env vars, and a step-by-step wiring guide before adding any feature that talks
to core-vedic — and **[docs/vedic-partner-rest-api.md](docs/vedic-partner-rest-api.md)**
for the full partner REST endpoint reference (routes, request/response fields,
auth, rate limiting, error shape).

## API Documentation

Swagger UI is served at `/api/docs` with persisted authorization, filtering, and deep linking.
Use the **Authorize** button to supply a JWT and call secured endpoints directly from the browser.

## Testing

```bash
npm run test          # unit
npm run test:e2e      # end-to-end
npm run test:cov      # coverage
```

Coverage thresholds are enforced at **80%** for branches, functions, lines, and statements.
`*.module.ts`, `*.dto.ts`, `*.entity.ts`, and `main.ts` are excluded from coverage.

## Docker

A multi-stage `Dockerfile` builds with Node 24 Alpine and runs the compiled output under
`dumb-init` for correct signal handling, with a `NODE_ENV=production` runtime and a `/health`
HTTP healthcheck on port 3000.

```bash
docker build -t life-light-backend .
docker run -p 3000:3000 --env-file .env life-light-backend
```

## Contributing

This subrepo follows its own agent instructions in [`AGENTS.md`](AGENTS.md):

- Tag backend work as `[BE]`.
- Any change to API contracts, schemas, auth, ports, env vars, or generated clients goes through
  the root planning flow and `api-contract-management` before implementation.
- Match the conventions captured in the backend skills (module/service responsibility, error
  handling, input validation, provider scope, rate limiting, etc.).
