---
name: backend-rate-limiting
description: Use when adding or changing request rate limiting / throttling on the backend — limiting requests per client, stricter limits on auth endpoints (login/register/refresh), relaxed limits on read/GET endpoints, sharing limits across instances in a clustered/multi-replica deployment, or wiring @nestjs/throttler with PostgreSQL storage, the ThrottlerGuard, @Throttle, or @SkipThrottle.
metadata:
  type: reference
---

# Backend Rate Limiting

Request rate limiting uses **`@nestjs/throttler`** with a **PostgreSQL**
storage backend (`PgThrottlerStorage`) so counters are shared across every
replica (a single in-memory limiter per instance lets `N` replicas serve `N×`
the intended rate). The global `ThrottlerGuard` enforces a baseline limit on
every route; individual routes tighten it (auth) or relax it (reads) with the
`@Throttle` / `@SkipThrottle` decorators.

> **No Redis in this repo.** Rate-limit counters live in the same PostgreSQL
> instance as the rest of the app (`throttle_hits` table), in `PgThrottlerStorage`
> (`src/common/throttler/pg-throttler.storage.ts`). There is **no `ioredis` / Redis
> dependency and no `@nest-lab/throttler-storage-redis`** — Redis/BullMQ was removed.

This skill owns **how throttling is wired in this repo**. It defers:

- _env var validation/typing_ → `backend-config-conventions` (the 3 touch-points).
- _where a guard file lives & how it is registered_ → `backend-common-conventions`.
- _which class a service throws_ → throttling raises the catalog code `QUOTA-001`
  (429) via the guard; you do not throw it yourself.

## When to Use

- "Limit request rates per client" / "add throttling" / "prevent brute-force"
- Stricter limits on **auth** routes (login, register, refresh, forgot/reset password, OTP)
- More relaxed limits (or none) on **read / GET** endpoints
- Limits must hold across a **clustered / multi-replica / horizontally-scaled** deploy
- Wiring `@nestjs/throttler`, choosing its storage, or overriding its client tracker

## Packages — exact, version-matched

```bash
npm install @nestjs/throttler
```

| Package             | Version  | Why this one                                                                                                          |
| ------------------- | -------- | --------------------------------------------------------------------------------------------------------------------- |
| `@nestjs/throttler` | `^6.5.0` | The core module/guard/decorators. v6 supports NestJS 11 (this repo) and the **named-throttler array** API used below. |

- **No storage package is installed.** The `ThrottlerStorage` is a hand-written
  `PgThrottlerStorage` (`src/common/throttler/pg-throttler.storage.ts`) that
  implements the throttler v6 `ThrottlerStorage` interface against the `throttle_hits`
  table. Do **not** install `@nest-lab/throttler-storage-redis` or any Redis client —
  there is no Redis in this repo.

## Storage — PostgreSQL (`PgThrottlerStorage`), shared across replicas

Counters live in the `throttle_hits` table (created by a migration), one row per
`key` (the per-client tracker — user id or IP, see below). `PgThrottlerStorage.increment`
is an atomic `INSERT … ON CONFLICT DO UPDATE` upsert:

- new key → `count=1`, `expires_at = now() + ttl`;
- existing, not expired → `count + 1`;
- existing, expired → reset to `count=1` with a fresh window.

This is shared state, so `N` replicas see the same counter (unlike the default
in-memory storage, which is per-instance). It is bound in `GlobalConfigModule`, not
in the config factory — `throttler.config.ts` returns only the throttler options;
storage is a separate provider:

```ts
// src/config/global-config.module.ts — storage is a provider, not a factory return value
{ provide: ThrottlerStorage, useClass: PgThrottlerStorage },

// src/config/throttler.config.ts — options only (no storage key here)
export const throttlerConfigFactory = (
  configService: ConfigService<Record<string, unknown>>,
): ThrottlerModuleOptions => ({
  throttlers: [
    {
      name: 'default',
      ttl: seconds(getEnvVar(configService, 'RATE_LIMIT_WINDOW_S', 60)),
      limit: getEnvVar(configService, 'RATE_LIMIT_MAX_REQUESTS', 100),
    },
  ],
});
```

`PgThrottlerStorage` injects `EntityManager`, so MikroORM must be initialized before
it resolves — `GlobalConfigModule` already sits after `MikroOrmModule` in
`AppModule.imports`. `blockDuration` is unused (PostgreSQL does not block keys);
`isBlocked`/`timeToBlockExpire` are always `false`/`0`.

## Env vars — already validated, reuse them

The `RATE_LIMIT_*` env vars are already fully wired through the 3 touch-points
(`backend-config-conventions`). They are the canonical names — **do not invent a
parallel `THROTTLE_*` set.** Reuse these:

```ts
// config.validation.ts (already present)
@IsNumber() @IsOptional() RATE_LIMIT_WINDOW_S: number = 60;      // window in seconds
@IsNumber() @IsOptional() RATE_LIMIT_MAX_REQUESTS: number = 100;  // default per-window
@IsNumber() @IsOptional() RATE_LIMIT_AUTH_MAX: number = 5;        // auth per-window
```

`RATE_LIMIT_WINDOW_S` / `RATE_LIMIT_MAX_REQUESTS` are read in
`throttler.config.ts`; `RATE_LIMIT_AUTH_MAX` is the value to put on auth route
overrides (see below). When you add a new limit shape, add its env var through the
same 3 touch-points.

> `@nestjs/throttler` `ttl` is **milliseconds**. Always wrap a seconds value in
> `seconds(n)` (or `minutes(n)`) — never pass a bare number you think is seconds.

## Per-client tracking — key by user, fall back to IP

Out of the box `ThrottlerGuard.getTracker` keys by **IP**. Behind a load
balancer every client looks like the LB, and authenticated users sharing a NAT
collide. The repo's `AppThrottlerGuard` (in `src/common/security/guards/`,
re-exported from the guards barrel) overrides two hooks:

```ts
// src/common/security/guards/throttler-behind-proxy.guard.ts
@Injectable()
export class AppThrottlerGuard extends ThrottlerGuard {
  protected getTracker(req: Record<string, any>): Promise<string> {
    // Authenticated → per-user; anonymous (login/register) → per-IP.
    const userId = req.user?.userId as string | undefined;
    const ip = (req.ips?.length ? req.ips[0] : req.ip) as string;
    return Promise.resolve(userId ?? ip);
  }

  // Raise the catalog code QUOTA-001 (429) instead of the framework's
  // ThrottlerException, so the global filter emits the { error, code } envelope.
  protected throwThrottlingException(): Promise<void> {
    return Promise.reject(new AppException('QUOTA-001', 429));
  }
}
```

- Key on `req.user?.userId` (the repo's JWT payload field), not a generic `id`.
- `throwThrottlingException` returns the catalog `AppException('QUOTA-001', 429)`
  so a 429 matches the API error contract (`08-error-catalog.md`), not the
  framework's default body.

> **`trust proxy` is required** for `req.ip`/`req.ips` to be the real client
> behind a proxy. In `main.ts`: `app.set('trust proxy', 1)` (or your hop count).
> Without it, every request shares the proxy's IP and the limiter is useless.
> Confirm the value against the actual deployment topology (`infra/`).

## Register globally in GlobalConfigModule

Throttling is cross-cutting and the module already owns `ConfigService`. Register
the module async, bind the **PostgreSQL** storage, and bind the custom guard once
as an `APP_GUARD` in **`src/config/global-config.module.ts`**:

```ts
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerModule, ThrottlerStorage } from '@nestjs/throttler';
import { throttlerConfigFactory } from './throttler.config';
import { PgThrottlerStorage } from '../common/throttler/pg-throttler.storage';
import { AppThrottlerGuard } from '../common/security/guards';

// imports: [...]
ThrottlerModule.forRootAsync({
  useFactory: throttlerConfigFactory,
  inject: [ConfigService],
}),

// providers: [...]
{ provide: ThrottlerStorage, useClass: PgThrottlerStorage }, // shared PostgreSQL counters
{ provide: APP_GUARD, useClass: AppThrottlerGuard },
```

A global `APP_GUARD` applies the `default` throttler to **every** route — so the
baseline limit is on by default and you only annotate the exceptions.

## Stricter auth, relaxed reads — per-route overrides

Prefer **one global `default` throttler + per-route `@Throttle` overrides** over
defining several named global throttlers. Reason: in throttler v6 **every named
throttler in the array applies to every route** unless you `@SkipThrottle({ name: true })`
the ones you don't want — multiple global names means a `@SkipThrottle` on nearly
every handler. One default + targeted overrides stays surgical.

**Auth — stricter** (override the default down):

```ts
import { Throttle, seconds } from '@nestjs/throttler';

// limit mirrors the validated RATE_LIMIT_AUTH_MAX env (default 5)
@Throttle({ default: { limit: 5, ttl: seconds(60) } }) // 5 / minute / client
@Post('login')
login(@Body() dto: LoginDto) { /* ... */ }
```

Apply the same to `register`, `refresh`, `forgot-password`, `reset-password`,
OTP verify. Put it at the **controller** level when the whole controller is auth.

**Reads — relaxed** (override up, or skip):

```ts
@Throttle({ default: { limit: 300, ttl: seconds(60) } }) // looser for a read-heavy controller
@Get()
findAll() { /* ... */ }

// truly cheap/public read, no limit:
@SkipThrottle()
@Get('health')
health() { /* ... */ }
```

There is **no built-in "by HTTP verb" rule** — throttler can't auto-relax all
GETs. Relaxation is explicit per controller/route. Decorate at the **controller**
level where a whole controller shares a limit; per-method only for outliers.

## Quick Reference

| Concern                     | Decision                                                                                         |
| --------------------------- | ------------------------------------------------------------------------------------------------ |
| Core package                | `@nestjs/throttler@^6.5.0`                                                                       |
| Storage                     | `PgThrottlerStorage` (PostgreSQL, `throttle_hits` table) — bound as a `ThrottlerStorage` provider in `global-config.module.ts`. **No Redis package.** |
| Where registered            | `ThrottlerModule.forRootAsync` + `ThrottlerStorage` + `APP_GUARD` in `global-config.module.ts`  |
| Config factory              | `src/config/throttler.config.ts` — options only (no `storage` key); reads `getEnvVar`            |
| Env vars                    | `RATE_LIMIT_*` — already validated; reuse, do not invent `THROTTLE_*` (`backend-config-conventions`) |
| `ttl` unit                  | **milliseconds** — always wrap with `seconds()` / `minutes()`                                    |
| Per-client key              | subclass guard, override `getTracker` → `req.user?.userId` ?? IP; needs `trust proxy`            |
| Over-limit response         | guard raises `AppException('QUOTA-001', 429)` via `throwThrottlingException` — never thrown by you |
| Custom guard location       | `src/common/security/guards/` + barrel (`backend-common-conventions`)                            |
| Auth routes                 | `@Throttle({ default: { limit: 5, ttl: seconds(60) } })` (stricter)                              |
| Read routes                 | `@Throttle({ default: { limit: 300, ttl: seconds(60) } })` or `@SkipThrottle()`                  |
| Default vs named throttlers | one global `default` + per-route overrides (named globals apply everywhere)                      |

## Common Mistakes

- **In-memory storage in a cluster.** Omitting the `ThrottlerStorage` provider
  uses per-instance memory; `N` replicas → `N×` the real limit. Keep
  `PgThrottlerStorage` bound.
- **Installing Redis storage / a Redis client.** `@nest-lab/throttler-storage-redis`,
  `nestjs-throttler-storage-redis`, `ioredis`, `redis` — none belong here. Storage
  is `PgThrottlerStorage` (PostgreSQL). Redis/BullMQ was removed from this repo.
- **Passing seconds where `ttl` wants ms.** `ttl: 60` means 60 **ms**. Use
  `seconds(60)`.
- **Inventing `THROTTLE_*` env vars** when `RATE_LIMIT_*` is already validated.
  Reuse the existing names.
- **Skipping `trust proxy`.** Per-client/IP tracking is meaningless behind a LB
  without it.
- **Defining many named global throttlers** then `@SkipThrottle`-ing them on most
  routes. One `default` + per-route `@Throttle` is simpler.
- **Trying to `try/catch` a 429 in the controller.** The guard short-circuits
  before the handler; there is nothing to catch. Tune the limit, don't wrap it.
- **Throttling read routes you meant to relax by forgetting they inherit the
  global default.** A GET with no decorator still gets the `default` limit; relax
  it explicitly with `@Throttle` (higher) or `@SkipThrottle`.

## Verify

After wiring (run from `backend/`):

```bash
npm run build                 # types: ThrottlerModuleOptions, PgThrottlerStorage, guard subclass compile
npm run lint
# manual: hit an auth route past its limit → 429 (QUOTA-001);
# with two app instances pointed at one PostgreSQL, the limit is shared (not doubled).
```
